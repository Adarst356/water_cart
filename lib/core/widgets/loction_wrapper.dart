/// @Created by Adarsh Tiwari on 6/20/2026
/// Modified to use LocationService and avoid layout jumps/overflows.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/geo_location.dart';
import '../services/location_service.dart';
import '../utils/extensions.dart';

class LocationWrapper extends StatefulWidget {
  const LocationWrapper({
    super.key,
    required this.child,
    this.realtime = false,
    this.onLocation,
    this.distanceFilter = 10,
  });

  final Widget Function(GeoLocation position, Future<void> Function() refresh) child;
  final bool realtime;
  final int distanceFilter;
  final Function(GeoLocation position)? onLocation;

  @override
  State<LocationWrapper> createState() => _LocationWrapperState();
}

class _LocationWrapperState extends State<LocationWrapper> {
  final _locationService = LocationService.to;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    // Start fetching location after build
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _locationService.initLocation();
      
      if (widget.realtime) {
        _locationService.startRealtimeUpdates(distanceFilter: widget.distanceFilter);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final location = _locationService.currentLocation.value;
      final error = _locationService.error.value;
      final loading = _locationService.isLoading.value;

      if (location != null) {
        return widget.child(location, _locationService.initLocation);
      }

      if (loading) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 10,
              height: 10,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 8),
            Text(
              'Locating...',
              style: context.textStyle.labelSmall,
            ),
          ],
        );
      }

      if (error != null) {
        return InkWell(
          onTap: () => _locationService.initLocation(forceRefresh: true),
          child: Text(
            'Tap to retry location',
            style: context.textStyle.labelSmall?.copyWith(
              color: context.colorScheme.primary,
            ),
          ),
        );
      }

      return Text('Select Location', style: context.textStyle.labelSmall);
    });
  }
}
