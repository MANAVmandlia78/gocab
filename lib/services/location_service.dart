import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../models/ride_model.dart';

class LocationService {
  LocationService._internal();
  static final LocationService instance = LocationService._internal();

  // Default fallback location (City Center)
  static const LocationPoint defaultPickup = LocationPoint(
    latitude: 12.9716,
    longitude: 77.5946,
    name: 'MG Road Metro Station',
    address: 'Mahatma Gandhi Rd, Central Business District, Bengaluru',
  );

  static const List<LocationPoint> sampleDestinations = [
    LocationPoint(
      latitude: 13.1986,
      longitude: 77.7066,
      name: 'Kempegowda International Airport (BLR)',
      address: 'KIAL Rd, Devanahalli, Bengaluru, Karnataka 560300',
    ),
    LocationPoint(
      latitude: 12.9784,
      longitude: 77.5726,
      name: 'KSR Bengaluru City Railway Station',
      address: 'Kempegowda, Sevashrama, Bengaluru 560023',
    ),
    LocationPoint(
      latitude: 12.9279,
      longitude: 77.6271,
      name: 'Koramangala 4th Block',
      address: '80 Feet Road, Near Sony World Signal, Koramangala',
    ),
    LocationPoint(
      latitude: 12.9856,
      longitude: 77.7289,
      name: 'International Tech Park (ITPB)',
      address: 'Whitefield Main Rd, Pattandur Agrahara, Whitefield',
    ),
    LocationPoint(
      latitude: 12.9916,
      longitude: 77.6946,
      name: 'Phoenix Marketcity Mall',
      address: 'Whitefield Main Rd, Mahadevapura, Bengaluru',
    ),
    LocationPoint(
      latitude: 12.9783,
      longitude: 77.6408,
      name: 'Indiranagar 100 Feet Road',
      address: '100 Feet Rd, HAL 2nd Stage, Indiranagar',
    ),
  ];

  Future<LocationPoint> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('Location services are disabled. Using fallback location.');
        return defaultPickup;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('Location permission denied. Using fallback location.');
          return defaultPickup;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('Location permission permanently denied. Using fallback location.');
        return defaultPickup;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 5),
        ),
      );

      return LocationPoint(
        latitude: position.latitude,
        longitude: position.longitude,
        name: 'Current Location',
        address:
            'Lat: ${position.latitude.toStringAsFixed(4)}, Lng: ${position.longitude.toStringAsFixed(4)}',
      );
    } catch (e) {
      debugPrint('Error getting GPS location ($e). Returning fallback.');
      return defaultPickup;
    }
  }

  // Calculate distance in kilometers using the Haversine formula
  double calculateDistanceKm(LocationPoint start, LocationPoint end) {
    const double earthRadiusKm = 6371.0;
    final double dLat = _degreesToRadians(end.latitude - start.latitude);
    final double dLon = _degreesToRadians(end.longitude - start.longitude);

    final double lat1 = _degreesToRadians(start.latitude);
    final double lat2 = _degreesToRadians(end.latitude);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        sin(dLon / 2) * sin(dLon / 2) * cos(lat1) * cos(lat2);
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    double distance = earthRadiusKm * c;
    if (distance < 1.0) {
      distance = 2.5; // minimum standard trip distance
    }
    return double.parse(distance.toStringAsFixed(1));
  }

  double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }
}
