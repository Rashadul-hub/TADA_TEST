import 'package:intl/intl.dart';

class LocationData {
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final double accuracy;
  final double altitude;
  final double speed;
  final double heading; // Direction user is facing (0-360 degrees)

  LocationData({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    required this.accuracy,
    required this.altitude,
    required this.speed,
    this.heading = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'timestamp': timestamp.toIso8601String(),
      'accuracy': accuracy,
      'altitude': altitude,
      'speed': speed,
      'heading': heading,
    };
  }

  factory LocationData.fromMap(Map<String, dynamic> map) {
    return LocationData(
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
      timestamp: DateTime.parse(map['timestamp'] as String),
      accuracy: map['accuracy'] as double,
      altitude: map['altitude'] as double,
      speed: map['speed'] as double,
      heading: (map['heading'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  String toString() =>
      'LocationData(lat: $latitude, lng: $longitude, time: ${DateFormat('HH:mm:ss').format(timestamp)}, heading: $heading°)';
}
