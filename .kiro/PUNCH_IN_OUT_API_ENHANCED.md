# Punch In/Out API Enhancement - Complete

## Overview
Enhanced punch in/out API logging with additional fields for comprehensive backend API design. All fields are now visible in console output for backend infrastructure planning.

---

## Punch In API

### Endpoint
`POST /attendance/punch-in`

### Request Structure
```json
{
  "officerId": "string",
  "deviceId": "string",
  "location": {
    "latitude": "number",
    "longitude": "number",
    "accuracy": "number",
    "altitude": "number",
    "speed": "number",
    "speedAccuracy": "number",
    "heading": "number",
    "timestamp": "ISO8601 string"
  },
  "photoPath": "string (optional)",
  "appVersion": "string",
  "platform": "string (android/ios)",
  "networkType": "string (wifi/mobile/none)"
}
```

### Response Structure
```json
{
  "recordId": "string (ATT-PI-{timestamp})",
  "serverTimestamp": "ISO8601 string",
  "deviceId": "string",
  "officerId": "string",
  "status": "success",
  "message": "Punch-in recorded successfully"
}
```

---

## Punch Out API

### Endpoint
`POST /attendance/punch-out`

### Request Structure
```json
{
  "officerId": "string",
  "deviceId": "string",
  "location": {
    "latitude": "number",
    "longitude": "number",
    "accuracy": "number",
    "altitude": "number",
    "speed": "number",
    "speedAccuracy": "number",
    "heading": "number",
    "timestamp": "ISO8601 string"
  },
  "photoPath": "string (optional)",
  "punchInRecordId": "string (links to punch-in)",
  "totalWorkDuration": "number (seconds)",
  "appVersion": "string",
  "platform": "string (android/ios)"
}
```

### Response Structure
```json
{
  "recordId": "string (ATT-PO-{timestamp})",
  "serverTimestamp": "ISO8601 string",
  "deviceId": "string",
  "officerId": "string",
  "status": "success",
  "message": "Punch-out recorded successfully",
  "punchInRecordId": "string (links to punch-in)",
  "workDuration": "number (seconds)",
  "workDurationFormatted": "string (e.g., '8h 30m')",
  "violations": ["array of policy violations"],
  "nextAction": "string (suggested next action)"
}
```

---

## Enhanced Fields Explanation

### Punch In Request
- **appVersion**: App version for compatibility tracking
- **platform**: Device platform (android/ios) for platform-specific analytics
- **networkType**: Network connectivity type (wifi/mobile/none) for reliability tracking

### Punch Out Request
- **punchInRecordId**: Links punch-out to corresponding punch-in record
- **totalWorkDuration**: Client-calculated work duration in seconds
- **appVersion**: App version for compatibility tracking
- **platform**: Device platform (android/ios)

### Punch Out Response
- **punchInRecordId**: Server confirms the linked punch-in record
- **workDuration**: Server-calculated work duration in seconds (authoritative)
- **workDurationFormatted**: Human-readable duration format
- **violations**: Array of policy violations (e.g., early punch-out, missing breaks, overtime)
- **nextAction**: Suggested next action for the officer (e.g., 'submit_timesheet', 'none')

---

## Implementation Details

### Files Modified
1. `lib/services/prototype_backend_service.dart`
   - Enhanced `recordPunchIn()` with appVersion, platform, networkType
   - Enhanced `recordPunchOut()` with punchInRecordId, totalWorkDuration, appVersion, platform
   - Updated `PunchOutcome` class to include punchInRecordId and workDuration
   - Added work duration calculation from punchInRecordId timestamp

2. `lib/providers/app_state_provider.dart`
   - Updated `punchOut()` to pass punchInRecordId from currentAttendance

### Testing Instructions
1. Run the app and login
2. Punch in - check console for enhanced request/response
3. Wait a few minutes
4. Punch out - check console for:
   - punchInRecordId in request
   - workDuration calculation in response
   - violations array (empty in prototype)
   - nextAction field

### Expected Console Output

**Punch In Request:**
```
═══════════════════════════════════════════════════════════════
📤 API REQUEST: POST /attendance/punch-in
═══════════════════════════════════════════════════════════════
{
  "officerId": "123",
  "deviceId": "device-uuid",
  "location": { ... },
  "photoPath": null,
  "appVersion": "1.0.0",
  "platform": "android",
  "networkType": "wifi"
}
═══════════════════════════════════════════════════════════════
```

**Punch Out Request:**
```
═══════════════════════════════════════════════════════════════
📤 API REQUEST: POST /attendance/punch-out
═══════════════════════════════════════════════════════════════
{
  "officerId": "123",
  "deviceId": "device-uuid",
  "location": { ... },
  "photoPath": null,
  "punchInRecordId": "ATT-PI-1234567890",
  "totalWorkDuration": 28800,
  "appVersion": "1.0.0",
  "platform": "android"
}
═══════════════════════════════════════════════════════════════
```

**Punch Out Response:**
```
═══════════════════════════════════════════════════════════════
📡 API RESPONSE: POST /attendance/punch-out
═══════════════════════════════════════════════════════════════
{
  "recordId": "ATT-PO-1234567890",
  "serverTimestamp": "2026-05-10T14:30:00.000Z",
  "deviceId": "device-uuid",
  "officerId": "123",
  "status": "success",
  "message": "Punch-out recorded successfully",
  "punchInRecordId": "ATT-PI-1234567890",
  "workDuration": 28800,
  "workDurationFormatted": "8h 0m",
  "violations": [],
  "nextAction": "none"
}
═══════════════════════════════════════════════════════════════
```

---

## Backend API Design Recommendations

### Database Schema
```sql
-- Attendance table
CREATE TABLE attendance (
  id VARCHAR(50) PRIMARY KEY,
  officer_id VARCHAR(50) NOT NULL,
  device_id VARCHAR(100) NOT NULL,
  punch_in_time TIMESTAMP NOT NULL,
  punch_out_time TIMESTAMP,
  punch_in_location JSONB,
  punch_out_location JSONB,
  punch_in_photo_path VARCHAR(500),
  punch_out_photo_path VARCHAR(500),
  work_duration_seconds INT,
  app_version VARCHAR(20),
  platform VARCHAR(20),
  network_type VARCHAR(20),
  violations JSONB,
  status VARCHAR(20),
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Index for quick lookups
CREATE INDEX idx_attendance_officer_date ON attendance(officer_id, DATE(punch_in_time));
CREATE INDEX idx_attendance_punch_in_time ON attendance(punch_in_time);
```

### Policy Violations Detection
The backend should check for:
- **Early punch-out**: Punch-out before minimum work hours
- **Late punch-in**: Punch-in after scheduled start time
- **Missing breaks**: No break recorded during long shifts
- **Overtime**: Work duration exceeds standard hours
- **Location mismatch**: Punch in/out from unauthorized locations

### Next Action Logic
- `submit_timesheet`: If end of pay period
- `take_break`: If worked 4+ hours without break
- `none`: Default state
- `contact_supervisor`: If violations detected

---

## Status
✅ **COMPLETE** - All enhancements implemented and ready for testing
