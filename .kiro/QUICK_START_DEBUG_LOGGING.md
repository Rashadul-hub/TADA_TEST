# Quick Start: Debug Logging for Backend API Design

## What Was Added

I've added comprehensive JSON-formatted print statements throughout your app so you can see the exact data structure and field names for every action. This will help you design your backend API.

## How to Use

### Step 1: Run Your App
```bash
flutter run
```

### Step 2: Perform Actions
Walk through your app and perform these actions:
1. Login with any officer ID
2. Punch In
3. Start a visit (Private, Public, or Mixed)
4. Let GPS track for a bit
5. End the visit
6. Punch Out

### Step 3: Check Console Output
You'll see formatted JSON output like this:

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

## What You'll See

### 📤 API Requests
Shows what data is being sent to the backend:
- Field names
- Data types
- Values

### 📡 API Responses
Shows what data the backend should return:
- Response structure
- Field names
- Expected values

### 🔄 State Changes
Shows app state transitions:
- Visit start/end
- Mode switches
- User actions

### 📍 GPS Data
Shows GPS tracking data (every 10 points):
- Location coordinates
- Distance calculations
- Point count

### 🚗 Visit Data
Shows visit-related actions:
- Start/end data
- Odometer readings
- Mode switches

## Example: Complete Private Visit Flow

```
1. 🚗 VISIT DATA: PRIVATE_MODE_START
   {
     "startOdometer": 45230.5,
     "odometerImagePath": "/path/to/image.jpg",
     "timestamp": "2026-05-10T10:00:00.000Z"
   }

2. 🔄 STATE CHANGE: START_VISIT
   {
     "visitId": "abc-123-xyz",
     "visitType": "VisitType.private",
     "startTime": "2026-05-10T10:00:00.000Z",
     "startOdometer": 45230.5,
     "officerId": "OFF123",
     "officerName": "Officer OFF123"
   }

3. 📍 GPS DATA: GPS_POINT_ADDED (every 10 points)
   {
     "totalPoints": 10,
     "totalDistance": 2.34,
     "lastPoint": {
       "latitude": 12.9716,
       "longitude": 77.5946,
       "timestamp": "2026-05-10T10:05:00.000Z",
       "accuracy": 5.0,
       "altitude": 920.0,
       "speed": 15.5,
       "heading": 45.0
     },
     "averageSpeed": 14.625
   }

4. 🚗 VISIT DATA: PRIVATE_MODE_END
   {
     "startOdometer": 45230.5,
     "endOdometer": 45232.84,
     "odometerDistance": 2.34,
     "gpsDistance": 2.31,
     "variance": 1.28,
     "isWithinTolerance": true,
     "duration": 1800,
     "endOdometerImagePath": "/path/to/end-image.jpg",
     "timestamp": "2026-05-10T10:30:00.000Z"
   }

5. 📤 API REQUEST: POST /visits/verify-geo
   {
     "pointCount": 120,
     "firstPoint": {...},
     "lastPoint": {...}
   }

6. 📡 API RESPONSE: POST /visits/verify-geo
   {
     "acceptedDistanceKm": 2.31,
     "pointCount": 120,
     "verifiedAt": "2026-05-10T10:30:00.000Z",
     "status": "verified",
     "anomalies": []
   }

7. 📤 API REQUEST: POST /visits/submit
   {
     "visitId": "abc-123-xyz",
     "officerId": "OFF123",
     "travelCost": 0.0,
     "gpsDistance": 2.31,
     "receiptPath": null
   }

8. 📡 API RESPONSE: POST /visits/submit
   {
     "ok": true,
     "submissionId": "SUB-ABC123",
     "serverTime": "2026-05-10T10:30:00.000Z",
     "status": "submitted",
     "reimbursementAmount": 0.0,
     "message": "Visit submitted successfully"
   }
```

## Using This for Backend Development

### 1. Copy the JSON Output
Run your app, perform actions, and copy the JSON from the console.

### 2. Design Your API Endpoints
Use the request/response structures to define your API:

```
POST /api/v1/auth/login
Request: { officerId, password, deviceId }
Response: { sessionToken, user, serverTime, expiresAt }

POST /api/v1/attendance/punch-in
Request: { officerId, deviceId, location, photoPath }
Response: { recordId, serverTimestamp, status }

POST /api/v1/visits/verify-geo
Request: { pointCount, firstPoint, lastPoint }
Response: { acceptedDistanceKm, pointCount, verifiedAt, status, anomalies }

POST /api/v1/visits/submit
Request: { visitId, officerId, travelCost, gpsDistance, receiptPath }
Response: { submissionId, serverTime, status, reimbursementAmount }
```

