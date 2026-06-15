# Debug Print Statements Guide

## Overview
This guide shows you where to add print statements to see JSON-formatted output for all core actions in your app.

## Setup Complete ✅

I've already added:
1. **Debug Logger Utility** (`lib/utils/debug_logger.dart`) - Formats JSON output
2. **Login API** - Prints request/response
3. **Punch In/Out** - Prints request/response  
4. **Visit Submit** - Prints request/response

## Remaining Print Statements to Add

### 1. GPS Verification (lib/services/prototype_backend_service.dart)

**Location:** Line ~215 in `verifyVisitGeoTrail` method

**Add after line 216:**
```dart
// Log request
DebugLogger.logJsonRequest('POST /visits/verify-geo', {
  'pointCount': points.length,
  'firstPoint': points.isNotEmpty ? points.first.toMap() : null,
  'lastPoint': points.isNotEmpty ? points.last.toMap() : null,
});
```

**Add before return statement:**
```dart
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
```

---

### 2. Visit Submission (lib/services/backend/bi_submission_service.dart)

**Add at the beginning of `submitVisitToBI` method:**
```dart
import '../utils/debug_logger.dart';

// Log visit submission
DebugLogger.logVisitData('SUBMIT_VISIT_TO_BI', {
  'visitId': visit.id,
  'officerId': officerId,
  'visitType': visit.visitType.toString(),
  'startTime': visit.startTime.toIso8601String(),
  'endTime': visit.endTime?.toIso8601String(),
  'totalGpsDistance': visit.totalGpsDistance,
  'totalOdometerDistance': visit.totalOdometerDistance,
  'variance': visit.variancePercentage,
  'segments': visit.segments.map((s) => s.toJson()).toList(),
});
```

---

### 3. Mixed Mode Submission (lib/services/backend/visit_payload_builder.dart)

**Already has logging at line ~150!** ✅

The `buildMixedModePayload` method already prints odometer history.

---

### 4. App State Changes (lib/providers/app_state_provider.dart)

**Add to `startVisit` method (after line ~240):**
```dart
import '../utils/debug_logger.dart';

DebugLogger.logStateChange('START_VISIT', {
  'visitId': visitId,
  'visitType': type.toString(),
  'startTime': startTime.toIso8601String(),
  'startOdometer': startOdometer,
  'officerId': state.user?.id,
});
```

**Add to `completePublicVisit` method (after successful submission):**
```dart
DebugLogger.logStateChange('COMPLETE_PUBLIC_VISIT', {
  'visitId': visit.id,
  'submissionId': result.submissionId,
  'travelCost': travelCost,
  'gpsDistance': totalGpsKm,
  'serverTime': result.serverTime.toIso8601String(),
});
```

---

### 5. GPS Tracking (lib/providers/visit_route_tracker_provider.dart)

**Add to `addPoint` method:**
```dart
import '../utils/debug_logger.dart';

if (points.length % 10 == 0) { // Log every 10th point
  DebugLogger.logGpsData('GPS_POINT_ADDED', {
    'totalPoints': points.length,
    'totalDistance': totalDistance,
    'lastPoint': point.toMap(),
    'averageSpeed': points.length > 1 ? totalDistance / (points.length * 0.016) : 0,
  });
}
```

---

### 6. Private Mode Start (lib/screens/private_visits/private_mode_start_screen.dart)

**Add in `_handleStartVisit` method (after validation):**
```dart
import '../../utils/debug_logger.dart';

DebugLogger.logVisitData('PRIVATE_MODE_START', {
  'startOdometer': double.parse(_odometerController.text),
  'odometerImagePath': _odometerImagePath,
  'timestamp': DateTime.now().toIso8601String(),
});
```

---

### 7. Private Mode End (lib/screens/private_visits/private_visit_end_screen.dart)

**Add in `_handleSubmit` method (after validation):**
```dart
import '../../utils/debug_logger.dart';

DebugLogger.logVisitData('PRIVATE_MODE_END', {
  'startOdometer': widget.startOdometer,
  'endOdometer': double.parse(_endOdometerController.text),
  'odometerDistance': endReading - widget.startOdometer,
  'gpsDistance': widget.geoDistance,
  'variance': variance,
  'isWithinTolerance': isWithinTolerance,
  'duration': widget.duration,
  'endOdometerImagePath': _odometerImagePath,
  'timestamp': DateTime.now().toIso8601String(),
});
```

