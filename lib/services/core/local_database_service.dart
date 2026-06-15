import 'package:hive_flutter/hive_flutter.dart';
import 'package:tada_tracking_system/services/backend/bi_submission_service.dart';
import '../../models/attendance.dart';
import '../../models/location_data.dart';
import '../../models/visit.dart';
import '../visits/exception_service.dart';

class LocalDatabaseService {
  static const String visitsBoxName = 'visits';
  static const String attendanceBoxName = 'attendance';
  static const String locationsBoxName = 'locations';
  static const String settingsBoxName = 'settings';
  static const String submissionsBoxName = 'submissions';
  static const String destinationVerificationsBoxName = 'destination_verifications';

  /// Initialize local database
  static Future<void> initializeDatabase() async {
    try {
      await Hive.initFlutter();

      // Open boxes
      await Hive.openBox<Map>(visitsBoxName);
      await Hive.openBox<Map>(attendanceBoxName);
      await Hive.openBox<Map>(locationsBoxName);
      await Hive.openBox<String>(settingsBoxName);
      await Hive.openBox<Map>(submissionsBoxName);
      await Hive.openBox<Map>(destinationVerificationsBoxName);

      // Initialize exception storage
      await ExceptionService.initializeExceptions();

      print('Local database initialized');
    } catch (e) {
      print('Error initializing database: $e');
    }
  }

  /// Method to clear the location trail for a fresh session
  static Future<void> clearVisitTrail() async {
    try {
      final box = Hive.box<Map>(locationsBoxName);
      await box.clear();
      print('Visit trail cleared from disk');
    } catch (e) {
      print('Error clearing visit trail: $e');
    }
  }

  /// Save location data
  static Future<void> saveLocation(LocationData location) async {
    try {
      final box = Hive.box<Map>(locationsBoxName);
      final locationMap = location.toMap();
      await box.add(locationMap);
    } catch (e) {
      print('Error saving location: $e');
    }
  }

  /// Save batch of location data for efficient bulk writes
  static Future<void> saveLocationBatch(List<LocationData> locations) async {
    try {
      final box = Hive.box<Map>(locationsBoxName);
      final locationMaps = locations.map((loc) => loc.toMap()).toList();
      await box.addAll(locationMaps);
      print('💾 [LocalDatabaseService] Batch write: ${locations.length} points saved to database');
    } catch (e) {
      print('❌ [LocalDatabaseService] Error saving location batch: $e');
    }
  }

  /// Get all locations
  static Future<List<LocationData>> getAllLocations() async {
    try {
      final box = Hive.box<Map>(locationsBoxName);
      final locations = <LocationData>[];
      for (final locationMap in box.values) {
        try {
          locations.add(LocationData.fromMap(locationMap.cast<String, dynamic>()));
        } catch (e) {
          print('Error parsing location: $e');
        }
      }
      return locations;
    } catch (e) {
      print('Error retrieving locations: $e');
      return [];
    }
  }

  /// Get database statistics for the dashboard
  static Future<Map<String, int>> getDatabaseStats() async{
    try{
      return {
        'visits': Hive.box<Map>(visitsBoxName).length,
        'attendance': Hive.box<Map>(attendanceBoxName).length,
        'locations': Hive.box<Map>(locationsBoxName).length,
        'submissions': Hive.box<Map>(submissionsBoxName).length,
      };
    }catch (e){
      print('Error getting database stats: $e');
      return {};
    }
  }

  /// Save a finalized submission record
  static Future<void> saveSubmission(BISubmissionRecord submission)async{
    try{
      final box = Hive.box<Map>(submissionsBoxName);
      await box.put(submission.id, submission.toMap());
      print('Submission saved: ${submission.id}');
    }catch (e){
      print('Error saving submission: $e');
    }
  }

  /// Update an existing visit record (persists full visit payload including segments).
  static Future<void> updateVisit(Visit visit) async {
    await saveVisit(visit);
  }

  ///  Retrieve submission history filtered by Officer ID
  static Future<List<Map>> getSubmissionsByOfficer(String officerId) async {
    try {
      final box = Hive.box<Map>(submissionsBoxName);
      return box.values
          .where((sub) => sub['officerId'] == officerId)
          .toList()
          .cast<Map>();
    } catch (e) {
      print('Error retrieving submissions: $e');
      return [];
    }
  }


  /// Retrieve a single submission by ID
  static Future<Map?> getSubmission(String submissionId) async {
    try {
      final box = Hive.box<Map>(submissionsBoxName);
      return box.get(submissionId);
    } catch (e) {
      print('Error retrieving submission: $e');
      return null;
    }
  }

  /// Save visit to local database
  static Future<void> saveVisit(Visit visit) async {
    try {
      final box = Hive.box<Map>(visitsBoxName);
      final visitMap = {
        'id': visit.id,
        'officerId': visit.officerId,
        'visitType': visit.visitType.toString(),
        'status': visit.status.toString(),
        'startTime': visit.startTime.toIso8601String(),
        'endTime': visit.endTime?.toIso8601String(),
        'totalGpsDistance': visit.totalGpsDistance,
        'totalOdometerDistance': visit.totalOdometerDistance,
        'totalPublicTransportCost': visit.totalPublicTransportCost,
        'variancePercentage': visit.variancePercentage,
        'isVarianceAcceptable': visit.isVarianceAcceptable,
        'reimbursementAmount': visit.reimbursementAmount,
        'exceptionReason': visit.exceptionReason,
        'notes': visit.notes,
        'segments': visit.segments.map((segment) => segment.toJson()).toList(),
      };
      await box.put(visit.id, visitMap);
    } catch (e) {
      print('Error saving visit: $e');
    }
  }

