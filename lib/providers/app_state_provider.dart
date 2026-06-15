import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:tada_tracking_system/providers/visit_route_tracker_provider.dart';
import 'package:uuid/uuid.dart';
import '../models/app_state.dart';
import '../models/visit.dart';
import '../models/attendance.dart';
import '../models/exception_case.dart';
import '../models/location_data.dart';
import '../models/public_segment_cost.dart';
import '../services/backend/bi_submission_service.dart';
import '../services/core/local_database_service.dart';
import '../services/prototype_backend_service.dart';
import '../services/session/session_state_manager.dart';
import '../utils/debug_logger.dart';

final appStateProvider = StateNotifierProvider<AppStateNotifier, AppStateModel>(
  (ref) => AppStateNotifier(ref),
);

class AppStateNotifier extends StateNotifier<AppStateModel> {
  final Ref ref;
  AppStateNotifier(this.ref) : super(AppStateModel());

  /// State rehydration (device id, resumed visit id).
  void initializeSession({
    required String deviceId,
    String? activeVisitId,
    bool isLoggedIn = false,
    User? user,
    String? sessionId,
  }) {
    state = state.copyWith(
      deviceId: deviceId,
      activeVisitId: activeVisitId,
      appInitialized: true,
      isLoggedIn: isLoggedIn,
      user: user,
      sessionId: sessionId,
      visitStatus: activeVisitId != null ? VisitStatus.active : VisitStatus.completed,
    );
  }

  /// Mirrors POST /auth/login
  Future<bool> login(String officerId, String password) async {
    final deviceId = state.deviceId ?? 'unknown';
    state = state.copyWith(isProcessing: true, errorMessage: null);

    final result = await PrototypeBackendService.instance.login(
      officerId: officerId,
      password: password,
      deviceId: deviceId,
    );

    if (!result.ok) {
      state = state.copyWith(errorMessage: result.errorMessage, isProcessing: false);
      return false;
    }

    // FEATURE FIX: Persist login state to SharedPreferences
    if (result.user != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', true);
      await prefs.setString('session_id', result.sessionToken ?? '');
      await prefs.setString('user_id', result.user!.id);
      await prefs.setString('user_name', result.user!.name);
      await prefs.setString('user_role', result.user!.role);
      if (result.user!.email != null) await prefs.setString('user_email', result.user!.email!);
      if (result.user!.phone != null) await prefs.setString('user_phone', result.user!.phone!);
      if (result.user!.branch != null) await prefs.setString('user_branch', result.user!.branch!);
      print('✓ [AppStateNotifier] Login state persisted to SharedPreferences');
    }

    state = state.copyWith(
      isLoggedIn: true,
      sessionId: result.sessionToken,
      user: result.user,
      loginTimestamp: result.serverTime,
      isProcessing: false,
      errorMessage: null,
    );
    return true;
  }

  Future<void> logout() async {
    // Clear login state from SharedPreferences FIRST before clearing state
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('is_logged_in');
    await prefs.remove('session_id');
    await prefs.remove('user_id');
    await prefs.remove('user_name');
    await prefs.remove('user_role');
    await prefs.remove('user_email');
    await prefs.remove('user_phone');
    await prefs.remove('user_branch');
    await prefs.remove('active_visit_id');
    await prefs.remove('is_punched_in');
    await prefs.remove('punch_in_timestamp');
    await prefs.remove('start_odometer');
    await prefs.remove('start_odometer_image');

    // Also clear SessionManager
    final sessionManager = SharedPreferencesSessionManager();
    await sessionManager.clearActiveSession();
    
    // Clear Hive session box if it exists
    try {
      if (Hive.isBoxOpen('session')) {
        final sessionBox = Hive.box('session');
        await sessionBox.clear();
        print('✓ [AppStateNotifier] Hive session box cleared');
      }
    } catch (e) {
      print('⚠️  [AppStateNotifier] Error clearing Hive session box: $e');
    }

    print('✓ [AppStateNotifier] Login state cleared from SharedPreferences');

    // Reset app state completely
    state = AppStateModel(
      deviceId: state.deviceId,
      appInitialized: true,
    );
    
    print('✓ [AppStateNotifier] App state reset to logged out');
  }

