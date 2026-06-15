import 'package:tada_tracking_system/models/visit.dart';
import 'package:tada_tracking_system/models/attendance.dart';
import 'package:tada_tracking_system/models/exception_case.dart';

enum VisitType { public, private, mixed }

class User {
  final String name;
  final String role;
  final String id;
  final String? email;
  final String? phone;
  final String? branch;
  final DateTime? createdAt;

  User({
    required this.name,
    required this.role,
    required this.id,
    this.email,
    this.phone,
    this.branch,
    this.createdAt,
  });

  User copyWith({
    String? name,
    String? role,
    String? id,
    String? email,
    String? phone,
    String? branch,
    DateTime? createdAt,
  }) {
    return User(
      name: name ?? this.name,
      role: role ?? this.role,
      id: id ?? this.id,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      branch: branch ?? this.branch,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class AppStateModel {
  final bool isLoggedIn;
  final bool isPunchedIn;
  final bool appInitialized;
  final bool isProcessing;
  final String? deviceId;
  final String? activeVisitId;
  final VisitType? currentVisitType;
  final VisitStatus visitStatus;
  final User? user;
  final DateTime? loginTimestamp;
  final DateTime? punchInTimestamp;
  final DateTime? punchOutTimestamp;
  final Attendance? currentAttendance;
  final Visit? currentVisit;
  final List<Visit> visitHistory;
  final List<Attendance> attendanceHistory;
  final List<ExceptionCase> exceptions;
  final String? sessionId;
  final String? errorMessage;

  AppStateModel({
    this.isLoggedIn = false,
    this.isPunchedIn = false,
    this.appInitialized = false,
    this.isProcessing = false,
    this.deviceId,
    this.activeVisitId,
    this.currentVisitType,
    this.visitStatus = VisitStatus.completed,
    this.user,
    this.loginTimestamp,
    this.punchInTimestamp,
    this.punchOutTimestamp,
    this.currentAttendance,
    this.currentVisit,
    this.visitHistory = const [],
    this.attendanceHistory = const [],
    this.exceptions = const [],
    this.sessionId,
    this.errorMessage,
  });

  AppStateModel copyWith({
    bool? isLoggedIn,
    bool? isPunchedIn,
    bool? appInitialized,
    bool? isProcessing,
    String? deviceId,
    String? activeVisitId,
    VisitType? currentVisitType,
    VisitStatus? visitStatus,
    User? user,
    bool clearUser = false,
    bool clearVisit = false, // Sentinel for explicit nulling
    bool clearActiveVisitId = false,
    DateTime? loginTimestamp,
    DateTime? punchInTimestamp,
    DateTime? punchOutTimestamp,
    Attendance? currentAttendance,
    Visit? currentVisit,
    List<Visit>? visitHistory,
    List<Attendance>? attendanceHistory,
    List<ExceptionCase>? exceptions,
    String? sessionId,
    String? errorMessage,
  }) {
    return AppStateModel(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      isPunchedIn: isPunchedIn ?? this.isPunchedIn,
      appInitialized: appInitialized ?? this.appInitialized,
      isProcessing: isProcessing ?? this.isProcessing,
      deviceId: deviceId ?? this.deviceId,
      // Logic: If clearVisit is true, set to null. Otherwise, use passed value or current value.
      activeVisitId: clearVisit || clearActiveVisitId
          ? null
          : (activeVisitId ?? this.activeVisitId),
      currentVisitType: clearVisit ? null : (currentVisitType ?? this.currentVisitType),
      visitStatus: visitStatus ?? this.visitStatus,
      user: clearUser ? null : (user ?? this.user),
      loginTimestamp: loginTimestamp ?? this.loginTimestamp,
      punchInTimestamp: punchInTimestamp ?? this.punchInTimestamp,
      punchOutTimestamp: punchOutTimestamp ?? this.punchOutTimestamp,
      currentAttendance: currentAttendance ?? this.currentAttendance,
      currentVisit: clearVisit ? null : (currentVisit ?? this.currentVisit),
      visitHistory: visitHistory ?? this.visitHistory,
      attendanceHistory: attendanceHistory ?? this.attendanceHistory,
      exceptions: exceptions ?? this.exceptions,
      sessionId: sessionId ?? this.sessionId,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
