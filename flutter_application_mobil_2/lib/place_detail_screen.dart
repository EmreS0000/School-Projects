import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'place.dart';

class PlaceDetailScreen extends StatelessWidget {
  final Place place;

  const PlaceDetailScreen({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    final imagePath = place.imageUrls.isNotEmpty ? place.imageUrls.first : null;
    final isRemote = imagePath != null && imagePath.startsWith('http');

    return Scaffold(
      appBar: AppBar(title: Text(place.name)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (imagePath != null)
            SizedBox(
              height: 250,
              child: isRemote
                  ? Image.network(imagePath, fit: BoxFit.cover)
                  : Image.file(File(imagePath), fit: BoxFit.cover),
            )
          else
            const SizedBox(
              height: 250,
              child: Center(child: Icon(Icons.image_not_supported, size: 50)),
            ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  place.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
          Expanded(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(place.latitude, place.longitude),
                zoom: 15,
              ),
              markers: {
                Marker(markerId: MarkerId(place.id), position: LatLng(place.latitude, place.longitude)),
              },
            ),
          ),
        ],
      ),
    );
  }
}