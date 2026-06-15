# API Response Print Statements - Complete User Flow

## User Flow: Login → Dashboard → Attendance → Visit (Public/Private) → Submission → Logout

---

## 1. LOGIN FLOW

### Endpoint: `POST /auth/login`
**File:** `lib/services/backend/prototype_backend_service.dart`
**Function:** `login()`

**Request Print:**
```dart
[AUDIT] Request: POST /api/v1/auth/login at {timestamp}
```

**Response Print (Success):**
```dart
[AUDIT] Response: 200 from /api/v1/auth/login ({size} bytes)
✓ [AppStateNotifier] Login state persisted to SharedPreferences
✓ [OfficerPanelApp] Restored login state from SharedPreferences
```

**Response Data:**
- `sessionToken`: UUID v4
- `user.name`: "Officer {ID}"
- `user.role`: "Field Officer"
- `user.id`: Officer ID
- `user.email`: "{id}@kfl.local"
- `user.branch`: "KFL Operations"
- `serverTime`: Current timestamp
- `expiresAt`: serverTime + 8 hours
- `deviceId`: Device identifier

**Response Print (Failure):**
```dart
[AUDIT] Response: 401 from /api/v1/auth/login
❌ Login failed: {errorMessage}
```

---

## 2. DASHBOARD FLOW

### Endpoint: `GET /dashboard/summary`
**File:** `lib/screens/dashboard/dashboard_screen.dart`
**Function:** Dashboard data loading

**Expected Prints:**
```dart
[AUDIT] Request: GET /api/v1/dashboard/summary at {timestamp}
[AUDIT] Response: 200 from /api/v1/dashboard/summary ({size} bytes)
```

**Response Data:**
- Total visits today
- Total distance covered
- Pending submissions
- Recent activity

**Note:** Currently using local state, no backend call implemented yet.

---

## 3. RECENT SUBMISSIONS FLOW

### Endpoint: `GET /submissions/recent`
**File:** `lib/screens/submissions/submission_history_screen.dart`
**Function:** Load recent submissions

**Expected Prints:**
```dart
[AUDIT] Request: GET /api/v1/submissions/recent at {timestamp}
[AUDIT] Response: 200 from /api/v1/submissions/recent ({size} bytes)
```

**Response Data:**
- Array of submissions with:
  - `submissionId`
  - `visitId`
  - `officerId`
  - `submittedAt`
  - `status` (pending/approved/rejected)
  - `totalDistance`
  - `totalAmount`

**Note:** Currently using mock data, no backend call implemented yet.

---

## 4. SUBMISSION DETAILS FLOW

### Endpoint: `GET /submissions/{submissionId}`
**File:** `lib/screens/submissions/submission_status_screen.dart`
**Function:** Load submission details

**Expected Prints:**
```dart
[AUDIT] Request: GET /api/v1/submissions/{submissionId} at {timestamp}
[AUDIT] Response: 200 from /api/v1/submissions/{submissionId} ({size} bytes)
```

**Response Data:**
- Full submission details
- GPS trail verification status
- OCR validation status
- BI verification status
- Approval/rejection reason

**Note:** Currently using mock data, no backend call implemented yet.

---

## 5. ATTENDANCE FLOW

### 5.1 Punch In

**Endpoint:** `POST /attendance/punch-in`
**File:** `lib/services/backend/prototype_backend_service.dart`
**Function:** `recordPunchIn()`

**Request Print:**
```dart
[AUDIT] Request: POST /api/v1/attendance/punch-in at {timestamp}
```

**Response Print:**
```dart
[AUDIT] Response: 200 from /api/v1/attendance/punch-in ({size} bytes)
✓ [AppStateNotifier] Attendance state persisted to SharedPreferences
```

**Response Data:**
- `recordId`: "ATT-PI-{timestamp}"
- `serverTimestamp`: Server time
- `deviceId`: Device identifier
- `officerId`: Officer ID

### 5.2 Punch Out

**Endpoint:** `POST /attendance/punch-out`
**File:** `lib/services/backend/prototype_backend_service.dart`
**Function:** `recordPunchOut()`

