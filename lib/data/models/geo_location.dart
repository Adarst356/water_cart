import 'dart:collection';
import 'package:geolocator/geolocator.dart';

class GeoLocation {
  /// --- Position fields ---
  final double latitude;
  final double longitude;
  final double accuracy;
  final double altitude;
  final double heading;
  final double speed;
  final double speedAccuracy;
  final DateTime timestamp;

  /// --- Placemark fields ---
  final String? nativeFullAddress;
  final String? name;
  final String? street;
  final String? isoCountryCode;
  final String? country;
  final String? postalCode;
  final String? administrativeArea;
  final String? subAdministrativeArea;
  final String? locality;
  final String? subLocality;
  final String? thoroughfare;
  final String? subThoroughfare;

  const GeoLocation({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.altitude,
    required this.heading,
    required this.speed,
    required this.speedAccuracy,
    required this.timestamp,
    this.nativeFullAddress,
    this.name,
    this.street,
    this.isoCountryCode,
    this.country,
    this.postalCode,
    this.administrativeArea,
    this.subAdministrativeArea,
    this.locality,
    this.subLocality,
    this.thoroughfare,
    this.subThoroughfare,
  });

  /// Helper: Full address
  String get fullAddress {
    if (nativeFullAddress != null && nativeFullAddress!.isNotEmpty) {
      return nativeFullAddress!;
    }


    final values = [
      name, thoroughfare, subThoroughfare, street, subLocality, locality,
      administrativeArea, postalCode, country
    ].where((e) => e != null && e.trim().isNotEmpty).map((e) => e!.trim());

    final unique = LinkedHashSet<String>.from(values);
    return unique.join(', ');
  }

  /// Helper: short address (good for overlay)
  String get shortAddress {
    return [
      subLocality,
      locality,
      administrativeArea,
    ].where((e) => e != null && e!.isNotEmpty).join(', ');
  }

  /// Helper: address with position
  String get addressWithPosition {
    return 'Lat: $latitude, Long: $longitude\n$fullAddress';
  }

  /// Convert to JSON (for API / storage)
  Map<String, dynamic> toJson() {
    return {
      "latitude": latitude,
      "longitude": longitude,
      "accuracy": accuracy,
      "altitude": altitude,
      "heading": heading,
      "speed": speed,
      "speedAccuracy": speedAccuracy,
      "timestamp": timestamp.toIso8601String(),
      "nativeFullAddress": nativeFullAddress,
      "name": name,
      "street": street,
      "country": country,
      "postalCode": postalCode,
      "administrativeArea": administrativeArea,
      "locality": locality,
      "subLocality": subLocality,
    };
  }
}