### 3. Create Database Tables
Use the field names to design your database schema:

```sql
CREATE TABLE users (
  id VARCHAR(50) PRIMARY KEY,
  name VARCHAR(100),
  role VARCHAR(50),
  email VARCHAR(100),
  phone VARCHAR(20),
  branch VARCHAR(100),
  created_at TIMESTAMP
);

CREATE TABLE attendance (
  record_id VARCHAR(50) PRIMARY KEY,
  officer_id VARCHAR(50),
  device_id VARCHAR(50),
  server_timestamp TIMESTAMP,
  location_lat DECIMAL(10, 8),
  location_lon DECIMAL(11, 8),
  photo_path VARCHAR(255),
  status VARCHAR(20)
);

CREATE TABLE visits (
  visit_id VARCHAR(50) PRIMARY KEY,
  officer_id VARCHAR(50),
  visit_type VARCHAR(20),
  start_time TIMESTAMP,
  end_time TIMESTAMP,
  start_odometer DECIMAL(10, 2),
  end_odometer DECIMAL(10, 2),
  gps_distance DECIMAL(10, 2),
  travel_cost DECIMAL(10, 2),
  status VARCHAR(20)
);

CREATE TABLE gps_points (
  id SERIAL PRIMARY KEY,
  visit_id VARCHAR(50),
  latitude DECIMAL(10, 8),
  longitude DECIMAL(11, 8),
  timestamp TIMESTAMP,
  accuracy DECIMAL(10, 2),
  altitude DECIMAL(10, 2),
  speed DECIMAL(10, 2),
  heading DECIMAL(10, 2)
);
```

### 4. Implement Backend Endpoints
Use the JSON structures to implement your backend:

```javascript
// Example: Node.js/Express
app.post('/api/v1/auth/login', async (req, res) => {
  const { officerId, password, deviceId } = req.body;
  
  // Validate credentials
  const user = await validateUser(officerId, password);
  
  if (!user) {
    return res.status(401).json({
      ok: false,
      errorMessage: 'Invalid credentials',
      errorCode: 'AUTH_FAILED'
    });
  }
  
  // Generate session token
  const sessionToken = generateToken();
  
  // Return response matching the format
  res.json({
    ok: true,
    sessionToken,
    user: {
      id: user.id,
      name: user.name,
      role: user.role,
      email: user.email,
      phone: user.phone,
      branch: user.branch,
      createdAt: user.createdAt
    },
    serverTime: new Date().toISOString(),
    expiresAt: new Date(Date.now() + 8 * 60 * 60 * 1000).toISOString(),
    deviceId
  });
});
```

## Summary

You now have comprehensive logging that shows you:
- ✅ All API request formats
- ✅ All API response formats
- ✅ All data field names
- ✅ All data types
- ✅ Complete data structures
- ✅ State transitions
- ✅ GPS tracking data
- ✅ Visit flow data

Just run your app, perform actions, and copy the JSON output to design your backend!

## Need More Logging?

If you need logging for additional screens (like Mixed Mode switch or end), check the guide at:
`.kiro/DEBUG_PRINT_STATEMENTS_GUIDE.md`

It has exact code snippets for adding logging to any remaining screens.


## Dashboard and Submission History

### Dashboard Summary (GET /dashboard/summary)

When you open the dashboard, you'll see:

```
═══════════════════════════════════════════════════════════════
📡 API RESPONSE: GET /dashboard/summary
═══════════════════════════════════════════════════════════════
{
  "officerId": "OFF123",
  "officerName": "Officer OFF123",
  "isPunchedIn": true,
  "punchInTime": "2026-05-10T09:00:00.000Z",
  "activeVisitId": "abc-123-xyz",
  "todayStats": {
    "visitsCompleted": 3,
    "totalDistance": 45.67,
    "date": "2026-05-10"
  },
  "recentActivity": [
    {
      "visitId": "visit-1",
      "visitType": "VisitType.private",
      "distance": 12.34,
      "status": "VisitStatus.completed",
      "endTime": "2026-05-10T14:30:00.000Z"
    },
    {
      "visitId": "visit-2",
      "visitType": "VisitType.public",
      "distance": 23.45,
      "status": "VisitStatus.completed",
      "endTime": "2026-05-10T12:15:00.000Z"
    },
    {
      "visitId": "visit-3",
      "visitType": "VisitType.mixed",
      "distance": 9.88,
      "status": "VisitStatus.completed",
      "endTime": "2026-05-10T10:45:00.000Z"
    }
  ]
}
═══════════════════════════════════════════════════════════════
```

