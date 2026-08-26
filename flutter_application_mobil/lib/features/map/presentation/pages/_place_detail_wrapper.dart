import 'package:flutter/material.dart';
import '../../../places/presentation/pages/place_detail_page.dart';

class PlaceDetailWrapper extends StatelessWidget {
  const PlaceDetailWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // In real app we would pass the place id and fetch full details
    return const PlaceDetailPage(id: 'p1', title: 'Sample Place 1', description: 'This is a sample place added for demonstration.');
  }
}
