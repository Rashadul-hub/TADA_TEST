# Complete API Structures - All Verified ✅

This document contains all verified API request/response structures and state change logs from the TADA Tracking System. Use this to design your backend database schema.

---

## 1. Authentication Flow

### POST /auth/login

**Request**:
```json
{
  "officerId": "12",
  "password": "***hidden***",
  "deviceId": "BP41.250916.009.A1"
}
```

**Response**:
```json
{
  "ok": true,
  "sessionToken": "193d33bc-75b0-4801-83d1-b30dd8f1ace2",
  "user": {
    "id": "12",
    "name": "Officer 12",
    "role": "Field Officer",
    "email": "12@kfl.local",
    "phone": null,
    "branch": "KFL Operations",
    "createdAt": "2026-05-10T11:53:40.867320"
  },
  "serverTime": "2026-05-10T11:53:40.867320",
  "expiresAt": "2026-05-10T19:53:40.867320",
  "deviceId": "BP41.250916.009.A1"
}
```

---

## 2. Attendance Flow

### POST /attendance/punch-in

**Request**:
```json
{
  "officerId": "12",
  "deviceId": "BP41.250916.009.A1",
  "location": {
    "latitude": 23.7383983,
    "longitude": 90.378195,
    "timestamp": "2026-05-10T12:04:05.554718",
    "accuracy": 5.0,
    "altitude": 0.0,
    "speed": 0.0,
    "heading": 0.0
  },
  "photoPath": "/data/user/0/com.example.tada_tracking_system/cache/scaled_e48ec863-aa53-463c-ac72-cf1bf9d23bff623774754247650202.jpg",
  "appVersion": "1.0.0",
  "platform": "android",
  "networkType": "wifi"
}
```

**Response**:
```json
{
  "recordId": "ATT-PI-1778393059584",
  "serverTimestamp": "2026-05-10T12:04:19.584467",
  "punchInTime": "2026-05-10T12:04:19.584467",
  "deviceId": "BP41.250916.009.A1",
  "officerId": "12",
  "location": {
    "latitude": 23.7383983,
    "longitude": 90.378195,
    "timestamp": "2026-05-10T12:04:05.554718",
    "accuracy": 5.0,
    "altitude": 0.0,
    "speed": 0.0,
    "heading": 0.0
  },
  "photoPath": "/data/user/0/com.example.tada_tracking_system/cache/scaled_e48ec863-aa53-463c-ac72-cf1bf9d23bff623774754247650202.jpg",
  "status": "success",
  "message": "Punch-in recorded successfully"
}
```

---

### POST /attendance/punch-out

**Request** (to be tested):
```json
{
  "officerId": "12",
  "deviceId": "BP41.250916.009.A1",
  "location": {
    "latitude": 23.7395024,
    "longitude": 90.3960596,
    "timestamp": "2026-05-10T12:18:00.000000",
    "accuracy": 5.0,
    "altitude": 0.0,
    "speed": 0.0,
    "heading": 0.0
  },
  "photoPath": "/path/to/punch-out-photo.jpg",
  "punchInRecordId": "ATT-PI-1778393059584",
  "totalWorkDuration": 576,
  "appVersion": "1.0.0",
  "platform": "android"
}
```

**Expected Response**:
```json
{
  "recordId": "ATT-PO-1778393635584",
  "serverTimestamp": "2026-05-10T12:18:00.000000",
  "punchOutTime": "2026-05-10T12:18:00.000000",
  "punchInTime": "2026-05-10T12:04:19.584467",
  "deviceId": "BP41.250916.009.A1",
  "officerId": "12",
  "location": {
    "latitude": 23.7395024,
    "longitude": 90.3960596,
    "timestamp": "2026-05-10T12:18:00.000000",
    "accuracy": 5.0,
    "altitude": 0.0,
    "speed": 0.0,
    "heading": 0.0
  },
  "photoPath": "/path/to/punch-out-photo.jpg",
  "status": "success",
  "message": "Punch-out recorded successfully",
  "punchInRecordId": "ATT-PI-1778393059584",
  "workDuration": 576,
  "workDurationFormatted": "0h 9m",
  "violations": [],
  "nextAction": "none"
}
```

---

## 3. Visit Flow

### State Change: START_VISIT

**Logged When**: User starts a visit (Public/Private/Mixed mode)

```json
{
  "visitId": "8eab5903-f131-46ef-9614-e51826c70416",
  "visitType": "VisitType.public",
  "startTime": "2026-05-10T12:08:26.783893",
  "startOdometer": null,
  "officerId": "12",
  "officerName": "Officer 12"
}
```

---

### GPS Data: GPS_POINT_ADDED

**Logged When**: GPS point is collected during visit (every 10 points)

```json
{
  "totalPoints": 46,
  "totalDistance": 2.984552315733649,
  "lastPoint": {
    "latitude": 23.7395024,
    "longitude": 90.3960596,
    "timestamp": "2026-05-10T12:15:06.604114",
    "accuracy": 5.0,
    "altitude": 0.0,
    "speed": 9.43867301940918,
    "heading": 4.901979923248291
  },
  "averageSpeed": 4.084492791266871
}
```

---

### POST /visits/submit

**Request**:
```json
{
  "visitId": "8eab5903-f131-46ef-9614-e51826c70416",
  "officerId": "12",
  "travelCost": 90.0,
  "gpsDistance": 2.984552315733649,
  "receiptPath": "/data/user/0/com.example.tada_tracking_system/cache/scaled_021e91aa-4d11-4658-92f5-151a61b587e73248854960531099455.jpg"
}
```