**Request Print:**
```dart
[AUDIT] Request: POST /api/v1/attendance/punch-out at {timestamp}
```

**Response Print:**
```dart
[AUDIT] Response: 200 from /api/v1/attendance/punch-out ({size} bytes)
✓ [AppStateNotifier] Attendance state cleared from SharedPreferences
```

**Response Data:**
- `recordId`: "ATT-PO-{timestamp}"
- `serverTimestamp`: Server time
- `deviceId`: Device identifier
- `officerId`: Officer ID

---

## 6. PUBLIC MODE END VISIT FLOW

### Phase 1: GPS Verification

**Endpoint:** `POST /visits/{visitId}/verify-gps`
**File:** `lib/services/backend/gps_verification_service.dart`
**Function:** `verifyGpsTrail()`

**Request Print:**
```dart
[AUDIT] Request: POST /api/v1/visits/verify-gps at {timestamp}
[GpsVerificationService] MOCK: Simulating GPS verification
  Visit ID: {visitId}
  Points: {pointCount}
```

**Response Print:**
```dart
[AUDIT] Response: 200 from /api/v1/visits/verify-gps (256 bytes)
[GpsVerificationService] MOCK: GPS verification successful
  Accepted distance: {distance} km
  Points verified: {pointCount}
  Verification ID: MOCK-{timestamp}
```

**Response Data:**
- `verificationId`: "MOCK-{timestamp}"
- `acceptedDistance`: Distance in km
- `pointsVerified`: Number of GPS points
- `anomalies`: Array of detected anomalies
- `verifiedAt`: Timestamp

### Phase 2: OCR Validation

**Endpoint:** `POST /visits/{visitId}/validate-ocr`
**File:** `lib/services/backend/ocr_validation_service.dart`
**Function:** `validateOdometer()`

**Request Print:**
```dart
[AUDIT] Request: POST /api/v1/visits/validate-ocr at {timestamp}
[OcrValidationService] MOCK: Simulating OCR validation
  Visit ID: {visitId}
  Start odometer: {startOdometer} km
  End odometer: {endOdometer} km
```

**Response Print:**
```dart
[AUDIT] Response: 200 from /api/v1/visits/validate-ocr (256 bytes)
[OcrValidationService] MOCK: OCR validation successful
  Start reading: {startOdometer} km (confidence: 0.95)
  End reading: {endOdometer} km (confidence: 0.95)
  Validation ID: MOCK-{timestamp}
```

**Response Data:**
- `validationId`: "MOCK-{timestamp}"
- `startOdometerReading`: Start odometer value
- `endOdometerReading`: End odometer value
- `startConfidence`: 0.95
- `endConfidence`: 0.95
- `validatedAt`: Timestamp

### Phase 3: Visit Persistence

**Endpoint:** `POST /visits/{visitId}/submit`
**File:** `lib/services/backend/visit_persistence_service.dart`
**Function:** `submitVisit()`

**Request Print:**
```dart
[AUDIT] Request: POST /api/v1/visits/submit at {timestamp}
[VisitPersistenceService] MOCK: Simulating visit submission
  Visit ID: {visitId}
  Officer ID: {officerId}
  Duration: {duration} minutes
  GPS distance: {gpsDistance} km
  Odometer distance: {odometerDistance} km
```

**Response Print:**
```dart
[AUDIT] Response: 200 from /api/v1/visits/submit (256 bytes)
[VisitPersistenceService] MOCK: Visit submission successful
  Submission ID: {submissionId}
  Server timestamp: {serverTimestamp}
```

**Response Data:**
- `visitId`: Visit identifier
- `submissionId`: "MOCK-{timestamp}"
- `serverTimestamp`: Server time

### Phase 4: BI Verification

**Endpoint:** `POST /visits/{visitId}/verify-bi`
**File:** `lib/services/backend/bi_verification_service.dart`
**Function:** `verifyBusinessIntelligence()`

