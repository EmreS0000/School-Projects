import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:image_picker/image_picker.dart';

class ImageService {
  static final ImageService instance = ImageService._init();
  ImageService._init();

  final ImagePicker _picker = ImagePicker();

  Future<String?> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image == null) return null;

      return await _saveImage(image);
    } catch (e) {
      return null;
    }
  }

  Future<String?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) return null;

      return await _saveImage(image);
    } catch (e) {
      return null;
    }
  }

  Future<String> _saveImage(XFile image) async {
    final Directory appDir = await getApplicationDocumentsDirectory();
    final String imagesDir = path.join(appDir.path, 'place_images');
    
    final Directory directory = Directory(imagesDir);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    final String fileName = '${DateTime.now().millisecondsSinceEpoch}${path.extension(image.path)}';
    final String filePath = path.join(imagesDir, fileName);

    final File savedImage = File(image.path);
    await savedImage.copy(filePath);

    return filePath;
  }

  Future<bool> deleteImage(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) return false;
    
    try {
      final File file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}

