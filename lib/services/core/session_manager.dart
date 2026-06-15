import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'dart:async';

class SessionToken {
  final String token;
  final String userId;
  final String officerName;
  final String branch;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final String deviceId;

  SessionToken({
    required this.token,
    required this.userId,
    required this.officerName,
    required this.branch,
    required this.issuedAt,
    required this.expiresAt,
    required this.deviceId,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isValid => !isExpired;

  Map<String, dynamic> toMap() => {
    'token': token,
    'userId': userId,
    'officerName': officerName,
    'branch': branch,
    'issuedAt': issuedAt.toIso8601String(),
    'expiresAt': expiresAt.toIso8601String(),
    'deviceId': deviceId,
  };

  factory SessionToken.fromMap(Map<String, dynamic> map) => SessionToken(
    token: map['token'] as String,
    userId: map['userId'] as String,
    officerName: map['officerName'] as String,
    branch: map['branch'] as String,
    issuedAt: DateTime.parse(map['issuedAt'] as String),
    expiresAt: DateTime.parse(map['expiresAt'] as String),
    deviceId: map['deviceId'] as String,
  );
}

class SessionManager {
  static const String _sessionBoxName = 'session';
  static const String _sessionKey = 'current_session';
  static const Duration _sessionDuration = Duration(hours: 24);
  static const Duration _refreshThreshold = Duration(hours: 1);

  static final SessionManager _instance = SessionManager._internal();
  late Box<Map> _sessionBox;
  Timer? _refreshTimer;
  SessionToken? _currentSession;

  factory SessionManager() {
    return _instance;
  }

  SessionManager._internal();

  /// Initialize session manager
  Future<void> initialize() async {
    try {
      if (!Hive.isBoxOpen(_sessionBoxName)) {
        _sessionBox = await Hive.openBox<Map>(_sessionBoxName);
      } else {
        _sessionBox = Hive.box<Map>(_sessionBoxName);
      }

      // Load existing session
      await _loadSession();

      // Start refresh timer if session exists
      if (_currentSession != null && _currentSession!.isValid) {
        _startRefreshTimer();
      }

      print('SessionManager initialized');
    } catch (e) {
      print('Error initializing SessionManager: $e');
    }
  }

  /// Login with officer ID and password
  Future<bool> login(String officerId, String password) async {
    try {
      // Mock authentication - in production, call backend API
      if (officerId.isEmpty || password.isEmpty) {
        return false;
      }

      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 500));

      // Create session token
      final token = const Uuid().v4();
      final now = DateTime.now();
      final expiresAt = now.add(_sessionDuration);

      _currentSession = SessionToken(
        token: token,
        userId: officerId,
        officerName: 'Officer ${officerId.toUpperCase()}',
        branch: 'Branch A',
        issuedAt: now,
        expiresAt: expiresAt,
        deviceId: _getDeviceId(),
      );

      // Save to local storage
      await _saveSession(_currentSession!);

      // Start refresh timer
      _startRefreshTimer();

      print('Login successful for officer: $officerId');
      return true;
    } catch (e) {
      print('Error during login: $e');
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    try {
      _stopRefreshTimer();
      _currentSession = null;
      await _sessionBox.delete(_sessionKey);
      print('Logout successful');
    } catch (e) {
      print('Error during logout: $e');
    }
  }

  /// Check if session is valid
  Future<bool> isSessionValid() async {
    try {
      if (_currentSession == null) {
        await _loadSession();
      }

      if (_currentSession == null) {
        return false;
      }

      if (_currentSession!.isExpired) {
        await logout();
        return false;
      }

      return true;
    } catch (e) {
      print('Error checking session validity: $e');
      return false;
    }
  }

  /// Get current session token
  Future<SessionToken?> getSessionToken() async {
    try {
      if (_currentSession == null) {
        await _loadSession();
      }

      if (_currentSession != null && _currentSession!.isExpired) {
        await logout();
        return null;
      }

      return _currentSession;
    } catch (e) {
      print('Error getting session token: $e');
      return null;
    }
  }

  /// Refresh token
  Future<bool> refreshToken() async {
    try {
      if (_currentSession == null) {
        return false;
      }

      // Mock token refresh - in production, call backend API
      await Future.delayed(const Duration(milliseconds: 300));

      final now = DateTime.now();
      _currentSession = SessionToken(
        token: const Uuid().v4(),
        userId: _currentSession!.userId,
        officerName: _currentSession!.officerName,
        branch: _currentSession!.branch,
        issuedAt: now,
        expiresAt: now.add(_sessionDuration),
        deviceId: _currentSession!.deviceId,
      );

      await _saveSession(_currentSession!);
      print('Token refreshed successfully');
      return true;
    } catch (e) {
      print('Error refreshing token: $e');
      return false;
    }
  }

  /// Force logout (called by admin)
  Future<void> forceLogout() async {
    try {
      _stopRefreshTimer();
      _currentSession = null;
      await _sessionBox.clear();
      print('Force logout executed');
    } catch (e) {
      print('Error during force logout: $e');
    }
  }

  /// Get current user ID
  Future<String?> getCurrentUserId() async {
    final session = await getSessionToken();
    return session?.userId;
  }

  /// Get current officer name
  Future<String?> getCurrentOfficerName() async {
    final session = await getSessionToken();
    return session?.officerName;
  }

  /// Private methods

  Future<void> _loadSession() async {
    try {
      final sessionData = _sessionBox.get(_sessionKey);
      if (sessionData != null) {
        _currentSession = SessionToken.fromMap(
          Map<String, dynamic>.from(sessionData),
        );
      }
    } catch (e) {
      print('Error loading session: $e');
    }
  }

  Future<void> _saveSession(SessionToken session) async {
    try {
      await _sessionBox.put(_sessionKey, session.toMap());
    } catch (e) {
      print('Error saving session: $e');
    }
  }

  void _startRefreshTimer() {
    _stopRefreshTimer();

    // Refresh token 1 hour before expiration
    final timeUntilExpiry = _currentSession!.expiresAt.difference(DateTime.now());
    final timeUntilRefresh = timeUntilExpiry - _refreshThreshold;

    if (timeUntilRefresh.isNegative) {
      // Token expires soon, refresh immediately
      refreshToken();
      return;
    }

    _refreshTimer = Timer(timeUntilRefresh, () {
      refreshToken();
      _startRefreshTimer(); // Restart timer for next refresh
    });

    print('Refresh timer started for ${timeUntilRefresh.inMinutes} minutes');
  }

  void _stopRefreshTimer() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  String _getDeviceId() {
    // In production, use device_info_plus to get actual device ID
    return 'DEVICE_${DateTime.now().millisecondsSinceEpoch}';
  }

  /// Dispose resources
  void dispose() {
    _stopRefreshTimer();
  }
}
