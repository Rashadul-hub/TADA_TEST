import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../models/app_state.dart';
import '../models/location_data.dart';
import 'location/location_service.dart';
import '../utils/debug_logger.dart';

/// Single entry point for all future HTTP/API calls.
/// Replace method bodies with real `dio`/`http` clients; keep the same signatures.
class PrototypeBackendService {
  PrototypeBackendService._();
  static final PrototypeBackendService instance = PrototypeBackendService._();

  static const Duration _simulatedLatency = Duration(milliseconds: 200);

  /// Authoritative clock (prototype: device time). Later: parse `DateTime` from API.
  DateTime get serverTime => DateTime.now();

  Future<void> _latency() => Future.delayed(_simulatedLatency);

  /// Same chain distance the backend will compute from uploaded points (prototype uses local Haversine).
  double computeServerGeoDistanceKm(List<LocationData> points) {
    return LocationService.calculateTotalDistance(points);
  }

  /// Simulates POST /auth/login
  Future<LoginOutcome> login({
    required String officerId,
    required String password,
    required String deviceId,
  }) async {
    // Log request
    DebugLogger.logJsonRequest('POST /auth/login', {
      'officerId': officerId,
      'password': '***hidden***',
      'deviceId': deviceId,
    });

    await _latency();
    final id = officerId.trim();
    if (id.isEmpty || password.isEmpty) {
      final response = {
        'ok': false,
        'errorMessage': 'Officer ID and password are required.',
        'errorCode': 'VALIDATION_ERROR',
      };
      DebugLogger.logJsonResponse('POST /auth/login', response);
      return LoginOutcome.failure('Officer ID and password are required.');
    }
    if (password.length < 4) {
      final response = {
        'ok': false,
        'errorMessage': 'Invalid credentials.',
        'errorCode': 'AUTH_FAILED',
      };
      DebugLogger.logJsonResponse('POST /auth/login', response);
      return LoginOutcome.failure('Invalid credentials.');
    }
    final now = serverTime;
    final sessionToken = const Uuid().v4();
    final user = User(
      name: 'Officer ${id.toUpperCase()}',
      role: 'Field Officer',
      id: id,
      email: '$id@kfl.local',
      phone: null,
      branch: 'KFL Operations',
      createdAt: now,
    );

    // Log successful response
    final response = {
      'ok': true,
      'sessionToken': sessionToken,
      'user': {
        'id': user.id,
        'name': user.name,
        'role': user.role,
        'email': user.email,
        'phone': user.phone,
        'branch': user.branch,
        'createdAt': user.createdAt?.toIso8601String(),
      },
      'serverTime': now.toIso8601String(),
      'expiresAt': now.add(const Duration(hours: 8)).toIso8601String(),
      'deviceId': deviceId,
    };
    DebugLogger.logJsonResponse('POST /auth/login', response);

    return LoginOutcome.success(
      sessionToken: sessionToken,
      user: user,
      serverTime: now,
      expiresAt: now.add(const Duration(hours: 8)),
      deviceId: deviceId,
    );
  }

  /// Simulates POST /attendance/punch-in (server records time — not client clock).
  Future<PunchOutcome> recordPunchIn({
    required String officerId,
    required String deviceId,
    LocationData? location,
    String? photoPath,
  }) async {
    // Log request with enhanced fields for backend API design
    DebugLogger.logJsonRequest('POST /attendance/punch-in', {
      'officerId': officerId,
      'deviceId': deviceId,
      'location': location?.toMap(),
      'photoPath': photoPath,
      // Enhanced fields for backend
      'appVersion': '1.0.0',
      'platform': 'android', // or 'ios'
      'networkType': 'wifi', // or 'mobile', 'none'
    });

    await _latency();
    final ts = serverTime;
    final recordId = 'ATT-PI-${ts.millisecondsSinceEpoch}';

    // Log response with complete fields for database storage
    final response = {
      'recordId': recordId,
      'serverTimestamp': ts.toIso8601String(),
      'punchInTime': ts.toIso8601String(), // Actual punch-in time (same as serverTimestamp)
      'deviceId': deviceId,
      'officerId': officerId,
      'location': location?.toMap(), // Echo back location data
      'photoPath': photoPath, // Echo back photo path
      'status': 'success',
      'message': 'Punch-in recorded successfully',
    };
    DebugLogger.logJsonResponse('POST /attendance/punch-in', response);

    return PunchOutcome(
      recordId: recordId,
      serverTimestamp: ts,
      deviceId: deviceId,
      officerId: officerId,
    );
  }