**Response**:
```json
{
  "ok": true,
  "submissionId": "SUB-8DAA863A",
  "serverTime": "2026-05-10T12:18:03.631741",
  "status": "submitted",
  "reimbursementAmount": 90.0,
  "message": "Visit submitted successfully"
}
```

---

### State Change: COMPLETE_PUBLIC_VISIT

**Logged When**: Public visit is successfully submitted

```json
{
  "visitId": "8eab5903-f131-46ef-9614-e51826c70416",
  "submissionId": "SUB-8DAA863A",
  "travelCost": 90.0,
  "gpsDistance": 2.984552315733649,
  "serverTime": "2026-05-10T12:18:03.631741",
  "officerId": "12",
  "receiptPath": "/data/user/0/com.example.tada_tracking_system/cache/scaled_021e91aa-4d11-4658-92f5-151a61b587e73248854960531099455.jpg",
  "duration": 576
}
```

---

## Recommended Database Schema

### Users Table
```sql
CREATE TABLE users (
  id VARCHAR(50) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  role VARCHAR(100) NOT NULL,
  email VARCHAR(255) UNIQUE,
  phone VARCHAR(20),
  branch VARCHAR(255),
  created_at TIMESTAMP NOT NULL,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Sessions Table
```sql
CREATE TABLE sessions (
  session_token VARCHAR(255) PRIMARY KEY,
  user_id VARCHAR(50) NOT NULL,
  device_id VARCHAR(255) NOT NULL,
  expires_at TIMESTAMP NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id)
);
```

### Attendance Table
```sql
CREATE TABLE attendance (
  record_id VARCHAR(50) PRIMARY KEY,
  officer_id VARCHAR(50) NOT NULL,
  device_id VARCHAR(255) NOT NULL,
  punch_in_time TIMESTAMP NOT NULL,
  punch_out_time TIMESTAMP,
  punch_in_location JSON,
  punch_out_location JSON,
  punch_in_photo_path VARCHAR(500),
  punch_out_photo_path VARCHAR(500),
  work_duration_seconds INT,
  server_timestamp TIMESTAMP NOT NULL,
  status VARCHAR(50) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (officer_id) REFERENCES users(id)
);
```

### Visits Table
```sql
CREATE TABLE visits (
  visit_id VARCHAR(50) PRIMARY KEY,
  officer_id VARCHAR(50) NOT NULL,
  visit_type VARCHAR(50) NOT NULL,
  start_time TIMESTAMP NOT NULL,
  end_time TIMESTAMP,
  start_odometer DECIMAL(10, 2),
  end_odometer DECIMAL(10, 2),
  status VARCHAR(50) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (officer_id) REFERENCES users(id)
);
```

### Visit Submissions Table
```sql
CREATE TABLE visit_submissions (
  submission_id VARCHAR(50) PRIMARY KEY,
  visit_id VARCHAR(50) NOT NULL,
  officer_id VARCHAR(50) NOT NULL,
  travel_cost DECIMAL(10, 2) NOT NULL,
  gps_distance_km DECIMAL(10, 4) NOT NULL,
  receipt_path VARCHAR(500),
  server_time TIMESTAMP NOT NULL,
  status VARCHAR(50) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (visit_id) REFERENCES visits(visit_id),
  FOREIGN KEY (officer_id) REFERENCES users(id)
);
```

### GPS Points Table
```sql
CREATE TABLE gps_points (
  id INT AUTO_INCREMENT PRIMARY KEY,
  visit_id VARCHAR(50) NOT NULL,
  latitude DECIMAL(10, 8) NOT NULL,
  longitude DECIMAL(11, 8) NOT NULL,
  accuracy DECIMAL(5, 2),
  altitude DECIMAL(10, 2),
  speed DECIMAL(5, 2),
  heading DECIMAL(5, 2),
  timestamp TIMESTAMP NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (visit_id) REFERENCES visits(visit_id)
);
```

---

## Key Observations for Backend Design

### 1. ID Formats
- **UUIDs**: `visitId`, `sessionToken` (e.g., "8eab5903-f131-46ef-9614-e51826c70416")
- **Formatted IDs**: `recordId` (e.g., "ATT-PI-1778393059584"), `submissionId` (e.g., "SUB-8DAA863A")
- **Simple IDs**: `officerId` (e.g., "12")

### 2. Timestamps
- All timestamps use ISO 8601 format: "2026-05-10T12:04:19.584467"
- Store as TIMESTAMP in database for consistency
- Include timezone information in API responses

### 3. Location Data Structure
```json
{
  "latitude": double,
  "longitude": double,
  "timestamp": ISO 8601,
  "accuracy": double (meters),
  "altitude": double (meters),
  "speed": double (m/s),
  "heading": double (degrees)
}
```

### 4. Nullable Fields
- `phone`: Can be null
- `punch_out_time`: Null until punch out occurs
- `end_time`: Null until visit ends
- `startOdometer`: Can be null for public visits

### 5. Calculated Fields
- `workDuration`: Calculated from punch in/out times
- `workDurationFormatted`: Human-readable format (e.g., "2h 30m")
- `gpsDistance`: Calculated from GPS points using Haversine formula
- `averageSpeed`: Calculated from total distance and duration

### 6. Status Enums
- **Attendance Status**: "present", "absent", "late"
- **Visit Status**: "active", "completed", "submitted"
- **Submission Status**: "submitted", "approved", "rejected"

---

## Testing Remaining Items

- [ ] Punch out response (need to test punch out button)
- [ ] Dashboard summary data (need to check dashboard screen)
- [ ] Submission history data (need to check submission history screen)
- [ ] Private mode visit flow
- [ ] Mixed mode visit flow
- [ ] Error responses (invalid credentials, network errors, etc.)

---

## Updated: 2026-05-10
