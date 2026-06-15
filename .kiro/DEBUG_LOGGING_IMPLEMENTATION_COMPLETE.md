# Debug Logging Implementation - Complete

## Overview
Comprehensive JSON-formatted debug logging has been added throughout the application to help you see the exact data structure and field names for every core action. This will help you design the backend API by showing you what data is being collected and sent.

## Implementation Status

### ✅ COMPLETED

#### 1. Backend Service Layer (`lib/services/prototype_backend_service.dart`)
- **Login** (POST /auth/login)
  - Request: officerId, password (hidden), deviceId
  - Response: sessionToken, user object, serverTime, expiresAt, deviceId
  
- **Punch In** (POST /attendance/punch-in)
  - Request: officerId, deviceId, location, photoPath
  - Response: recordId, serverTimestamp, deviceId, officerId, status, message
  
- **Punch Out** (POST /attendance/punch-out)
  - Request: officerId, deviceId, location, photoPath
  - Response: recordId, serverTimestamp, deviceId, officerId, status, message
  
- **Visit Submit** (POST /visits/submit)
  - Request: visitId, officerId, travelCost, gpsDistance, receiptPath
  - Response: submissionId, serverTime, status, reimbursementAmount, message
  
- **GPS Verification** (POST /visits/verify-geo)
  - Request: pointCount, firstPoint, lastPoint
  - Response: acceptedDistanceKm, pointCount, verifiedAt, status, anomalies

#### 2. App State Provider (`lib/providers/app_state_provider.dart`)
- **Start Visit** (STATE CHANGE)
  - Data: visitId, visitType, startTime, startOdometer, officerId, officerName
  
- **Complete Public Visit** (STATE CHANGE)
  - Data: visitId, submissionId, travelCost, gpsDistance, serverTime, officerId, receiptPath, duration

#### 3. GPS Route Tracker (`lib/providers/visit_route_tracker_provider.dart`)
- **GPS Point Added** (every 10 points)
  - Data: totalPoints, totalDistance, lastPoint (lat/lon/timestamp/accuracy/altitude/speed/heading), averageSpeed

#### 4. Dashboard Screen (`lib/screens/dashboard/dashboard_screen.dart`)
- **Dashboard Summary** (GET /dashboard/summary)
  - Data: officerId, officerName, isPunchedIn, punchInTime, activeVisitId, todayStats (visitsCompleted, totalDistance, date), recentActivity (last 3 visits)

#### 5. Submission History Screen (`lib/screens/submissions/submission_history_screen.dart`)
- **Submission History** (GET /submissions/history)
  - Data: officerId, totalSubmissions, totalDistance, submissions array (id, visitId, visitType, status, distance, submittedAt, hasExceptions, officerId)

#### 6. Private Mode Screens
- **Private Mode Start** (`lib/screens/private_visits/private_mode_start_screen.dart`)
  - Data: startOdometer, odometerImagePath, timestamp
  
- **Private Mode End** (`lib/screens/private_visits/private_visit_end_screen.dart`)
  - Data: startOdometer, endOdometer, odometerDistance, gpsDistance, variance, isWithinTolerance, duration, endOdometerImagePath, timestamp

#### 7. Public Mode Screens
- **Public Mode End** (`lib/screens/public_visits/public_visit_end_screen.dart`)
  - Data: gpsDistance, travelCost, duration, receiptPath, timestamp

#### 8. Mixed Mode Screens
- **Mixed Mode Start** (`lib/screens/mixed_visits/mixed_mode_start_screen.dart`)
  - Data: startOdometer, odometerImagePath, initialMode (always "private"), timestamp

## Output Format

All logs use the `DebugLogger` utility which formats output in JSON with clear visual separators:

```
═══════════════════════════════════════════════════════════════
📤 API REQUEST: POST /auth/login
═══════════════════════════════════════════════════════════════
{
  "officerId": "OFF123",
  "password": "***hidden***",
  "deviceId": "device-abc-123"
}
═══════════════════════════════════════════════════════════════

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
    "email": "OFF123@kfl.local",
    "phone": null,
    "branch": "KFL Operations",
    "createdAt": "2026-05-10T10:30:00.000Z"
  },
  "serverTime": "2026-05-10T10:30:00.000Z",
  "expiresAt": "2026-05-10T18:30:00.000Z",
  "deviceId": "device-abc-123"
}
═══════════════════════════════════════════════════════════════
```

## Log Types

The `DebugLogger` provides 5 different log types:

