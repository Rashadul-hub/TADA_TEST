/// Represents a single entry in the odometer history for a mixed mode visit.
/// 
/// Each entry captures the odometer reading at a specific point in time,
/// along with the mode, GPS coordinates, and event type.
class OdometerHistoryEntry {
  /// Timestamp when this entry was created
  final DateTime timestamp;
  
  /// Odometer reading value in kilometers
  final double odometer;
  
  /// Mode at the time of this entry (PRIVATE or PUBLIC)
  final String mode;
  
  /// GPS latitude coordinate
  final double? latitude;
  
  /// GPS longitude coordinate
  final double? longitude;
  
  /// Type of event that triggered this entry
  /// Valid values: START, SWITCH_TO_PUBLIC, SWITCH_TO_PRIVATE, END
  final String eventType;

  OdometerHistoryEntry({
    required this.timestamp,
    required this.odometer,
    required this.mode,
    this.latitude,
    this.longitude,
    required this.eventType,
  }) {
    // Validate odometer is non-negative
    if (odometer < 0) {
      throw ArgumentError('Odometer reading cannot be negative: $odometer');
    }
    
    // Validate mode
    if (mode != 'PRIVATE' && mode != 'PUBLIC') {
      throw ArgumentError('Invalid mode: $mode. Must be PRIVATE or PUBLIC');
    }
    
    // Validate event type
    const validEventTypes = ['START', 'SWITCH_TO_PUBLIC', 'SWITCH_TO_PRIVATE', 'END'];
    if (!validEventTypes.contains(eventType)) {
      throw ArgumentError('Invalid event type: $eventType. Must be one of $validEventTypes');
    }
  }

  /// Convert to JSON for backend submission
  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'odometer': odometer,
      'mode': mode,
      'latitude': latitude,
      'longitude': longitude,
      'eventType': eventType,
    };
  }

  /// Create from JSON
  factory OdometerHistoryEntry.fromJson(Map<String, dynamic> json) {
    return OdometerHistoryEntry(
      timestamp: DateTime.parse(json['timestamp'] as String),
      odometer: (json['odometer'] as num).toDouble(),
      mode: json['mode'] as String,
      latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
      eventType: json['eventType'] as String,
    );
  }

  @override
  String toString() {
    return 'OdometerHistoryEntry(timestamp: $timestamp, odometer: $odometer, mode: $mode, '
        'latitude: $latitude, longitude: $longitude, eventType: $eventType)';
  }
}
