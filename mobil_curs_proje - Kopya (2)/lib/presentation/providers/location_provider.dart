import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationProvider extends ChangeNotifier {
  Position? _currentPosition;
  bool _isLoading = false;
  String? _error;
  bool _permissionDenied = false;
  bool _serviceDisabled = false;

  Position? get currentPosition => _currentPosition;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get permissionDenied => _permissionDenied;
  bool get serviceDisabled => _serviceDisabled;
  bool get hasLocation => _currentPosition != null;

  Future<bool> checkLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    try {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _serviceDisabled = true;
        _error = 'Location services are disabled. Please enable location services.';
        notifyListeners();
        return false;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _permissionDenied = true;
          _error = 'Location permissions are denied.';
          notifyListeners();
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _permissionDenied = true;
        _error = 'Location permissions are permanently denied. Please enable them in app settings.';
        notifyListeners();
        return false;
      }

      _permissionDenied = false;
      _serviceDisabled = false;
      _error = null;
      return true;
    } catch (e) {
      _error = 'Error checking location permission: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  Future<void> getCurrentLocation() async {
    _isLoading = true;
    _error = null;
    _permissionDenied = false;
    _serviceDisabled = false;
    notifyListeners();

    try {
      final hasPermission = await checkLocationPermission();
      if (!hasPermission) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      _error = null;
    } catch (e) {
      if (e.toString().contains('timeout')) {
        _error = 'Location request timed out. Please try again.';
      } else if (e.toString().contains('permission')) {
        _error = 'Location permission denied.';
        _permissionDenied = true;
      } else {
        _error = 'Error getting location: ${e.toString()}';
      }
      _currentPosition = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshLocation() async {
    await getCurrentLocation();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

