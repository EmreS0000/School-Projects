import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

import '../../../places/presentation/providers/place_providers.dart';
import '../../../places/domain/entities/place.dart' as domain_place;

class CameraPage extends ConsumerStatefulWidget {
  const CameraPage({super.key});

  @override
  ConsumerState<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends ConsumerState<CameraPage> {
  final ImagePicker _picker = ImagePicker();
  File? _image;
  final _uuid = const Uuid();

  Future<void> _requestPermission(Permission permission) async {
    final status = await permission.request();
    if (!mounted) return;
    if (status.isDenied || status.isPermanentlyDenied) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Permission is required to use this feature.'),
      ));
    }
  }

  Future<void> _takePhoto() async {
    await _requestPermission(Permission.camera);
    final XFile? picked = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (picked != null) {
      setState(() => _image = File(picked.path));
      _showAttachSheet(File(picked.path));
    }
  }

  Future<void> _pickFromGallery() async {
    await _requestPermission(Permission.photos);
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked != null) {
      setState(() => _image = File(picked.path));
      _showAttachSheet(File(picked.path));
    }
  }

  Future<void> _showAttachSheet(File file) async {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Place title')),
              TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description')),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Save place & Attach Photo'),
                onPressed: () async {
                  final title = titleController.text.trim();
                  final desc = descController.text.trim();
                  if (title.isEmpty) return;

                  Navigator.of(context).pop();
                  await _createPlaceAndUploadPhoto(file, title, desc);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createPlaceAndUploadPhoto(File file, String title, String description) async {
    final placeId = _uuid.v4();
    final place = domain_place.Place(id: placeId, ownerId: '', title: title, description: description);

    final localPlaceRepo = ref.read(hivePlaceRepositoryProvider);

    try {
      // Save place locally as unsynced; SyncService will push it to Firestore
      await localPlaceRepo.addOrUpdatePlace(place, synced: false);

      // Save photo locally with localPath and synced=false
      final photoId = _uuid.v4();
      final localPhotoData = {
        'id': photoId,
        'placeId': placeId,
        'localPath': file.path,
        'caption': null,
        'createdAt': DateTime.now().toIso8601String(),
        'synced': false,
      };

      final localPhotoRepo = ref.read(hivePhotoRepositoryProvider);
      await localPhotoRepo.addLocalPhoto(localPhotoData);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Place saved locally; will sync when online')));
      setState(() => _image = null);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error saving place: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Camera')),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: _image == null
                  ? const Text('No image selected')
                  : Image.file(_image!, fit: BoxFit.contain),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Take Photo'),
                  onPressed: _takePhoto,
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Gallery'),
                  onPressed: _pickFromGallery,
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