  /// Simulates POST /attendance/punch-out
  Future<PunchOutcome> recordPunchOut({
    required String officerId,
    required String deviceId,
    LocationData? location,
    String? photoPath,
    String? punchInRecordId,
  }) async {
    // Calculate work duration if punchInRecordId is provided
    Duration? workDuration;
    if (punchInRecordId != null) {
      // Extract timestamp from punchInRecordId (format: ATT-PI-{milliseconds})
      final parts = punchInRecordId.split('-');
      if (parts.length == 3) {
        final punchInMillis = int.tryParse(parts[2]);
        if (punchInMillis != null) {
          final punchInTime = DateTime.fromMillisecondsSinceEpoch(punchInMillis);
          workDuration = serverTime.difference(punchInTime);
        }
      }
    }

    // Log request with enhanced fields for backend API design
    DebugLogger.logJsonRequest('POST /attendance/punch-out', {
      'officerId': officerId,
      'deviceId': deviceId,
      'location': location?.toMap(),
      'photoPath': photoPath,
      // Enhanced fields for backend
      'punchInRecordId': punchInRecordId,
      'totalWorkDuration': workDuration?.inSeconds,
      'appVersion': '1.0.0',
      'platform': 'android', // or 'ios'
    });

    await _latency();
    final ts = serverTime;
    final recordId = 'ATT-PO-${ts.millisecondsSinceEpoch}';

    // Extract punchInTime from punchInRecordId
    DateTime? punchInTime;
    if (punchInRecordId != null) {
      final parts = punchInRecordId.split('-');
      if (parts.length == 3) {
        final punchInMillis = int.tryParse(parts[2]);
        if (punchInMillis != null) {
          punchInTime = DateTime.fromMillisecondsSinceEpoch(punchInMillis);
        }
      }
    }

    // Log response with complete fields for database storage
    final response = {
      'recordId': recordId,
      'serverTimestamp': ts.toIso8601String(),
      'punchOutTime': ts.toIso8601String(), // Actual punch-out time (same as serverTimestamp)
      'punchInTime': punchInTime?.toIso8601String(), // Original punch-in time
      'deviceId': deviceId,
      'officerId': officerId,
      'location': location?.toMap(), // Echo back location data
      'photoPath': photoPath, // Echo back photo path
      'status': 'success',
      'message': 'Punch-out recorded successfully',
      // Enhanced response fields for backend API design
      'punchInRecordId': punchInRecordId,
      'workDuration': workDuration?.inSeconds,
      'workDurationFormatted': workDuration != null 
          ? '${workDuration.inHours}h ${workDuration.inMinutes.remainder(60)}m'
          : null,
      'violations': [], // Policy violations (e.g., early punch-out, missing breaks)
      'nextAction': 'none', // Suggested next action (e.g., 'submit_timesheet', 'none')
    };
    DebugLogger.logJsonResponse('POST /attendance/punch-out', response);

    return PunchOutcome(
      recordId: recordId,
      serverTimestamp: ts,
      deviceId: deviceId,
      officerId: officerId,
      punchInRecordId: punchInRecordId,
      workDuration: workDuration,
    );
  }

  /// Simulates POST /visits/submit
  Future<SubmitVisitOutcome> submitVisit({
    required String visitId,
    required String officerId,
    required double travelCost,
    required double gpsDistance,
    String? receiptPath,
  }) async {
    // Log request
    DebugLogger.logJsonRequest('POST /visits/submit', {
      'visitId': visitId,
      'officerId': officerId,
      'travelCost': travelCost,
      'gpsDistance': gpsDistance,
      'receiptPath': receiptPath,
    });

    await _latency();
    final submissionId = 'SUB-${const Uuid().v4().substring(0, 8).toUpperCase()}';
    final ts = serverTime;

    // Log response
    final response = {
      'ok': true,
      'submissionId': submissionId,
      'serverTime': ts.toIso8601String(),
      'status': 'submitted',
      'reimbursementAmount': travelCost,
      'message': 'Visit submitted successfully',
    };
    DebugLogger.logJsonResponse('POST /visits/submit', response);

    return SubmitVisitOutcome(
      ok: true,
      serverTime: ts,
      submissionId: submissionId,
    );
  }

  /// Simulates POST /visits/{id}/verify-geo
  Future<GeoVerifyOutcome> verifyVisitGeoTrail(List<LocationData> points) async {
    // Log request
    DebugLogger.logJsonRequest('POST /visits/verify-geo', {
      'pointCount': points.length,
      'firstPoint': points.isNotEmpty ? points.first.toMap() : null,
      'lastPoint': points.isNotEmpty ? points.last.toMap() : null,
    });

    await _latency();
    final km = computeServerGeoDistanceKm(points);
    final ts = serverTime;

    // Log response
    final response = {
      'acceptedDistanceKm': km,
      'pointCount': points.length,
      'verifiedAt': ts.toIso8601String(),
      'status': 'verified',
      'anomalies': [],
    };
    DebugLogger.logJsonResponse('POST /visits/verify-geo', response);

    return GeoVerifyOutcome(
      acceptedDistanceKm: km,
      pointCount: points.length,
      verifiedAt: ts,
    );
  }
}

class SubmitVisitOutcome {
  final bool ok;
  final String? errorMessage;
  final DateTime serverTime;
  final String? submissionId;

  SubmitVisitOutcome({
    required this.ok,
    this.errorMessage,
    required this.serverTime,
    this.submissionId,
  });
}

class LoginOutcome {
  final bool ok;
  final String? errorMessage;
  final String? sessionToken;
  final User? user;
  final DateTime? serverTime;
  final DateTime? expiresAt;
  final String? deviceId;

  LoginOutcome._({
    required this.ok,
    this.errorMessage,
    this.sessionToken,
    this.user,
    this.serverTime,
    this.expiresAt,
    this.deviceId,
  });

  factory LoginOutcome.success({
    required String sessionToken,
    required User user,
    required DateTime serverTime,
    required DateTime expiresAt,
    required String deviceId,
  }) {
    return LoginOutcome._(
      ok: true,
      sessionToken: sessionToken,
      user: user,
      serverTime: serverTime,
      expiresAt: expiresAt,
      deviceId: deviceId,
    );
  }

  factory LoginOutcome.failure(String message) {
    return LoginOutcome._(ok: false, errorMessage: message);
  }
}

class PunchOutcome {
  final String recordId;
  final DateTime serverTimestamp;
  final String deviceId;
  final String officerId;
  final String? punchInRecordId;
  final Duration? workDuration;

  PunchOutcome({
    required this.recordId,
    required this.serverTimestamp,
    required this.deviceId,
    required this.officerId,
    this.punchInRecordId,
    this.workDuration,
  });
}

class GeoVerifyOutcome {
  final double acceptedDistanceKm;
  final int pointCount;
  final DateTime verifiedAt;

  GeoVerifyOutcome({
    required this.acceptedDistanceKm,
    required this.pointCount,
    required this.verifiedAt,
  });
}
