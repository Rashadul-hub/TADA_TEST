/// Utility function for formatting duration in seconds to HH:MM:SS format
/// 
/// This is a shared utility to avoid code duplication across multiple screens
/// 
/// Example:
/// ```dart
/// formatDuration(3665) // Returns "01:01:05"
/// formatDuration(125)  // Returns "00:02:05"
/// ```
String formatDuration(int seconds) {
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  final secs = seconds % 60;
  return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
}