**Backend API Design:**
```
GET /api/v1/dashboard/summary?officerId={officerId}

Response:
{
  "officerId": string,
  "officerName": string,
  "isPunchedIn": boolean,
  "punchInTime": ISO8601 timestamp,
  "activeVisitId": string | null,
  "todayStats": {
    "visitsCompleted": number,
    "totalDistance": number (km),
    "date": ISO8601 date
  },
  "recentActivity": [
    {
      "visitId": string,
      "visitType": string,
      "distance": number (km),
      "status": string,
      "endTime": ISO8601 timestamp
    }
  ]
}
```

### Submission History (GET /submissions/history)

When you open submission history, you'll see:

```
═══════════════════════════════════════════════════════════════
📡 API RESPONSE: GET /submissions/history
═══════════════════════════════════════════════════════════════
{
  "officerId": "OFF123",
  "totalSubmissions": 15,
  "totalDistance": 234.56,
  "submissions": [
    {
      "id": "SUB-ABC123",
      "visitId": "visit-1",
      "visitType": "VisitType.private",
      "status": "submitted",
      "distance": 12.34,
      "submittedAt": "2026-05-10T14:30:00.000Z",
      "hasExceptions": false,
      "officerId": "OFF123"
    },
    {
      "id": "SUB-DEF456",
      "visitId": "visit-2",
      "visitType": "VisitType.public",
      "status": "approved",
      "distance": 23.45,
      "submittedAt": "2026-05-10T12:15:00.000Z",
      "hasExceptions": false,
      "officerId": "OFF123"
    },
    {
      "id": "SUB-GHI789",
      "visitId": "visit-3",
      "visitType": "VisitType.mixed",
      "status": "pending_review",
      "distance": 9.88,
      "submittedAt": "2026-05-10T10:45:00.000Z",
      "hasExceptions": true,
      "officerId": "OFF123"
    }
  ]
}
═══════════════════════════════════════════════════════════════
```

**Backend API Design:**
```
GET /api/v1/submissions/history?officerId={officerId}

Response:
{
  "officerId": string,
  "totalSubmissions": number,
  "totalDistance": number (km),
  "submissions": [
    {
      "id": string (submission ID),
      "visitId": string,
      "visitType": string,
      "status": string (submitted|approved|pending_review|rejected),
      "distance": number (km),
      "submittedAt": ISO8601 timestamp,
      "hasExceptions": boolean,
      "officerId": string
    }
  ]
}
```

**Database Schema for Submissions:**
```sql
CREATE TABLE submissions (
  id VARCHAR(50) PRIMARY KEY,
  visit_id VARCHAR(50),
  officer_id VARCHAR(50),
  visit_type VARCHAR(20),
  status VARCHAR(20),
  distance DECIMAL(10, 2),
  submitted_at TIMESTAMP,
  has_exceptions BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (visit_id) REFERENCES visits(visit_id),
  FOREIGN KEY (officer_id) REFERENCES users(id)
);

CREATE INDEX idx_submissions_officer ON submissions(officer_id);
CREATE INDEX idx_submissions_status ON submissions(status);
CREATE INDEX idx_submissions_submitted_at ON submissions(submitted_at DESC);
```

## Complete API Endpoints Summary

Based on all the logging, here are the complete API endpoints your backend needs:

### Authentication
- `POST /api/v1/auth/login` - User login

### Attendance
- `POST /api/v1/attendance/punch-in` - Record punch in
- `POST /api/v1/attendance/punch-out` - Record punch out

### Dashboard
- `GET /api/v1/dashboard/summary` - Get dashboard data (NEW!)

### Visits
- `POST /api/v1/visits/verify-geo` - Verify GPS trail
- `POST /api/v1/visits/submit` - Submit visit

### Submissions
- `GET /api/v1/submissions/history` - Get submission history (NEW!)
- `GET /api/v1/submissions/{id}` - Get submission details (optional)

All endpoints now have complete JSON structures showing exactly what data to send and receive!
