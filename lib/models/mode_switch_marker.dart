/// Represents a marker for a mode switch location on the map.
/// 
/// Used to display visual markers on the map showing where the user
/// switched between PRIVATE and PUBLIC modes during a mixed mode visit.
class ModeSwitchMarker {
  /// GPS latitude coordinate where the mode switch occurred
  final double latitude;
  
  /// GPS longitude coordinate where the mode switch occurred
  final double longitude;
  
  /// Timestamp when the mode switch occurred
  final DateTime timestamp;
  
  /// Type of mode switch
  /// Valid values: PRIVATE_TO_PUBLIC, PUBLIC_TO_PRIVATE
  final String switchType;

  ModeSwitchMarker({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    required this.switchType,
  }) {
    // Validate switch type
    if (switchType != 'PRIVATE_TO_PUBLIC' && switchType != 'PUBLIC_TO_PRIVATE') {
      throw ArgumentError(
        'Invalid switch type: $switchType. Must be PRIVATE_TO_PUBLIC or PUBLIC_TO_PRIVATE'
      );
    }
    
    // Validate latitude range
    if (latitude < -90 || latitude > 90) {
      throw ArgumentError('Invalid latitude: $latitude. Must be between -90 and 90');
    }
    
    // Validate longitude range
    if (longitude < -180 || longitude > 180) {
      throw ArgumentError('Invalid longitude: $longitude. Must be between -180 and 180');
    }
  }

  @override
  String toString() {
    return 'ModeSwitchMarker(latitude: $latitude, longitude: $longitude, '
        'timestamp: $timestamp, switchType: $switchType)';
  }
}