  /// Mirrors POST /attendance/punch-in
  Future<void> punchIn(LocationData? location, String? photoPath) async {
    final user = state.user;
    if (user == null) return;

    state = state.copyWith(isProcessing: true);

    final rec = await PrototypeBackendService.instance.recordPunchIn(
      officerId: user.id,
      deviceId: state.deviceId ?? 'unknown',
      location: location,
      photoPath: photoPath,
    );

    final attendance = Attendance(
      id: rec.recordId,
      officerId: user.id,
      punchInTime: rec.serverTimestamp,
      punchInLocation: location,
      punchInPhotoPath: photoPath,
      date: rec.serverTimestamp,
      status: 'present',
    );

    // FEATURE FIX: Persist punched-in state to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_punched_in', true);
    await prefs.setString('punch_in_timestamp', rec.serverTimestamp.toIso8601String());
    print('✓ [AppStateNotifier] Punched-in state persisted to SharedPreferences');

    state = state.copyWith(
      isPunchedIn: true,
      punchInTimestamp: rec.serverTimestamp,
      currentAttendance: attendance,
      isProcessing: false,
      errorMessage: null,
    );
  }

  /// Mirrors POST /attendance/punch-out
  Future<void> punchOut(LocationData? location, String? photoPath) async {
    final user = state.user;
    if (user == null || state.currentAttendance == null) return;

    state = state.copyWith(isProcessing: true);

    final rec = await PrototypeBackendService.instance.recordPunchOut(
      officerId: user.id,
      deviceId: state.deviceId ?? 'unknown',
      location: location,
      photoPath: photoPath,
      punchInRecordId: state.currentAttendance!.id, // Link to punch-in record
    );

    final updatedAttendance = state.currentAttendance!.copyWith(
      punchOutTime: rec.serverTimestamp,
      punchOutLocation: location,
      punchOutPhotoPath: photoPath,
    );

    final updatedHistory = [...state.attendanceHistory, updatedAttendance];

    // FEATURE FIX: Clear punched-in state from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_punched_in', false);
    await prefs.remove('punch_in_timestamp');
    print('✓ [AppStateNotifier] Punched-in state cleared from SharedPreferences');

    state = state.copyWith(
      isPunchedIn: false,
      punchOutTimestamp: rec.serverTimestamp,
      currentAttendance: null,
      attendanceHistory: updatedHistory,
      isProcessing: false,
      errorMessage: null,
    );
  }

  Future<void> startVisit(VisitType type, {double? startOdometer, String? startOdometerImage}) async {
    final visitId = const Uuid().v4();
    final startTime = DateTime.now();

    final visit = Visit(
      id: visitId,
      officerId: state.user?.id ?? 'UNKNOWN',
      visitType: type,
      status: VisitStatus.active,
      startTime: startTime,
    );

    // Log visit start data
    DebugLogger.logStateChange('START_VISIT', {
      'visitId': visitId,
      'visitType': type.toString(),
      'startTime': startTime.toIso8601String(),
      'startOdometer': startOdometer,
      'startOdometerImage': startOdometerImage,
      'officerId': state.user?.id,
      'officerName': state.user?.name,
    });

    print('🔄 [AppStateNotifier] startVisit called with type: $type');
    print('   • visitId: $visitId');
    print('   • startTime: $startTime');
    if (startOdometer != null) {
      print('   • startOdometer: ${startOdometer.toStringAsFixed(2)} km');
    }

    // FEATURE FIX: Persist active visit ID and session to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('active_visit_id', visitId);

    // FEATURE FIX: Store startOdometer for mixed/private modes
    if (startOdometer != null) {
      await prefs.setDouble('start_odometer', startOdometer);
      print('✓ [AppStateNotifier] Start odometer persisted: ${startOdometer.toStringAsFixed(2)} km');
    }

    if (startOdometerImage != null) {
      await prefs.setString('start_odometer_image', startOdometerImage);
      print('✓ [AppStateNotifier] Start odometer image persisted: $startOdometerImage');
    }

    // FEATURE FIX: Also save to SessionStateManager for auto-resume
    final sessionManager = SharedPreferencesSessionManager();
    await sessionManager.saveActiveSession(visitId, type);

    print('✓ [AppStateNotifier] Active visit ID persisted: $visitId');
    print('✓ [AppStateNotifier] Session saved to SessionStateManager');

    state = state.copyWith(
      currentVisitType: type,
      visitStatus: VisitStatus.active,
      currentVisit: visit,
      activeVisitId: visitId,
      errorMessage: null,
    );

    print('✓ [AppStateNotifier] State updated:');
    print('   • currentVisitType: ${state.currentVisitType}');
    print('   • activeVisitId: ${state.activeVisitId}');
    print('   • visitStatus: ${state.visitStatus}');
  }

