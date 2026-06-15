import 'package:tada_tracking_system/models/location_data.dart';
import 'package:tada_tracking_system/services/core/local_database_service.dart';
import 'package:tada_tracking_system/services/session/session_state_manager.dart';
import 'package:tada_tracking_system/services/session/service_lifecycle_controller.dart';
import 'package:tada_tracking_system/services/session/error_recovery_mechanism.dart';

/// Detects and resumes active sessions on app startup.
///
/// Handles session validation, GPS point restoration, and service resumption.
/// Ensures idempotency - multiple calls return same result without side effects.
abstract class AutoResumeManager {
  /// Check for active session and resume if found.
  ///
  /// Returns true if session found and resumed successfully.
  /// Returns false if no session found or session validation failed.
  /// Cleans up orphaned sessions if detected.
  ///
  /// Idempotent: Multiple consecutive calls return same result.
  Future<bool> attemptAutoResume();

  /// Restore GPS points from persistent storage.
  ///
  /// Retrieves all GPS points from Hive database.
  /// Skips corrupted points and logs errors.
  /// Preserves original timestamp and accuracy of each point.
  Future<List<LocationData>> restoreGpsPoints();

  /// Validate session state before resuming.
  ///
  /// Checks session integrity and consistency.
  /// Returns true if session is valid and can be resumed.
  /// Returns false if session is corrupted or invalid.
  Future<bool> validateSessionState(ActiveSession session);
}

/// Default implementation of AutoResumeManager.
class DefaultAutoResumeManager implements AutoResumeManager {
  final SessionStateManager _sessionManager;
  final ServiceLifecycleController _serviceController;
  final ErrorRecoveryMechanism? _errorRecovery;
  bool _resumeAttempted = false;
  bool _lastResumeResult = false;

  DefaultAutoResumeManager({
    required SessionStateManager sessionManager,
    required ServiceLifecycleController serviceController,
    ErrorRecoveryMechanism? errorRecovery,
  })  : _sessionManager = sessionManager,
        _serviceController = serviceController,
        _errorRecovery = errorRecovery;

  @override
  Future<bool> attemptAutoResume() async {
    try {
      // Idempotency: Return cached result if already attempted
      if (_resumeAttempted) {
        print('ℹ️  [AutoResumeManager] Auto-resume already attempted, returning cached result: $_lastResumeResult');
        return _lastResumeResult;
      }

      print('🔍 [AutoResumeManager] Checking for active session...');

      // Step 1: Check for active session
      final session = await _sessionManager.getActiveSession();

      if (session == null) {
        print('ℹ️  [AutoResumeManager] No active session found');
        _resumeAttempted = true;
        _lastResumeResult = false;
        return false;
      }

      print('✓ [AutoResumeManager] Active session found: ${session.visitId}');

      // Step 2: Validate session integrity
      final isValid = await validateSessionState(session);

      if (!isValid) {
        print('⚠️  [AutoResumeManager] Session validation failed, cleaning up orphaned session');
        
        // Use error recovery to clean up orphaned session if available
        if (_errorRecovery != null) {
          await _errorRecovery!.cleanupOrphanedSession();
        } else {
          await _sessionManager.clearActiveSession();
        }
        
        _resumeAttempted = true;
        _lastResumeResult = false;
        return false;
      }

      print('✓ [AutoResumeManager] Session validation passed');

      // Step 3: Restore GPS points from storage
      final points = await restoreGpsPoints();
      print('✓ [AutoResumeManager] Restored ${points.length} GPS points');

      // Step 4: Resume background service
      await _serviceController.startTracking(session.visitId, session.visitType);
      print('✓ [AutoResumeManager] Background service resumed');

      print('✅ [AutoResumeManager] Auto-resume completed successfully');
      _resumeAttempted = true;
      _lastResumeResult = true;
      return true;
    } catch (e) {
      print('❌ [AutoResumeManager] Auto-resume failed: $e');
      
      // Log error if error recovery available
      if (_errorRecovery != null) {
        await _errorRecovery!.logErrorState('AUTO_RESUME_FAILED', e.toString());
      }
      
      _resumeAttempted = true;
      _lastResumeResult = false;
      return false;
    }
  }

  @override
  Future<List<LocationData>> restoreGpsPoints() async {
    try {
      final points = await LocalDatabaseService.getAllLocations();
      print('✓ [AutoResumeManager] Retrieved ${points.length} GPS points from storage');
      return points;
    } catch (e) {
      print('❌ [AutoResumeManager] Error restoring GPS points: $e');
      return [];
    }
  }

  @override
  Future<bool> validateSessionState(ActiveSession session) async {
    try {
      // Validation checks
      if (session.visitId.isEmpty) {
        print('⚠️  [AutoResumeManager] Invalid session: empty visitId');
        return false;
      }

      if (session.startTime.isAfter(DateTime.now())) {
        print('⚠️  [AutoResumeManager] Invalid session: startTime in future');
        return false;
      }

      if (session.pointsCollected < 0) {
        print('⚠️  [AutoResumeManager] Invalid session: negative pointsCollected');
        return false;
      }

      print('✓ [AutoResumeManager] Session validation passed');
      return true;
    } catch (e) {
      print('❌ [AutoResumeManager] Error validating session: $e');
      return false;
    }
  }
}
