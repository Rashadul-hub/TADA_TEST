import 'dart:convert';

/// Debug logger utility for printing JSON-formatted data
class DebugLogger {
  static const bool _enableLogging = true;

  /// Print JSON response in formatted style
  static void logJsonResponse(String endpoint, Map<String, dynamic> data) {
    if (!_enableLogging) return;
    
    print('');
    print('═══════════════════════════════════════════════════════════════');
    print('📡 API RESPONSE: $endpoint');
    print('═══════════════════════════════════════════════════════════════');
    print(const JsonEncoder.withIndent('  ').convert(data));
    print('═══════════════════════════════════════════════════════════════');
    print('');
  }

  /// Print JSON request in formatted style
  static void logJsonRequest(String endpoint, Map<String, dynamic> data) {
    if (!_enableLogging) return;
    
    print('');
    print('═══════════════════════════════════════════════════════════════');
    print('📤 API REQUEST: $endpoint');
    print('═══════════════════════════════════════════════════════════════');
    print(const JsonEncoder.withIndent('  ').convert(data));
    print('═══════════════════════════════════════════════════════════════');
    print('');
  }

  /// Print state change in formatted style
  static void logStateChange(String stateName, Map<String, dynamic> data) {
    if (!_enableLogging) return;
    
    print('');
    print('═══════════════════════════════════════════════════════════════');
    print('🔄 STATE CHANGE: $stateName');
    print('═══════════════════════════════════════════════════════════════');
    print(const JsonEncoder.withIndent('  ').convert(data));
    print('═══════════════════════════════════════════════════════════════');
    print('');
  }

  /// Print GPS data in formatted style
  static void logGpsData(String action, Map<String, dynamic> data) {
    if (!_enableLogging) return;
    
    print('');
    print('═══════════════════════════════════════════════════════════════');
    print('📍 GPS DATA: $action');
    print('═══════════════════════════════════════════════════════════════');
    print(const JsonEncoder.withIndent('  ').convert(data));
    print('═══════════════════════════════════════════════════════════════');
    print('');
  }

  /// Print visit data in formatted style
  static void logVisitData(String action, Map<String, dynamic> data) {
    if (!_enableLogging) return;
    
    print('');
    print('═══════════════════════════════════════════════════════════════');
    print('🚗 VISIT DATA: $action');
    print('═══════════════════════════════════════════════════════════════');
    print(const JsonEncoder.withIndent('  ').convert(data));
    print('═══════════════════════════════════════════════════════════════');
    print('');
  }
}