1. **logJsonRequest** - API requests (📤)
2. **logJsonResponse** - API responses (📡)
3. **logStateChange** - App state changes (🔄)
4. **logGpsData** - GPS tracking data (📍)
5. **logVisitData** - Visit-related data (🚗)

## How to Use

1. **Run your app** in debug mode
2. **Perform any action** (login, start visit, punch in, etc.)
3. **Check the console output** - you'll see formatted JSON showing:
   - All field names being used
   - Data types and values
   - Complete data structures
   - Timestamps and IDs

## Example User Flow with Logging

### 1. Login
```
📤 API REQUEST: POST /auth/login
📡 API RESPONSE: POST /auth/login (with user data)
```

### 2. Punch In
```
📤 API REQUEST: POST /attendance/punch-in
📡 API RESPONSE: POST /attendance/punch-in (with recordId)
```

### 3. Start Private Visit
```
🚗 VISIT DATA: PRIVATE_MODE_START (with startOdometer)
🔄 STATE CHANGE: START_VISIT (with visitId, visitType)
```

### 4. GPS Tracking (every 10 points)
```
📍 GPS DATA: GPS_POINT_ADDED (with totalPoints, distance, lastPoint)
```

### 5. End Private Visit
```
🚗 VISIT DATA: PRIVATE_MODE_END (with all odometer and GPS data)
```

### 6. Submit Visit
```
📤 API REQUEST: POST /visits/verify-geo (with GPS points)
📡 API RESPONSE: POST /visits/verify-geo (with accepted distance)
📤 API REQUEST: POST /visits/submit (with visit data)
📡 API RESPONSE: POST /visits/submit (with submissionId)
🔄 STATE CHANGE: COMPLETE_PUBLIC_VISIT (with final data)
```

### 7. Punch Out
```
📤 API REQUEST: POST /attendance/punch-out
📡 API RESPONSE: POST /attendance/punch-out (with recordId)
```

## Remaining Work (Optional)

The following screens could also have logging added if needed:

1. **Mixed Mode Switch** (`lib/screens/mixed_visits/mixed_mode_active_screen.dart`)
   - Switch to Public mode
   - Switch to Private mode
   
2. **Mixed Mode End** (`lib/screens/mixed_visits/mixed_mode_end_screen.dart`)
   - End mixed visit with all segment data

3. **BI Submission Service** (`lib/services/backend/bi_submission_service.dart`)
   - Visit submission to BI system

These can be added following the same pattern shown in the guide (`.kiro/DEBUG_PRINT_STATEMENTS_GUIDE.md`).

## Benefits for Backend Development

With these logs, you can now:

1. **See exact field names** - Know what to expect in your backend API
2. **Understand data types** - See if fields are strings, numbers, booleans, etc.
3. **View complete structures** - See nested objects and arrays
4. **Track data flow** - Follow data from user input to API submission
5. **Design database schema** - Know what fields to store
6. **Create API contracts** - Define request/response formats
7. **Debug issues** - See exactly what data is being sent/received

## Testing Checklist

Walk through the app and verify logging for:

- [x] Login
- [x] Dashboard Summary
- [x] Punch In
- [x] Punch Out
- [x] Start Private Visit
- [x] GPS Tracking (every 10 points)
- [x] End Private Visit
- [x] Start Public Visit
- [x] End Public Visit
- [x] Start Mixed Visit
- [x] Submission History
- [ ] Switch to Public (optional)
- [ ] Switch to Private (optional)
- [ ] End Mixed Visit (optional)
- [x] GPS Verification
- [x] Visit Submit

## Files Modified

1. `lib/services/prototype_backend_service.dart` - Added GPS verification logging
2. `lib/providers/app_state_provider.dart` - Added visit start/complete logging
3. `lib/providers/visit_route_tracker_provider.dart` - Added GPS tracking logging
4. `lib/screens/dashboard/dashboard_screen.dart` - Added dashboard summary logging
5. `lib/screens/submissions/submission_history_screen.dart` - Added submission history logging
6. `lib/screens/private_visits/private_mode_start_screen.dart` - Added start logging
7. `lib/screens/private_visits/private_visit_end_screen.dart` - Added end logging
8. `lib/screens/public_visits/public_visit_end_screen.dart` - Added end logging
9. `lib/screens/mixed_visits/mixed_mode_start_screen.dart` - Added start logging

## Next Steps

1. Run the app and test each flow
2. Copy the JSON output from console
3. Use the JSON structures to design your backend API
4. Create database tables based on the field names
5. Implement backend endpoints matching the request/response formats

All JSON output will show you exactly what data structure your backend needs to handle!