---

### 8. Mixed Mode Start (lib/screens/mixed_visits/mixed_mode_start_screen.dart)

**Add in `_handleStart` method (after validation):**
```dart
import '../../utils/debug_logger.dart';

DebugLogger.logVisitData('MIXED_MODE_START', {
  'startOdometer': double.parse(_odometerController.text),
  'odometerImagePath': _odometerImagePath,
  'initialMode': 'private',
  'timestamp': DateTime.now().toIso8601String(),
});
```

---

### 9. Mixed Mode Switch (lib/screens/mixed_visits/mixed_mode_active_screen.dart)

**Add in `_handleSwitchToPublic` method (after validation):**
```dart
import '../../utils/debug_logger.dart';

DebugLogger.logVisitData('SWITCH_TO_PUBLIC', {
  'currentOdometer': currentOdometer,
  'currentGpsDistance': currentGpsDistance,
  'segmentId': newSegment.id,
  'switchLocation': {
    'latitude': currentLocation?.latitude,
    'longitude': currentLocation?.longitude,
  },
  'timestamp': DateTime.now().toIso8601String(),
});
```

**Add in `_handleSwitchToPrivate` method (after validation):**
```dart
DebugLogger.logVisitData('SWITCH_TO_PRIVATE', {
  'currentOdometer': currentOdometer,
  'currentGpsDistance': currentGpsDistance,
  'segmentId': newSegment.id,
  'switchLocation': {
    'latitude': currentLocation?.latitude,
    'longitude': currentLocation?.longitude,
  },
  'timestamp': DateTime.now().toIso8601String(),
});
```

---

### 10. Mixed Mode End (lib/screens/mixed_visits/mixed_mode_end_screen.dart)

**Add in `_handleSubmit` method (after validation):**
```dart
import '../../utils/debug_logger.dart';

DebugLogger.logVisitData('MIXED_MODE_END', {
  'startOdometer': widget.startOdometer,
  'endOdometer': double.parse(_endOdometerController.text),
  'totalOdometerDistance': endReading - widget.startOdometer,
  'totalGpsDistance': widget.totalDistance,
  'totalPrivateDistance': widget.totalPrivateDistance,
  'totalPublicDistance': widget.totalPublicDistance,
  'publicSegments': widget.publicSegments,
  'privateSegments': widget.privateSegments,
  'variance': variance,
  'isWithinTolerance': isWithinTolerance,
  'duration': widget.duration,
  'odometerHistory': widget.odometerHistory,
  'timestamp': DateTime.now().toIso8601String(),
});
```

---

### 11. Public Mode (lib/screens/public_visits/public_visit_end_screen.dart)

**Add in submit method:**
```dart
import '../../utils/debug_logger.dart';

DebugLogger.logVisitData('PUBLIC_MODE_END', {
  'gpsDistance': widget.distance,
  'travelCost': double.parse(_costController.text),
  'duration': widget.duration,
  'receiptPath': _receiptImagePath,
  'timestamp': DateTime.now().toIso8601String(),
});
```

---

## How to Use

1. **Run your app** in debug mode
2. **Perform actions** (login, start visit, etc.)
3. **Check console output** - you'll see formatted JSON like:

```
═══════════════════════════════════════════════════════════════
📡 API RESPONSE: POST /auth/login
═══════════════════════════════════════════════════════════════
{
  "ok": true,
  "sessionToken": "abc-123-xyz",
  "user": {
    "id": "OFF123",
    "name": "Officer OFF123",
    "role": "Field Officer",
    ...
  }
}
═══════════════════════════════════════════════════════════════
```

## Testing Checklist

- [ ] Login
- [ ] Punch In
- [ ] Punch Out
- [ ] Start Public Visit
- [ ] End Public Visit
- [ ] Start Private Visit
- [ ] End Private Visit
- [ ] Start Mixed Visit
- [ ] Switch to Public
- [ ] Switch to Private
- [ ] End Mixed Visit
- [ ] GPS Tracking
- [ ] Submit Visit

All outputs will be in JSON format matching the backend API specification!