**Request Print:**
```dart
[AUDIT] Request: POST /api/v1/visits/verify-bi at {timestamp}
[BiVerificationService] MOCK: Simulating BI verification
  Visit ID: {visitId}
  GPS distance: {gpsDistance} km
  Odometer distance: {odometerDistance} km
  Duration: {duration} minutes
```

**Response Print:**
```dart
[AUDIT] Response: 200 from /api/v1/visits/verify-bi (256 bytes)
[BiVerificationService] MOCK: BI verification successful
  Verification ID: MOCK-{timestamp}
  Status: approved
  Confidence score: 0.95
```

**Response Data:**
- `verificationId`: "MOCK-{timestamp}"
- `status`: "approved" | "flagged" | "rejected"
- `confidenceScore`: 0.95
- `flags`: Array of detected issues
- `verifiedAt`: Timestamp

---

## 7. PRIVATE MODE END VISIT FLOW

### Phase 1: GPS Verification

**Endpoint:** `POST /visits/{visitId}/verify-gps`
**File:** `lib/services/backend/gps_verification_service.dart`
**Function:** `verifyGpsTrail()`

**Request Print:**
```dart
[AUDIT] Request: POST /api/v1/visits/verify-gps at {timestamp}
[GpsVerificationService] MOCK: Simulating GPS verification
  Visit ID: {visitId}
  Points: {pointCount}
```

**Response Print:**
```dart
[AUDIT] Response: 200 from /api/v1/visits/verify-gps (256 bytes)
[GpsVerificationService] MOCK: GPS verification successful
  Accepted distance: {distance} km
  Points verified: {pointCount}
  Verification ID: MOCK-{timestamp}
```

**Response Data:**
- Same as Public Mode GPS Verification

### Phase 2: Visit Persistence (No OCR)

**Endpoint:** `POST /visits/{visitId}/submit`
**File:** `lib/services/backend/visit_persistence_service.dart`
**Function:** `submitVisit()`

**Request Print:**
```dart
[AUDIT] Request: POST /api/v1/visits/submit at {timestamp}
[VisitPersistenceService] MOCK: Simulating visit submission
  Visit ID: {visitId}
  Officer ID: {officerId}
  Duration: {duration} minutes
  GPS distance: {gpsDistance} km
  Mode: PRIVATE (no odometer)
```

**Response Print:**
```dart
[AUDIT] Response: 200 from /api/v1/visits/submit (256 bytes)
[VisitPersistenceService] MOCK: Visit submission successful
  Submission ID: {submissionId}
  Server timestamp: {serverTimestamp}
```

**Response Data:**
- Same as Public Mode Visit Persistence

### Phase 3: BI Verification

**Endpoint:** `POST /visits/{visitId}/verify-bi`
**File:** `lib/services/backend/bi_verification_service.dart`
**Function:** `verifyBusinessIntelligence()`

**Request Print:**
```dart
[AUDIT] Request: POST /api/v1/visits/verify-bi at {timestamp}
[BiVerificationService] MOCK: Simulating BI verification
  Visit ID: {visitId}
  GPS distance: {gpsDistance} km
  Duration: {duration} minutes
  Mode: PRIVATE
```

**Response Print:**
```dart
[AUDIT] Response: 200 from /api/v1/visits/verify-bi (256 bytes)
[BiVerificationService] MOCK: BI verification successful
  Verification ID: MOCK-{timestamp}
  Status: approved
  Confidence score: 0.95
```

**Response Data:**
- Same as Public Mode BI Verification

---

## 8. LOGOUT FLOW

### Endpoint: `POST /auth/logout`
**File:** `lib/providers/app_state_provider.dart`
**Function:** `logout()`

**Expected Prints:**
```dart
[AUDIT] Request: POST /api/v1/auth/logout at {timestamp}
[AUDIT] Response: 200 from /api/v1/auth/logout
✓ [AppStateNotifier] Login state cleared from SharedPreferences
```

**Note:** Currently only clears local state, no backend call implemented yet.

---

## GAPS IDENTIFIED AND ADDED

### Additional Core Functions Found:

