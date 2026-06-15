# API Response Verification Guide

This guide helps you verify all API responses are printing correctly with complete field structures for backend API design.

## ✅ Verified Responses

### 1. Login (POST /auth/login)
**Status**: ✅ VERIFIED - Working correctly

**Request Fields**:
- `officerId`: string
- `password`: string (hidden in logs)
- `deviceId`: string

**Response Fields**:
- `ok`: boolean
- `sessionToken`: string (UUID)
- `user`: object
  - `id`: string
  - `name`: string
  - `role`: string
  - `email`: string
  - `phone`: string | null
  - `branch`: string
  - `createdAt`: ISO 8601 datetime
- `serverTime`: ISO 8601 datetime
- `expiresAt`: ISO 8601 datetime
- `deviceId`: string

---

## 🔄 To Be Verified

### 2. Punch In (POST /attendance/punch-in)
**Status**: ✅ VERIFIED - Working correctly

**Request Fields**:
- `officerId`: string
- `deviceId`: string
- `location`: object | null
  - `latitude`: double
  - `longitude`: double
  - `accuracy`: double
  - `timestamp`: ISO 8601 datetime
- `photoPath`: string | null
- `appVersion`: string
- `platform`: string
- `networkType`: string

**Expected Response Fields**:
- `recordId`: string (format: ATT-PI-{timestamp})
- `serverTimestamp`: ISO 8601 datetime
- `punchInTime`: ISO 8601 datetime ⭐ NEW
- `deviceId`: string
- `officerId`: string
- `location`: object | null ⭐ NEW
- `photoPath`: string | null ⭐ NEW
- `status`: string
- `message`: string

**How to Test**:
1. Login to the app
2. Click "Punch In" button on dashboard
3. Check console output for the response

---

### 3. Punch Out (POST /attendance/punch-out)
**Status**: 🔄 NEEDS TESTING

**Request Fields**:
- `officerId`: string
- `deviceId`: string
- `location`: object | null
- `photoPath`: string | null
- `punchInRecordId`: string
- `totalWorkDuration`: int (seconds)
- `appVersion`: string
- `platform`: string

**Expected Response Fields**:
- `recordId`: string (format: ATT-PO-{timestamp})
- `serverTimestamp`: ISO 8601 datetime
- `punchOutTime`: ISO 8601 datetime ⭐ NEW
- `punchInTime`: ISO 8601 datetime ⭐ NEW
- `deviceId`: string
- `officerId`: string
- `location`: object | null ⭐ NEW
- `photoPath`: string | null ⭐ NEW
- `status`: string
- `message`: string
- `punchInRecordId`: string
- `workDuration`: int (seconds)
- `workDurationFormatted`: string (e.g., "2h 30m")
- `violations`: array
- `nextAction`: string

**How to Test**:
1. After punching in, click "Punch Out" button
2. Confirm the punch out dialog
3. Check console output for the response

---

### 4. Start Visit
**Status**: ✅ VERIFIED - Working correctly

**State Change Log**:
- `visitId`: "8eab5903-f131-46ef-9614-e51826c70416" (UUID)
- `visitType`: "VisitType.public"
- `startTime`: "2026-05-10T12:08:26.783893"
- `startOdometer`: null
- `officerId`: "12"
- `officerName`: "Officer 12"

---

### 5. Complete Public Visit (POST /visits/submit)
**Status**: ✅ VERIFIED - Working correctly

**Request Fields**:
- `visitId`: "8eab5903-f131-46ef-9614-e51826c70416"
- `officerId`: "12"
- `travelCost`: 90.0
- `gpsDistance`: 2.984552315733649
- `receiptPath`: "/data/user/0/com.example.tada_tracking_system/cache/scaled_021e91aa-4d11-4658-92f5-151a61b587e73248854960531099455.jpg"

**Response Fields**:
- `ok`: true
- `submissionId`: "SUB-8DAA863A"
- `serverTime`: "2026-05-10T12:18:03.631741"
- `status`: "submitted"
- `reimbursementAmount`: 90.0
- `message`: "Visit submitted successfully"

**State Change Log (COMPLETE_PUBLIC_VISIT)**:
- `visitId`: "8eab5903-f131-46ef-9614-e51826c70416"
- `submissionId`: "SUB-8DAA863A"
- `travelCost`: 90.0
- `gpsDistance`: 2.984552315733649
- `serverTime`: "2026-05-10T12:18:03.631741"
- `officerId`: "12"
- `receiptPath`: "/data/user/0/com.example.tada_tracking_system/cache/scaled_021e91aa-4d11-4658-92f5-151a61b587e73248854960531099455.jpg"
- `duration`: 576 (seconds)

---

### 6. GPS Verification (POST /visits/verify-geo)
**Status**: ✅ VERIFIED - Working correctly

**GPS Data Logged (GPS_POINT_ADDED)**:
- `totalPoints`: 46 (total GPS points collected)
- `totalDistance`: 2.984552315733649 (km)
- `lastPoint`: object
  - `latitude`: 23.7395024
  - `longitude`: 90.3960596
  - `timestamp`: "2026-05-10T12:15:06.604114"
  - `accuracy`: 5.0
  - `altitude`: 0.0
  - `speed`: 9.43867301940918
  - `heading`: 4.901979923248291
- `averageSpeed`: 4.084492791266871 (km/h)

**Route Details Captured**:
- First Point: Lat: 23.7383983, Lon: 90.378195
- Last Point: Lat: 23.7395024, Lon: 90.3960596
- Total Points: 46
- Duration: 576 seconds (9 minutes 36 seconds)

---

## Testing Checklist

- [x] Login response verified
- [x] Punch in response verified
- [ ] Punch out response verified
- [x] Visit start state change verified
- [x] Public visit submission verified
- [x] GPS verification verified
- [ ] Dashboard summary data verified
- [ ] Submission history data verified

---

## Notes for Backend API Design

### Key Observations:
1. **Timestamps**: All use ISO 8601 format for consistency
2. **IDs**: Mix of UUIDs (visitId, sessionToken) and formatted strings (recordId)
3. **Nullable Fields**: Clearly marked with `| null` in field descriptions
4. **Location Data**: Consistent structure across all endpoints
5. **Error Handling**: `ok` boolean + `errorMessage` pattern for failures

### Recommended Database Schema Fields:

**Attendance Table**:
- `record_id` (PK)
- `officer_id` (FK)
- `device_id`
- `punch_in_time` (timestamp)
- `punch_out_time` (timestamp, nullable)
- `punch_in_location` (JSON)
- `punch_out_location` (JSON, nullable)
- `punch_in_photo_path` (string, nullable)
- `punch_out_photo_path` (string, nullable)
- `work_duration_seconds` (int, nullable)
- `server_timestamp` (timestamp)
- `status` (enum)

**Visit Submissions Table**:
- `submission_id` (PK)
- `visit_id` (FK)
- `officer_id` (FK)
- `travel_cost` (decimal)
- `gps_distance_km` (decimal)
- `receipt_path` (string)
- `server_time` (timestamp)
- `status` (enum)

---

## Updated: 2026-05-10