  /// Get visit by ID
  static Future<Map?> getVisit(String visitId) async {
    try {
      final box = Hive.box<Map>(visitsBoxName);
      return box.get(visitId);
    } catch (e) {
      print('Error retrieving visit: $e');
      return null;
    }
  }

  /// Get all visits
  static Future<List<Map>> getAllVisits() async {
    try {
      final box = Hive.box<Map>(visitsBoxName);
      return box.values.toList().cast<Map>();
    } catch (e) {
      print('Error retrieving visits: $e');
      return [];
    }
  }

  /// Save attendance to local database
  static Future<void> saveAttendance(Attendance attendance) async {
    try {
      final box = Hive.box<Map>(attendanceBoxName);
      final attendanceMap = {
        'id': attendance.id,
        'officerId': attendance.officerId,
        'date': attendance.date.toIso8601String(),
        'punchInTime': attendance.punchInTime.toIso8601String(),
        'punchOutTime': attendance.punchOutTime?.toIso8601String(),
        'status': attendance.status,
      };
      await box.put(attendance.id, attendanceMap);
    } catch (e) {
      print('Error saving attendance: $e');
    }
  }

  /// Get all attendance records
  static Future<List<Map>> getAllAttendance() async {
    try {
      final box = Hive.box<Map>(attendanceBoxName);
      return box.values.toList().cast<Map>();
    } catch (e) {
      print('Error retrieving attendance: $e');
      return [];
    }
  }

  /// Clear all data
  static Future<void> clearAllData() async {
    try {
      await Hive.box<Map>(visitsBoxName).clear();
      await Hive.box<Map>(attendanceBoxName).clear();
      await Hive.box<Map>(locationsBoxName).clear();
      print('All local data cleared');
    } catch (e) {
      print('Error clearing data: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // DESTINATION VERIFICATION METHODS
  // ═══════════════════════════════════════════════════════════════════════════

  /// Save destination verification record
  static Future<void> saveDestinationVerification(
    Map<String, dynamic> verification,
  ) async {
    try {
      final box = Hive.box<Map>(destinationVerificationsBoxName);
      final publicSegmentId = verification['publicSegmentId'] as String;
      await box.put(publicSegmentId, verification);
      print('✓ [LocalDatabaseService] Destination verification saved: $publicSegmentId');
    } catch (e) {
      print('❌ [LocalDatabaseService] Error saving destination verification: $e');
      rethrow;
    }
  }

  /// Get destination verification by public segment ID
  static Future<Map<String, dynamic>?> getDestinationVerification(
    String publicSegmentId,
  ) async {
    try {
      final box = Hive.box<Map>(destinationVerificationsBoxName);
      final data = box.get(publicSegmentId);
      if (data != null) {
        return Map<String, dynamic>.from(data);
      }
      return null;
    } catch (e) {
      print('❌ [LocalDatabaseService] Error retrieving destination verification: $e');
      return null;
    }
  }

  /// Get all destination verifications for a visit
  static Future<List<Map<String, dynamic>>> getVerificationsByVisit(
    String visitId,
  ) async {
    try {
      final box = Hive.box<Map>(destinationVerificationsBoxName);
      final verifications = <Map<String, dynamic>>[];
      
      for (final verification in box.values) {
        if (verification['visitId'] == visitId) {
          verifications.add(Map<String, dynamic>.from(verification));
        }
      }
      
      print('✓ [LocalDatabaseService] Found ${verifications.length} verifications for visit: $visitId');
      return verifications;
    } catch (e) {
      print('❌ [LocalDatabaseService] Error retrieving verifications by visit: $e');
      return [];
    }
  }

  /// Update destination verification when destination is reached
  static Future<void> updateVerificationReached(
    String publicSegmentId,
    DateTime timestamp,
    double actualDistance,
  ) async {
    try {
      final box = Hive.box<Map>(destinationVerificationsBoxName);
      final verification = box.get(publicSegmentId);
      
      if (verification != null) {
        final updated = Map<String, dynamic>.from(verification);
        updated['isReached'] = true;
        updated['verificationTimestamp'] = timestamp.toIso8601String();
        updated['actualDistance'] = actualDistance;
        
        await box.put(publicSegmentId, updated);
        print('✓ [LocalDatabaseService] Verification updated to REACHED: $publicSegmentId');
      } else {
        print('⚠️  [LocalDatabaseService] Verification not found for update: $publicSegmentId');
      }
    } catch (e) {
      print('❌ [LocalDatabaseService] Error updating verification: $e');
      rethrow;
    }
  }

  /// Clear all destination verifications (for testing/cleanup)
  static Future<void> clearDestinationVerifications() async {
    try {
      final box = Hive.box<Map>(destinationVerificationsBoxName);
      await box.clear();
      print('✓ [LocalDatabaseService] All destination verifications cleared');
    } catch (e) {
      print('❌ [LocalDatabaseService] Error clearing destination verifications: $e');
    }
  }
}
