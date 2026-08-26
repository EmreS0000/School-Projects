import 'package:flutter/material.dart';

class PlaceDetailPage extends StatelessWidget {
  final String id;
  final String title;
  final String description;

  const PlaceDetailPage({super.key, required this.id, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(description),
            const SizedBox(height: 12),
            const Text('Photos', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            // Placeholder for photos
            SizedBox(
              height: 120,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: const [
                  Card(child: SizedBox(width: 120, height: 120, child: Center(child: Text('Photo 1')))),
                  Card(child: SizedBox(width: 120, height: 120, child: Center(child: Text('Photo 2')))),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
