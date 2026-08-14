import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import '../../data/models/geo_location.dart';
import '../utils/extensions.dart';

/// Centralized Location Service to handle permissions and location updates.
/// This ensures that once permission is granted, the location is fetched and 
/// updated globally across the app.
class LocationService extends GetxService {
  static LocationService get to => Get.find();

  final Rxn<GeoLocation> currentLocation = Rxn<GeoLocation>();
  final RxBool isLoading = false.obs;
  final RxnString error = RxnString();
  
  StreamSubscription<Position>? _positionStream;

  @override
  void onClose() {
    _positionStream?.cancel();
    super.onClose();
  }

  /// Initial entry point to start tracking or fetch location.
  Future<void> initLocation({bool forceRefresh = false}) async {
    if (isLoading.value && !forceRefresh) return;
    
    try {
      isLoading.value = true;
      error.value = null;

      // 1. Check if service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        error.value = 'Location services are disabled.';
        isLoading.value = false;
        return;
      }

      // 2. Check and request permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          error.value = 'Location permissions are denied.';
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        error.value = 'Location permissions are permanently denied.';
        return;
      }

      // 3. Get initial position quickly
      Position? position = await Geolocator.getLastKnownPosition();
      if (position != null) {
        currentLocation.value = await position.toGeoLocation();
      }

      // 4. Get fresh position
      position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10), // Add timeout
      );
      currentLocation.value = await position.toGeoLocation();
    } catch (e) {
      debugPrint("LocationService Error: $e");
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  /// Starts listening for location changes in real-time.
  void startRealtimeUpdates({int distanceFilter = 10}) {
    _positionStream?.cancel();
    _positionStream = Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilter,
      ),
    ).listen((position) async {
      currentLocation.value = await position.toGeoLocation();
    }, onError: (e) {
      debugPrint("LocationStream Error: $e");
    });
  }
}
