import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '_place_detail_wrapper.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final Completer<GoogleMapController> _controller = Completer();
  CameraPosition _initialCamera = const CameraPosition(target: LatLng(41.015137, 28.979530), zoom: 12);
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _determinePosition().then((pos) {
      final cam = CameraPosition(target: LatLng(pos.latitude, pos.longitude), zoom: 14);
      setState(() {
        _initialCamera = cam;
        _markers.add(Marker(markerId: const MarkerId('me'), position: cam.target, infoWindow: const InfoWindow(title: 'You')));
        // For demo add some mock markers
        _markers.add(Marker(
          markerId: const MarkerId('p1'),
          position: const LatLng(41.021, 28.975),
          infoWindow: const InfoWindow(title: 'Sample Place 1'),
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const PlaceDetailWrapper(),
            ));
          },
        ));
      });
    });
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied, we cannot request permissions.');
    }

    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.best);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Map')),
      body: GoogleMap(
        initialCameraPosition: _initialCamera,
        myLocationEnabled: true,
        markers: _markers,
        onMapCreated: (GoogleMapController controller) {
          _controller.complete(controller);
        },
        onTap: (latlng) {
          // On tap, add a temporary marker
          final id = 'tmp_${latlng.latitude}_${latlng.longitude}';
          setState(() {
            _markers.add(Marker(markerId: MarkerId(id), position: latlng, infoWindow: const InfoWindow(title: 'New Place')));
          });
        },
      ),
    );
  }
}