9. **Change Password**
   - Endpoint: `POST /auth/change-password`
   - File: `lib/screens/auth/change_password_screen.dart`
   - Status: Not implemented yet

10. **Forgot Password**
    - Endpoint: `POST /auth/forgot-password`
    - File: `lib/screens/auth/forgot_password_screen.dart`
    - Status: Not implemented yet

11. **Reset Password**
    - Endpoint: `POST /auth/reset-password`
    - File: `lib/screens/auth/reset_password_screen.dart`
    - Status: Not implemented yet

12. **Profile Management**
    - Endpoint: `GET /profile`
    - File: `lib/screens/dashboard/profile_screen.dart`
    - Status: Not implemented yet

13. **Analytics Dashboard**
    - Endpoint: `GET /analytics/monthly-report`
    - File: `lib/screens/dashboard/analytics_dashboard_screen.dart`
    - Status: Not implemented yet

---

## SUMMARY OF IMPLEMENTATION STATUS

| Function | Endpoint | Status | Mock Data |
|----------|----------|--------|-----------|
| 1. Login | POST /auth/login | ✅ Implemented | ✅ Yes |
| 2. Dashboard | GET /dashboard/summary | ❌ Not implemented | ❌ No |
| 3. Recent Submissions | GET /submissions/recent | ❌ Not implemented | ❌ No |
| 4. Submission Details | GET /submissions/{id} | ❌ Not implemented | ❌ No |
| 5. Attendance (Punch In) | POST /attendance/punch-in | ✅ Implemented | ✅ Yes |
| 6. Attendance (Punch Out) | POST /attendance/punch-out | ✅ Implemented | ✅ Yes |
| 7. Public Mode - GPS Verify | POST /visits/verify-gps | ✅ Implemented | ✅ Yes |
| 7. Public Mode - OCR Validate | POST /visits/validate-ocr | ✅ Implemented | ✅ Yes |
| 7. Public Mode - Submit Visit | POST /visits/submit | ✅ Implemented | ✅ Yes |
| 7. Public Mode - BI Verify | POST /visits/verify-bi | ✅ Implemented | ✅ Yes |
| 8. Private Mode - GPS Verify | POST /visits/verify-gps | ✅ Implemented | ✅ Yes |
| 8. Private Mode - Submit Visit | POST /visits/submit | ✅ Implemented | ✅ Yes |
| 8. Private Mode - BI Verify | POST /visits/verify-bi | ✅ Implemented | ✅ Yes |
| 9. Logout | POST /auth/logout | ❌ Not implemented | ❌ No |
| 10. Change Password | POST /auth/change-password | ❌ Not implemented | ❌ No |
| 11. Forgot Password | POST /auth/forgot-password | ❌ Not implemented | ❌ No |
| 12. Reset Password | POST /auth/reset-password | ❌ Not implemented | ❌ No |
| 13. Profile | GET /profile | ❌ Not implemented | ❌ No |
| 14. Analytics | GET /analytics/monthly-report | ❌ Not implemented | ❌ No |

---

## NEXT STEPS FOR API INTEGRATION

### Priority 1 (Core Flow):
1. Implement Dashboard API
2. Implement Recent Submissions API
3. Implement Submission Details API
4. Implement Logout API

### Priority 2 (User Management):
5. Implement Change Password API
6. Implement Forgot Password API
7. Implement Reset Password API
8. Implement Profile API

### Priority 3 (Analytics):
9. Implement Analytics Dashboard API

---

## PRINT STATEMENT PATTERNS

### Request Pattern:
```dart
[AUDIT] Request: {METHOD} {endpoint} at {timestamp}
```

### Response Pattern (Success):
```dart
[AUDIT] Response: {statusCode} from {endpoint} ({size} bytes)
```

### Response Pattern (Error):
```dart
[AUDIT] Response: {statusCode} from {endpoint}
❌ {errorMessage}
```

### Service-Specific Patterns:
```dart
[{ServiceName}] MOCK: {action}
  {key}: {value}
  ...
```

