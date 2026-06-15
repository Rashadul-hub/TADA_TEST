
/// Data model for destination verification in Mixed Mode PUBLIC segments.
/// Stores all data needed for HR verification including coordinates, timestamps,
/// distances, and GPS trail.
class DestinationVerification {
  final String id; // UUID
  final String visitId;
  final String publicSegmentId;
  
  // Destination info
  final double destinationLatitude;
  final double destinationLongitude;
  final String destinationName;
  
  // Starting point info
  final double currentLocationLatitude;
  final double currentLocationLongitude;
  final String currentLocationName;
  
  // Timing
  final DateTime segmentStartTime;
  final DateTime? verificationTimestamp;
  
  // Status
  final bool isReached;
  
  // Distance metrics
  final double? actualDistance; // meters (GPS trail)
  final double? straightLineDistance; // meters (Haversine)
  
  // GPS trail for verification
  final List<Map<String, dynamic>> gpsTrail;
  
  // Metadata
  final String? officerId;
  final String? deviceId;

  DestinationVerification({
    required this.id,
    required this.visitId,
    required this.publicSegmentId,
    required this.destinationLatitude,
    required this.destinationLongitude,
    required this.destinationName,
    required this.currentLocationLatitude,
    required this.currentLocationLongitude,
    required this.currentLocationName,
    required this.segmentStartTime,
    this.verificationTimestamp,
    this.isReached = false,
    this.actualDistance,
    this.straightLineDistance,
    this.gpsTrail = const [],
    this.officerId,
    this.deviceId,
  });

  /// Validate coordinates are within valid ranges
  bool validateCoordinates() {
    return destinationLatitude.abs() <= 90 &&
           destinationLongitude.abs() <= 180 &&
           currentLocationLatitude.abs() <= 90 &&
           currentLocationLongitude.abs() <= 180;
  }

  /// Convert to Map for Hive serialization
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'visitId': visitId,
      'publicSegmentId': publicSegmentId,
      'destinationLatitude': destinationLatitude,
      'destinationLongitude': destinationLongitude,
      'destinationName': destinationName,
      'currentLocationLatitude': currentLocationLatitude,
      'currentLocationLongitude': currentLocationLongitude,
      'currentLocationName': currentLocationName,
      'segmentStartTime': segmentStartTime.toIso8601String(),
      'verificationTimestamp': verificationTimestamp?.toIso8601String(),
      'isReached': isReached,
      'actualDistance': actualDistance,
      'straightLineDistance': straightLineDistance,
      'gpsTrail': gpsTrail,
      'officerId': officerId,
      'deviceId': deviceId,
    };
  }

  /// Create from Map for Hive deserialization
  factory DestinationVerification.fromMap(Map<String, dynamic> map) {
    return DestinationVerification(
      id: map['id'] as String,
      visitId: map['visitId'] as String,
      publicSegmentId: map['publicSegmentId'] as String,
      destinationLatitude: (map['destinationLatitude'] as num).toDouble(),
      destinationLongitude: (map['destinationLongitude'] as num).toDouble(),
      destinationName: map['destinationName'] as String,
      currentLocationLatitude: (map['currentLocationLatitude'] as num).toDouble(),
      currentLocationLongitude: (map['currentLocationLongitude'] as num).toDouble(),
      currentLocationName: map['currentLocationName'] as String,
      segmentStartTime: DateTime.parse(map['segmentStartTime'] as String),
      verificationTimestamp: map['verificationTimestamp'] != null
          ? DateTime.parse(map['verificationTimestamp'] as String)
          : null,
      isReached: map['isReached'] as bool? ?? false,
      actualDistance: (map['actualDistance'] as num?)?.toDouble(),
      straightLineDistance: (map['straightLineDistance'] as num?)?.toDouble(),
      gpsTrail: (map['gpsTrail'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      officerId: map['officerId'] as String?,
      deviceId: map['deviceId'] as String?,
    );
  }

  /// Create a copy with updated fields
  DestinationVerification copyWith({
    String? id,
    String? visitId,
    String? publicSegmentId,
    double? destinationLatitude,
    double? destinationLongitude,
    String? destinationName,
    double? currentLocationLatitude,
    double? currentLocationLongitude,
    String? currentLocationName,
    DateTime? segmentStartTime,
    DateTime? verificationTimestamp,
    bool? isReached,
    double? actualDistance,
    double? straightLineDistance,
    List<Map<String, dynamic>>? gpsTrail,
    String? officerId,
    String? deviceId,
  }) {
    return DestinationVerification(
      id: id ?? this.id,
      visitId: visitId ?? this.visitId,
      publicSegmentId: publicSegmentId ?? this.publicSegmentId,
      destinationLatitude: destinationLatitude ?? this.destinationLatitude,
      destinationLongitude: destinationLongitude ?? this.destinationLongitude,
      destinationName: destinationName ?? this.destinationName,
      currentLocationLatitude: currentLocationLatitude ?? this.currentLocationLatitude,
      currentLocationLongitude: currentLocationLongitude ?? this.currentLocationLongitude,
      currentLocationName: currentLocationName ?? this.currentLocationName,
      segmentStartTime: segmentStartTime ?? this.segmentStartTime,
      verificationTimestamp: verificationTimestamp ?? this.verificationTimestamp,
      isReached: isReached ?? this.isReached,
      actualDistance: actualDistance ?? this.actualDistance,
      straightLineDistance: straightLineDistance ?? this.straightLineDistance,
      gpsTrail: gpsTrail ?? this.gpsTrail,
      officerId: officerId ?? this.officerId,
      deviceId: deviceId ?? this.deviceId,
    );
  }

  @override
  String toString() {
    return 'DestinationVerification(id: $id, visitId: $visitId, destination: $destinationName, isReached: $isReached)';
  }
}
