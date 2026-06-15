import 'package:tada_tracking_system/services/core/local_database_service.dart';
import 'package:tada_tracking_system/services/session/session_state_manager.dart';
import 'package:tada_tracking_system/services/session/service_lifecycle_controller.dart';

/// Handles error recovery including orphaned sessions and service crashes.
///
/// Detects stale session state, cleans up orphaned sessions, and implements
/// retry logic with exponential backoff for transient failures.
abstract class ErrorRecoveryMechanism {
  /// Detect and recover from service crash.
  ///
  /// Checks for inconsistent state and attempts recovery.
  /// Throws [Exception] if recovery fails.
  Future<void> recoverFromCrash();

  /// Handle orphaned sessions (session state exists but service not running).
  ///
  /// Attempts to recover GPS points from orphaned session.
  /// Cleans up orphaned state after recovery.
  /// No-op if no orphaned session exists.
  Future<void> cleanupOrphanedSession();

  /// Retry failed service start with exponential backoff.
  ///
  /// Attempts to start service up to maxAttempts times.
  /// Uses exponential backoff: 1s, 2s, 4s between attempts.
  /// Returns true if any attempt succeeds, false if all fail.
  Future<bool> retryServiceStart(int maxAttempts);

  /// Log error state for debugging and diagnostics.
  ///
  /// Records error code and details for later analysis.
  Future<void> logErrorState(String errorCode, String details);
}

/// Default implementation of ErrorRecoveryMechanism.
class DefaultErrorRecoveryMechanism implements ErrorRecoveryMechanism {
  final SessionStateManager _sessionManager;
  final ServiceLifecycleController _serviceController;
  final List<String> _errorLog = [];

  DefaultErrorRecoveryMechanism({
    required SessionStateManager sessionManager,
    required ServiceLifecycleController serviceController,
  })  : _sessionManager = sessionManager,
        _serviceController = serviceController;

  @override
  Future<void> recoverFromCrash() async {
    try {
      print('🔧 [ErrorRecoveryMechanism] Attempting to recover from crash...');

      // Check for inconsistent state
      final session = await _sessionManager.getActiveSession();
      final isRunning = await _serviceController.isServiceRunning();

      if (session != null && !isRunning) {
        print('⚠️  [ErrorRecoveryMechanism] Detected orphaned session - service crashed');
        await cleanupOrphanedSession();
      } else if (session == null && isRunning) {
        print('⚠️  [ErrorRecoveryMechanism] Detected inconsistent state - service running but no session');
        await _serviceController.stopTracking();
      }

      print('✓ [ErrorRecoveryMechanism] Crash recovery completed');
    } catch (e) {
      print('❌ [ErrorRecoveryMechanism] Error during crash recovery: $e');
      await logErrorState('CRASH_RECOVERY_FAILED', e.toString());
      rethrow;
    }
  }

  @override
  Future<void> cleanupOrphanedSession() async {
    try {
      final session = await _sessionManager.getActiveSession();
      final isRunning = await _serviceController.isServiceRunning();

      // Detect orphaned session: state exists but service not running
      if (session == null || isRunning) {
        print('ℹ️  [ErrorRecoveryMechanism] No orphaned session to clean up');
        return;
      }

      print('🧹 [ErrorRecoveryMechanism] Cleaning up orphaned session: ${session.visitId}');

      // Attempt to recover GPS points
      try {
        final points = await LocalDatabaseService.getAllLocations();

        if (points.isNotEmpty) {
          print('✓ [ErrorRecoveryMechanism] Recovered ${points.length} GPS points from orphaned session');
          await logErrorState('ORPHANED_SESSION_RECOVERED', 'Recovered ${points.length} points from ${session.visitId}');
        }
      } catch (e) {
        print('⚠️  [ErrorRecoveryMechanism] Could not recover GPS points: $e');
      }

      // Clear orphaned session state
      await _sessionManager.clearActiveSession();
      print('✓ [ErrorRecoveryMechanism] Orphaned session cleaned up');
    } catch (e) {
      print('❌ [ErrorRecoveryMechanism] Error cleaning up orphaned session: $e');
      await logErrorState('ORPHANED_CLEANUP_FAILED', e.toString());
      rethrow;
    }
  }

  @override
  Future<bool> retryServiceStart(int maxAttempts) async {
    try {
      print('🔄 [ErrorRecoveryMechanism] Retrying service start (max attempts: $maxAttempts)');

      for (int attempt = 1; attempt <= maxAttempts; attempt++) {
        try {
          print('📍 [ErrorRecoveryMechanism] Attempt $attempt/$maxAttempts');

          // Get current session
          final session = await _sessionManager.getActiveSession();

          if (session == null) {
            print('⚠️  [ErrorRecoveryMechanism] No active session to resume');
            return false;
          }

          // Try to start service
          await _serviceController.startTracking(session.visitId, session.visitType);
          print('✓ [ErrorRecoveryMechanism] Service started successfully on attempt $attempt');
          return true;
        } catch (e) {
          print('⚠️  [ErrorRecoveryMechanism] Attempt $attempt failed: $e');

          if (attempt < maxAttempts) {
            // Exponential backoff: 1s, 2s, 4s
            final backoffSeconds = 1 << (attempt - 1); // 2^(attempt-1)
            print('⏳ [ErrorRecoveryMechanism] Waiting ${backoffSeconds}s before retry...');
            await Future.delayed(Duration(seconds: backoffSeconds));
          }
        }
      }

      print('❌ [ErrorRecoveryMechanism] All retry attempts exhausted');
      await logErrorState('SERVICE_START_FAILED', 'Failed after $maxAttempts attempts');
      return false;
    } catch (e) {
      print('❌ [ErrorRecoveryMechanism] Error during retry logic: $e');
      await logErrorState('RETRY_LOGIC_ERROR', e.toString());
      return false;
    }
  }

  @override
  Future<void> logErrorState(String errorCode, String details) async {
    try {
      final timestamp = DateTime.now().toIso8601String();
      final logEntry = '[$timestamp] $errorCode: $details';
      _errorLog.add(logEntry);

      print('📋 [ErrorRecoveryMechanism] Error logged: $logEntry');

      // Keep only last 100 entries
      if (_errorLog.length > 100) {
        _errorLog.removeAt(0);
      }
    } catch (e) {
      print('❌ [ErrorRecoveryMechanism] Error logging error state: $e');
    }
  }

  /// Get error log for diagnostics.
  List<String> getErrorLog() => List.unmodifiable(_errorLog);

  /// Clear error log.
  void clearErrorLog() {
    _errorLog.clear();
    print('✓ [ErrorRecoveryMechanism] Error log cleared');
  }
}
