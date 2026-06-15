import 'package:uuid/uuid.dart';
import '../../models/app_state.dart';
import '../../models/location_data.dart';
import '../location/location_service.dart';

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
    print('\n\n');
    print('═══════════════════════════════════════════════════════════════');
    print('📤 LOGIN REQUEST - PROTOTYPE BACKEND SERVICE');
    print('═══════════════════════════════════════════════════════════════');
    print('🔐 Officer ID: $officerId');
    print('🔐 Device ID: $deviceId');
    print('🕐 Request Time: ${DateTime.now().toIso8601String()}');
    print('═══════════════════════════════════════════════════════════════');
    
    await _latency();
    
    final id = officerId.trim();
    if (id.isEmpty || password.isEmpty) {
      print('❌ LOGIN FAILED: Officer ID and password are required');
      print('═══════════════════════════════════════════════════════════════');
      return LoginOutcome.failure('Officer ID and password are required.');
    }
    if (password.length < 4) {
      print('❌ LOGIN FAILED: Invalid credentials');
      print('═══════════════════════════════════════════════════════════════');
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
    
    print('✅ LOGIN SUCCESSFUL');
    print('═══════════════════════════════════════════════════════════════');
    print('📋 LOGIN RESPONSE DATA:');
    print('  🔑 Session Token: $sessionToken');
    print('  👤 User Name: ${user.name}');
    print('  👔 User Role: ${user.role}');
    print('  🆔 User ID: ${user.id}');
    print('  📧 User Email: ${user.email}');
    print('  🏢 User Branch: ${user.branch}');
    print('  🕐 Server Time: ${now.toIso8601String()}');
    print('  ⏰ Expires At: ${now.add(const Duration(hours: 8)).toIso8601String()}');
    print('  📱 Device ID: $deviceId');
    print('═══════════════════════════════════════════════════════════════\n\n');
    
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
    await _latency();
    
    print('═══════════════════════════════════════════════════════════════');
    print('📤 PUNCH IN REQUEST');
    print('═══════════════════════════════════════════════════════════════');
    print('👤 Officer ID: $officerId');
    print('📱 Device ID: $deviceId');
    if (location != null) {
      print('📍 Location: Lat=${location.latitude.toStringAsFixed(6)}, Lon=${location.longitude.toStringAsFixed(6)}');
      print('📍 Accuracy: ${location.accuracy.toStringAsFixed(1)}m');
    }
    if (photoPath != null) {
      print('📷 Photo Path: $photoPath');
    }
    print('🕐 Request Time: ${DateTime.now().toIso8601String()}');
    print('═══════════════════════════════════════════════════════════════');
    
    final ts = serverTime;
    final recordId = 'ATT-PI-${ts.millisecondsSinceEpoch}';
    
    print('✅ PUNCH IN SUCCESSFUL');
    print('═══════════════════════════════════════════════════════════════');
    print('📋 RESPONSE DATA:');
    print('  Record ID: $recordId');
    print('  Server Timestamp: ${ts.toIso8601String()}');
    print('  Device ID: $deviceId');
    print('  Officer ID: $officerId');
    print('═══════════════════════════════════════════════════════════════');
    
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
  }) async {
    await _latency();
    
    print('═══════════════════════════════════════════════════════════════');
    print('📤 PUNCH OUT REQUEST');
    print('═══════════════════════════════════════════════════════════════');
    print('👤 Officer ID: $officerId');
    print('📱 Device ID: $deviceId');
    if (location != null) {
      print('📍 Location: Lat=${location.latitude.toStringAsFixed(6)}, Lon=${location.longitude.toStringAsFixed(6)}');
      print('📍 Accuracy: ${location.accuracy.toStringAsFixed(1)}m');
    }
    if (photoPath != null) {
      print('📷 Photo Path: $photoPath');
    }
    print('🕐 Request Time: ${DateTime.now().toIso8601String()}');
    print('═══════════════════════════════════════════════════════════════');
    
    final ts = serverTime;
    final recordId = 'ATT-PO-${ts.millisecondsSinceEpoch}';
    
    print('✅ PUNCH OUT SUCCESSFUL');
    print('═══════════════════════════════════════════════════════════════');
    print('📋 RESPONSE DATA:');
    print('  Record ID: $recordId');
    print('  Server Timestamp: ${ts.toIso8601String()}');
    print('  Device ID: $deviceId');
    print('  Officer ID: $officerId');
    print('═══════════════════════════════════════════════════════════════');
    
    return PunchOutcome(
      recordId: recordId,
      serverTimestamp: ts,
      deviceId: deviceId,
      officerId: officerId,
    );
  }

  /// Simulates POST /visits/{id}/verify-geo — returns distance the server “accepted”.
  Future<GeoVerifyOutcome> verifyVisitGeoTrail(List<LocationData> points) async {
    await _latency();
    
    print('═══════════════════════════════════════════════════════════════');
    print('📤 GPS VERIFICATION REQUEST');
    print('═══════════════════════════════════════════════════════════════');
    print('📊 Total Points: ${points.length}');
    if (points.isNotEmpty) {
      print('📍 First Point: Lat=${points.first.latitude.toStringAsFixed(6)}, Lon=${points.first.longitude.toStringAsFixed(6)}');
      print('📍 Last Point: Lat=${points.last.latitude.toStringAsFixed(6)}, Lon=${points.last.longitude.toStringAsFixed(6)}');
    }
    print('🕐 Request Time: ${DateTime.now().toIso8601String()}');
    print('═══════════════════════════════════════════════════════════════');
    
    final km = computeServerGeoDistanceKm(points);
    final ts = serverTime;
    
    print('✅ GPS VERIFICATION SUCCESSFUL');
    print('═══════════════════════════════════════════════════════════════');
    print('📋 RESPONSE DATA:');
    print('  Accepted Distance: ${km.toStringAsFixed(2)} km');
    print('  Points Verified: ${points.length}');
    print('  Verified At: ${ts.toIso8601String()}');
    print('  Anomalies Detected: 0');
    print('═══════════════════════════════════════════════════════════════');
    
    return GeoVerifyOutcome(
      acceptedDistanceKm: km,
      pointCount: points.length,
      verifiedAt: ts,
    );
  }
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

  PunchOutcome({
    required this.recordId,
    required this.serverTimestamp,
    required this.deviceId,
    required this.officerId,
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
