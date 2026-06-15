import 'location_data.dart';

class Attendance {
  final String id;
  final String officerId;
  final DateTime punchInTime;
  final DateTime? punchOutTime;
  final LocationData? punchInLocation;
  final LocationData? punchOutLocation;
  final String? punchInPhotoPath;
  final String? punchOutPhotoPath;
  final DateTime date;
  final String status; // present, absent, late, etc.
  final String? notes;

  Attendance({
    required this.id,
    required this.officerId,
    required this.punchInTime,
    this.punchOutTime,
    this.punchInLocation,
    this.punchOutLocation,
    this.punchInPhotoPath,
    this.punchOutPhotoPath,
    required this.date,
    required this.status,
    this.notes,
  });

  Attendance copyWith({
    String? id,
    String? officerId,
    DateTime? punchInTime,
    DateTime? punchOutTime,
    LocationData? punchInLocation,
    LocationData? punchOutLocation,
    String? punchInPhotoPath,
    String? punchOutPhotoPath,
    DateTime? date,
    String? status,
    String? notes,
  }) {
    return Attendance(
      id: id ?? this.id,
      officerId: officerId ?? this.officerId,
      punchInTime: punchInTime ?? this.punchInTime,
      punchOutTime: punchOutTime ?? this.punchOutTime,
      punchInLocation: punchInLocation ?? this.punchInLocation,
      punchOutLocation: punchOutLocation ?? this.punchOutLocation,
      punchInPhotoPath: punchInPhotoPath ?? this.punchInPhotoPath,
      punchOutPhotoPath: punchOutPhotoPath ?? this.punchOutPhotoPath,
      date: date ?? this.date,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }

  Duration get workDuration {
    if (punchOutTime == null) return Duration.zero;
    return punchOutTime!.difference(punchInTime);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'officerId': officerId,
      'punchInTime': punchInTime.toIso8601String(),
      'punchOutTime': punchOutTime?.toIso8601String(),
      'date': date.toIso8601String(),
      'status': status,
      'notes': notes,
    };
  }
}
