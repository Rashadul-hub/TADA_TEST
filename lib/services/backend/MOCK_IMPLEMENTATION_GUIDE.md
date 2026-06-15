# Backend Mock Implementation Guide

## Overview
All backend services in Phases 1, 2, and 4 are currently using **MOCK DATA** for prototype testing.
The backend developer should implement real API endpoints that mirror this behavior.

## Base URL
```
https://api.tada-tracking.local
```

## API Endpoints to Implement

### 1. GPS Verification
**Endpoint**: `POST /api/v1/visits/verify-gps`

**Request**:
```json
{
  "points": [
    {
      "latitude": 12.9716,
      "longitude": 77.5946,
      "timestamp": "2026-04-29T10:30:00Z",
      "accuracy": 10.5
    }
  ],
  "visitId": "visit-123",
  "submittedAt": "2026-04-29T11:00:00Z"
}
```

**Response**:
```json
{
  "acceptedDistanceKm": 15.5,
  "pointCount": 150,
  "verificationId": "verify-456",
  "verifiedAt": "2026-04-29T11:00:05Z",
  "anomalies": []
}
```

**Mock Behavior**:
- Calculates distance using Haversine formula
- Always returns valid verification
- No anomalies in prototype mode

---

### 2. OCR Validation
**Endpoint**: `POST /api/v1/ocr/validate-odometer`

**Request** (multipart/form-data):
```
visitId: "visit-123"
capturedAt: "2026-04-29T10:30:00Z"
image: <binary file>
```

**Response**:
```json
{
  "reading": 45234.5,
  "confidence": 0.95,
  "extractedAt": "2026-04-29T10:30:05Z"
}
```

**Mock Behavior**:
- Returns realistic odometer reading (45000 + random)
- Always returns high confidence (0.95)
- Simulates 800ms processing time

---

### 3. Visit Submission
**Endpoint**: `POST /api/v1/visits/submit`

**Request**:
```json
{
  "visitId": "visit-123",
  "officerId": "officer-456",
  "startTime": "2026-04-29T09:00:00Z",
  "endTime": "2026-04-29T11:00:00Z",
  "startOdometer": 45000.0,
  "endOdometer": 45015.5,
  "gpsDistance": 15.5,
  "photoBase64": ["base64string1", "base64string2"],
  "deviceId": "device-789",
  "appVersion": "1.0.0",
  "timestamp": "2026-04-29T11:00:00Z",
  "notes": "Optional notes",
  "exceptionReason": "Optional exception reason"
}
```

**Response**:
```json
{
  "visitId": "visit-123",
  "serverTimestamp": "2026-04-29T11:00:05Z",
  "submissionId": "sub-789"
}
```

**Mock Behavior**:
- Validates all required fields
- Returns server timestamp
- Generates unique submission ID
- Simulates 1000ms processing time

---

### 4. BI Verification
**Endpoint**: `POST /api/v1/visits/{visitId}/verify`

**Request**:
```json
{
  "visitId": "visit-123",
  "variance": 3.5,
  "gpsDistance": 15.5,
  "odometerDistance": 15.0,
  "submittedAt": "2026-04-29T11:00:00Z"
}
```

**Response**:
```json
{
  "visitId": "visit-123",
  "status": "approved",
  "autoApproved": true,
  "variance": 3.5,
  "verifiedAt": "2026-04-29T11:00:05Z",
  "reimbursementAmount": 750.0,
  "reviewRequired": false
}
```

**Mock Behavior**:
- Auto-approves if variance ≤ 15%
- Calculates reimbursement: odometerDistance × ₹50/km
- Returns "pending_review" if variance > 15%
- Simulates 600ms processing time

---

### 5. BI Verification Status
**Endpoint**: `GET /api/v1/visits/{visitId}/verification-status`

**Response**:
```json
{
  "visitId": "visit-123",
  "status": "approved",
  "verifiedAt": "2026-04-29T11:00:05Z",
  "reimbursementAmount": 750.0,
  "reviewedBy": "system",
  "reviewedAt": "2026-04-29T11:00:05Z"
}
```

---

## Authentication Headers
All requests include:
```
Authorization: Bearer <session_token>
X-Device-ID: <device_id>
Content-Type: application/json
Accept: application/json
```

## Error Responses
All endpoints should return standard error format:
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "User-friendly error message",
    "details": {}
  }
}
```

## HTTP Status Codes
- 200: Success
- 400: Validation error
- 401: Authentication error
- 403: Authorization error
- 404: Resource not found
- 500: Server error
- 503: Service unavailable

## Implementation Notes
1. All services log requests/responses via AuditLogger
2. All services use ConfigurationManager for timeouts
3. All services use ErrorHandlerService for error classification
4. All distance calculations use Haversine formula
5. All timestamps are in ISO 8601 format (UTC)
6. Photo uploads use multipart/form-data
7. Visit submissions require at least one photo

## Testing
The prototype app will work with these mock responses. Backend developer can:
1. Implement endpoints matching these contracts
2. Test with the prototype app
3. Verify all flows work end-to-end
4. Add real OCR processing, GPS validation logic, etc.