  /// FEATURE 5.5, 5.6, 5.8: Completes a Public Visit with Metadata.
  /// Returns the submissionId if successful, null otherwise.
  Future<String?> completePublicVisit({
    required double travelCost,
    required String receiptPath,
    LocationData? endLocation,
    double? totalGpsKm,
    List<PublicSegmentCost>? costEntries,
  }) async {
    final visit = state.currentVisit;
    if (visit == null) return null;

    state = state.copyWith(isProcessing: true, errorMessage: null);

    try {
      final result = await PrototypeBackendService.instance.submitVisit(
        visitId: visit.id,
        officerId: state.user?.id ?? 'UNKNOWN',
        travelCost: travelCost,
        gpsDistance: totalGpsKm ?? visit.totalGpsDistance ?? 0.0,
        receiptPath: receiptPath,
      );

      if (result.ok) {
        final finalizedVisit = visit.copyWith(
          endTime: result.serverTime,
          endLocation: endLocation,
          totalPublicTransportCost: travelCost,
          totalGpsDistance: totalGpsKm ?? visit.totalGpsDistance,
          reimbursementAmount: travelCost,
          status: VisitStatus.completed,
        );

        // Log visit completion data
        DebugLogger.logStateChange('COMPLETE_PUBLIC_VISIT', {
          'visitId': visit.id,
          'submissionId': result.submissionId,
          'travelCost': travelCost,
          'gpsDistance': totalGpsKm,
          'serverTime': result.serverTime.toIso8601String(),
          'officerId': state.user?.id,
          'receiptPath': receiptPath,
          'duration': finalizedVisit.endTime?.difference(finalizedVisit.startTime).inSeconds,
        });

        await LocalDatabaseService.saveVisit(finalizedVisit);

        // Cache bill before clearing active visit (router refresh reads cache on dashboard).
        await BISubmissionService.submitVisitToBI(
          visit: finalizedVisit,
          officerId: state.user?.id ?? 'UNKNOWN',
          deviceId: state.deviceId ?? 'unknown',
          receiptImagePath: receiptPath,
        );

        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('active_visit_id');

        ref.read(visitRouteTrackerProvider.notifier).clear();

        final updatedHistory = [...state.visitHistory, finalizedVisit];

        // Clear active visit after BI/bill cache so dashboard sees the new bill.
        state = state.copyWith(
          clearActiveVisitId: true,
          clearVisit: true,
          visitStatus: VisitStatus.completed,
          visitHistory: updatedHistory,
          isProcessing: false,
          errorMessage: null,
        );
        return result.submissionId; // Providing data for the Notification
      }
      return null;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString(), isProcessing: false);
      return null;
    }
  }

  void endVisit(LocationData? endLocation, {double? totalGpsKm}) {
    if (state.currentVisit != null) {
      final endTime = DateTime.now();
      final updatedVisit = state.currentVisit!.copyWith(
        endTime: endTime,
        endLocation: endLocation,
        status: VisitStatus.completed,
        totalGpsDistance: totalGpsKm ?? state.currentVisit!.totalGpsDistance,
      );

      final updatedHistory = [...state.visitHistory, updatedVisit];

      state = state.copyWith(
        clearVisit: true,
        visitStatus: VisitStatus.completed,
        visitHistory: updatedHistory,
        errorMessage: null,
      );
    }
  }

  /// Archives a fully finalized visit (after BI/bill cache) and clears the active session.
  ///
  /// Prefer this over [endVisit] for private/mixed flows so dashboard history includes
  /// segments, reimbursement, and visit type metadata.
  Future<void> archiveCompletedVisit(Visit finalizedVisit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('active_visit_id');
    await prefs.remove('start_odometer');
    await prefs.remove('start_odometer_image');

    ref.read(visitRouteTrackerProvider.notifier).clear();

    final updatedHistory = [...state.visitHistory, finalizedVisit];

    state = state.copyWith(
      clearActiveVisitId: true,
      clearVisit: true,
      visitStatus: VisitStatus.completed,
      visitHistory: updatedHistory,
      errorMessage: null,
    );
  }

  void updateCurrentVisit(Visit visit) {
    state = state.copyWith(
      currentVisit: visit,
      errorMessage: null,
    );
  }

  void switchMode(VisitType type) {
    state = state.copyWith(
      currentVisitType: type,
      errorMessage: null,
    );
  }

  void addException(ExceptionCase exception) {
    final updatedExceptions = [...state.exceptions, exception];
    state = state.copyWith(
      exceptions: updatedExceptions,
      errorMessage: null,
    );
  }

  void updateExceptionStatus(String exceptionId, ExceptionStatus newStatus) {
    final updatedExceptions = state.exceptions.map((e) {
      if (e.id == exceptionId) {
        return e.copyWith(status: newStatus);
      }
      return e;
    }).toList();

    state = state.copyWith(
      exceptions: updatedExceptions,
      errorMessage: null,
    );
  }

  void setError(String message) {
    state = state.copyWith(errorMessage: message);
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  /// FEATURE FIX: Restore punched-in state from SharedPreferences
  Future<void> restorePunchedInState() async {
    final prefs = await SharedPreferences.getInstance();
    final isPunchedIn = prefs.getBool('is_punched_in') ?? false;
    final timestampStr = prefs.getString('punch_in_timestamp');
    final punchInTime = timestampStr != null ? DateTime.tryParse(timestampStr) : null;

    if (isPunchedIn && punchInTime != null) {
      state = state.copyWith(
        isPunchedIn: true,
        punchInTimestamp: punchInTime,
      );
      print('✓ [AppStateNotifier] Restored punch-in state, time: $punchInTime');
    } else if (isPunchedIn && punchInTime == null) {
      // If punched in but timestamp is missing, clear the flag
      print('⚠️  [AppStateNotifier] Punch-in flag set but timestamp missing, clearing flag');
      await prefs.setBool('is_punched_in', false);
      state = state.copyWith(isPunchedIn: false, punchInTimestamp: null);
    }
  }

  /// FEATURE FIX: Restore visit type from session
  void restoreVisitType(VisitType visitType) {
    state = state.copyWith(currentVisitType: visitType);
  }

  /// FEATURE FIX: Restore session after auto-resume (synchronous)
  void restoreSession(String visitId, VisitType visitType) {
    print('🔄 [AppStateNotifier] Restoring session: visitId=$visitId, type=$visitType');

    state = state.copyWith(
      activeVisitId: visitId,
      currentVisitType: visitType,
      visitStatus: VisitStatus.active,
      appInitialized: true,
      currentVisit: Visit(
        id: visitId,
        officerId: state.user?.id ?? 'UNKNOWN',
        visitType: visitType,
        status: VisitStatus.active,
        startTime: DateTime.now(),
      ),
    );

    print('✓ [AppStateNotifier] Session restored: activeVisitId=$visitId, visitType=$visitType');
  }

  /// Get stored start odometer from SharedPreferences
  Future<double?> getStoredStartOdometer() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble('start_odometer');
  }

  /// Get stored start odometer image from SharedPreferences
  Future<String?> getStoredStartOdometerImage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('start_odometer_image');
  }

  /// Clear stored start odometer from SharedPreferences
  Future<void> clearStoredStartOdometer() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('start_odometer');
    await prefs.remove('start_odometer_image');
    print('✓ [AppStateNotifier] Start odometer data cleared from SharedPreferences');
  }

  /// FEATURE FIX: Update user info for restored session
  void updateUserForRestoredSession(User user) {
    state = state.copyWith(user: user);
    print('✓ [AppStateNotifier] User info updated for restored session');
  }
}
