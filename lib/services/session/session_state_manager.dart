import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tada_tracking_system/models/app_state.dart';

/// Represents an active visit session with metadata for recovery and diagnostics.
class ActiveSession {
  final String visitId;
  final VisitType visitType;
  final DateTime startTime;
  final int pointsCollected;
  final String? lastKnownLocation;
  final DateTime? lastUpdateTime;

  const ActiveSession({
    required this.visitId,
    required this.visitType,
    required this.startTime,
    required this.pointsCollected,
    this.lastKnownLocation,
    this.lastUpdateTime,
  });

  /// Serialize session to JSON-compatible map
  Map<String, dynamic> toMap() => {
    'visitId': visitId,
    'visitType': visitType.toString(),
    'startTime': startTime.toIso8601String(),
    'pointsCollected': pointsCollected,
    'lastKnownLocation': lastKnownLocation,
    'lastUpdateTime': lastUpdateTime?.toIso8601String(),
  };

  /// Deserialize session from JSON-compatible map
  static ActiveSession fromMap(Map<String, dynamic> map) {
    try {
      return ActiveSession(
        visitId: map['visitId'] as String,
        visitType: VisitType.values.firstWhere(
          (e) => e.toString() == map['visitType'],
          orElse: () => VisitType.public,
        ),
        startTime: DateTime.parse(map['startTime'] as String),
        pointsCollected: map['pointsCollected'] as int? ?? 0,
        lastKnownLocation: map['lastKnownLocation'] as String?,
        lastUpdateTime: map['lastUpdateTime'] != null
            ? DateTime.parse(map['lastUpdateTime'] as String)
            : null,
      );
    } catch (e) {
      throw FormatException('Failed to deserialize ActiveSession: $e');
    }
  }

  /// Pretty-print session state for logging and debugging
  String prettyPrint() {
    if (visitId.isEmpty) {
      return 'No active session';
    }
    return '''
Active Session:
  Visit ID: $visitId
  Visit Type: ${visitType.toString().split('.').last}
  Start Time: ${startTime.toIso8601String()}
  Points Collected: $pointsCollected
  Last Known Location: ${lastKnownLocation ?? 'N/A'}
  Last Update: ${lastUpdateTime?.toIso8601String() ?? 'N/A'}
''';
  }

  @override
  String toString() => 'ActiveSession(visitId=$visitId, type=$visitType, points=$pointsCollected)';
}

/// Manages persistent session state in SharedPreferences.
///
/// Handles saving, retrieving, and clearing active session state across app lifecycle events.
/// Ensures atomic writes and graceful handling of corrupted data.
abstract class SessionStateManager {
  /// Save active session state to persistent storage.
  ///
  /// Performs atomic write to SharedPreferences with all-or-nothing semantics.
  /// Initializes pointsCollected to 0 and startTime to current time.
  ///
  /// Throws [ArgumentError] if visitId is empty or visitType is null.
  /// Throws [Exception] if SharedPreferences write fails.
  Future<void> saveActiveSession(String visitId, VisitType visitType);

  /// Retrieve active session state if one exists.
  ///
  /// Returns null if no session found or session data is corrupted.
  /// Logs corruption errors without throwing exception.
  Future<ActiveSession?> getActiveSession();

  /// Clear session state from persistent storage.
  ///
  /// Called when visit ends to clean up session metadata.
  /// Atomic operation - either fully clears or fails completely.
  Future<void> clearActiveSession();

  /// Check if a session is currently active.
  ///
  /// Returns true if valid session exists in SharedPreferences, false otherwise.
  Future<bool> isSessionActive();

  /// Update points collected count in active session.
  ///
  /// Increments the pointsCollected counter in the active session.
  /// No-op if no active session exists.
  Future<void> updatePointsCollected(int count);
}

/// Default implementation of SessionStateManager using SharedPreferences.
class SharedPreferencesSessionManager implements SessionStateManager {
  static const String _sessionKey = 'active_session';
  late SharedPreferences _prefs;
  bool _initialized = false;

  /// Initialize the manager with SharedPreferences instance.
  Future<void> initialize() async {
    if (!_initialized) {
      _prefs = await SharedPreferences.getInstance();
      _initialized = true;
    }
  }

  @override
  Future<void> saveActiveSession(String visitId, VisitType visitType) async {
    await initialize();

    if (visitId.isEmpty) {
      throw ArgumentError('visitId cannot be empty');
    }

    try {
      final session = ActiveSession(
        visitId: visitId,
        visitType: visitType,
        startTime: DateTime.now(),
        pointsCollected: 0,
      );

      final sessionJson = jsonEncode(session.toMap());
      final success = await _prefs.setString(_sessionKey, sessionJson);

      if (!success) {
        throw Exception('Failed to write session to SharedPreferences');
      }

      print('✓ [SessionStateManager] Session saved: $visitId (${visitType.toString().split('.').last})');
    } catch (e) {
      print('❌ [SessionStateManager] Error saving session: $e');
      rethrow;
    }
  }

  @override
  Future<ActiveSession?> getActiveSession() async {
    await initialize();

    try {
      final sessionJson = _prefs.getString(_sessionKey);

      if (sessionJson == null) {
        return null;
      }

      final sessionMap = jsonDecode(sessionJson) as Map<String, dynamic>;
      final session = ActiveSession.fromMap(sessionMap);

      return session;
    } catch (e) {
      print('⚠️  [SessionStateManager] Error retrieving session (treating as corrupted): $e');
      return null;
    }
  }

  @override
  Future<void> clearActiveSession() async {
    await initialize();

    try {
      final success = await _prefs.remove(_sessionKey);

      if (success) {
        print('✓ [SessionStateManager] Session cleared');
      }
    } catch (e) {
      print('❌ [SessionStateManager] Error clearing session: $e');
      rethrow;
    }
  }

  @override
  Future<bool> isSessionActive() async {
    final session = await getActiveSession();
    return session != null;
  }

  @override
  Future<void> updatePointsCollected(int count) async {
    await initialize();

    try {
      final session = await getActiveSession();

      if (session == null) {
        return;
      }

      final updatedSession = ActiveSession(
        visitId: session.visitId,
        visitType: session.visitType,
        startTime: session.startTime,
        pointsCollected: session.pointsCollected + count,
        lastKnownLocation: session.lastKnownLocation,
        lastUpdateTime: DateTime.now(),
      );

      final sessionJson = jsonEncode(updatedSession.toMap());
      await _prefs.setString(_sessionKey, sessionJson);
    } catch (e) {
      print('⚠️  [SessionStateManager] Error updating points collected: $e');
    }
  }
}
