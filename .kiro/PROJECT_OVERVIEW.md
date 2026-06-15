# TADA Tracking System - Complete Project Overview

## Project Summary

**TADA Tracking System** is a Flutter-based mobile application for field officer attendance and visit tracking with GPS-based distance verification and reimbursement calculation. The app tracks officer movements, validates odometer readings against GPS data, and manages multi-mode visits (private vehicle, public transport, or mixed).

**Current Status:** Frontend prototype with simulated backend (ready for real backend integration)

---

## 1. Business Domain & Purpose

### Core Business Problem
Field officers need to:
- Track their daily attendance (punch in/out)
- Record visits to locations using different transport modes
- Get reimbursed for travel expenses based on distance and mode
- Have their travel verified against GPS data to prevent fraud

### Key Stakeholders
- **Field Officers**: Use the app to track attendance and visits
- **BI Team**: Reviews submissions with exceptions for approval
- **System Administrators**: Manage officer accounts and configurations

---

## 2. Application Architecture

### Technology Stack

**Frontend (Current)**
- **Framework**: Flutter 3.10.4
- **State Management**: Riverpod 2.4.0
- **Navigation**: GoRouter 12.0.0
- **Local Storage**: Hive, SharedPreferences
- **Location Services**: Geolocator, Geocoding
- **Maps**: Flutter Map with OpenStreetMap
- **HTTP Client**: Dio 5.4.0
- **Background Services**: flutter_background_service

**Backend (To Be Implemented)**
- Currently using `PrototypeBackendService` with simulated responses
- All API endpoints are defined and ready for real implementation
- Debug logging shows exact JSON structures for backend API design

### Project Structure

```
lib/
├── config/
│   ├── routes.dart          # GoRouter configuration with auth guards
│   └── theme.dart           # App theme and colors
├── models/
│   ├── app_state.dart       # Global app state model
│   ├── visit.dart           # Visit data model
│   ├── attendance.dart      # Attendance record model
│   ├── visit_segment.dart   # Mixed mode segment model
│   ├── location_data.dart   # GPS location model
│   ├── odometer_history_entry.dart
│   └── backend/             # Backend API models
├── providers/
│   ├── app_state_provider.dart           # Global state management
│   ├── visit_route_tracker_provider.dart # GPS tracking
│   ├── destination_verification_provider.dart
│   └── backend_services_provider.dart
├── screens/
│   ├── auth/                # Login, password reset
│   ├── attendance/          # Punch in/out screens
│   ├── dashboard/           # Main dashboard
│   ├── private_visits/      # Private mode (motorbike) screens
│   ├── public_visits/       # Public mode (bus/taxi) screens
│   ├── mixed_visits/        # Mixed mode screens
│   └── submissions/         # Submission history and review
├── services/
│   ├── prototype_backend_service.dart  # Simulated backend (to be replaced)
│   ├── backend/
│   │   ├── bi_submission_service.dart  # BI system integration
│   │   ├── visit_payload_builder.dart  # API payload construction
│   │   └── http_client_service.dart    # HTTP client wrapper
│   ├── location/
│   │   ├── location_service.dart       # GPS location handling
│   │   └── background_location_service.dart
│   └── core/
│       ├── notification_service.dart   # Toast notifications
│       └── local_database_service.dart # Hive database
├── widgets/
│   ├── visit_map_widget.dart           # Map display with polylines
│   ├── location_search_field.dart      # Location autocomplete
│   └── visit_stats_card.dart           # Statistics display
└── utils/
    ├── debug_logger.dart               # JSON logging for API design
    ├── time_formatter.dart
    └── app_utils.dart
```

---

## 3. Core Features & User Flows

### 3.1 Authentication & Attendance

**Login Flow**
1. Officer enters ID and password
2. App validates credentials (currently simulated)
3. Session token stored locally
4. Navigate to dashboard

**Punch In/Out Flow**
1. Officer punches in at start of day (captures GPS + photo)
2. System records timestamp and location
3. Officer can start visits after punching in
4. Punch out at end of day (auto-logout)

**API Endpoints (To Implement)**
```
POST /auth/login
POST /attendance/punch-in
POST /attendance/punch-out
```

### 3.2 Visit Tracking - Three Modes

#### A. Private Mode (Motorbike/Personal Vehicle)
**Flow:**
1. Officer starts visit, enters starting odometer reading
2. GPS tracking begins (background service)
3. Officer travels to destination
4. Officer ends visit, enters ending odometer reading
5. System validates: `|odometer_distance - gps_distance| / odometer_distance <= 15%`
6. If variance > 15%, creates exception for BI review
7. Reimbursement: `distance × ₹5.0/km`

**Key Validations:**
- Ending odometer must be > starting odometer
- Variance between odometer and GPS must be ≤ 15%
- Minimum visit duration: 30 seconds

#### B. Public Mode (Bus/Taxi/Public Transport)
**Flow:**
1. Officer starts visit (no odometer needed)
2. GPS tracking begins
3. Officer travels using public transport
4. Officer ends visit, enters travel cost and uploads receipt
5. System calculates GPS distance
6. Reimbursement: `actual_cost` (as per receipt)

**Key Validations:**
- Receipt photo required
- Travel cost must be reasonable
- GPS distance tracked for verification

#### C. Mixed Mode (Combination)
**Flow:**
1. Officer starts in one mode (e.g., PRIVATE)
2. Can switch between PRIVATE ↔ PUBLIC multiple times
3. Each mode switch records:
   - GPS coordinates at switch point
   - Odometer reading (if switching to/from private)
   - Timestamp
4. System tracks separate distances for each segment
5. Odometer validation: compares only against PRIVATE segments
6. Reimbursement: `(private_distance × ₹5.0) + (public_distance × ₹1.0)`

**Critical Logic:**
- **Odometer only tracks PRIVATE segments** (motorbike)
- **Public segments don't affect odometer**
- Variance calculation: `|private_odometer_distance - private_gps_distance| / private_odometer_distance`

**Example:**
```
Start: 4523.12 km (PRIVATE)
Travel 1.33 km → Odometer: 4524.45 km
Switch to PUBLIC (odometer stays 4524.45 km)
Travel 0.66 km in public
Switch back to PRIVATE
Expected odometer: 4524.45 km ✓ (not 4525.11 km)
```

### 3.3 GPS Tracking & Validation

**Background Location Service**
- Collects GPS points every 10 seconds during active visit
- Uses Kalman filter for smoothing
- Filters out noise (< 5m movement)
- Calculates total distance using Haversine formula

**Destination Verification**
- Officer sets destination at visit start
- System monitors distance to destination
- Alerts when within 500m of destination
- Marks as "REACHED" when arrived

**GPS Data Structure**
```dart
{
  "latitude": 23.7383983,
  "longitude": 90.378195,
  "timestamp": "2026-05-10T12:04:05.554718",
  "accuracy": 5.0,
  "altitude": 0.0,
  "speed": 0.0,
  "heading": 0.0
}
```

### 3.4 Submission & BI Review

**Submission Flow**
1. Officer completes visit
2. System validates all data
3. Creates submission payload with:
   - Visit metadata (times, distances, mode)
   - GPS trail (all location points)
   - Odometer readings (for private/mixed)
   - Photos (receipts, odometer)
   - Calculated reimbursement
4. Submits to BI system
5. If variance > 15% or other issues, creates exception

**Exception Handling**
- System automatically flags submissions with:
  - Variance > 15%
  - Unusually short visits (< 30 seconds)
  - Missing required data
- BI team reviews exceptions
- Can approve, reject, or request clarification

**API Endpoints (To Implement)**
```
POST /visits/submit
POST /visits/{id}/verify-geo
GET /submissions/history
GET /submissions/{id}/status
```

---

## 4. Data Models

### 4.1 Core Models

**Visit Model**
```dart
class Visit {
  String id;                    // UUID
  String officerId;
  VisitType visitType;          // public, private, mixed
  VisitStatus status;           // active, completed, submitted, etc.
  DateTime startTime;
  DateTime? endTime;
  LocationData? startLocation;
  LocationData? endLocation;
  List<VisitSegment> segments;  // For mixed mode
  double? totalGpsDistance;
  double? totalOdometerDistance;
  double? totalPublicTransportCost;
  double? variancePercentage;
  bool isVarianceAcceptable;
  double? reimbursementAmount;
  String? exceptionReason;
}
```

**VisitSegment Model** (for Mixed Mode)
```dart
class VisitSegment {
  String id;
  VisitType segmentType;        // public or private
  DateTime startTime;
  DateTime endTime;
  double? gpsDistance;
  double? odometerDistance;
  double? startOdometer;
  double? endOdometer;
  bool isActive;
  bool isVerified;
}
```

**OdometerHistoryEntry Model**
```dart
class OdometerHistoryEntry {
  double odometer;              // Reading in km
  DateTime timestamp;
  String mode;                  // "PRIVATE" or "PUBLIC"
  String eventType;             // "START", "SWITCH_TO_PUBLIC", "SWITCH_TO_PRIVATE", "END"
}
```

### 4.2 Backend API Models

**Visit Submission Payload**
```json
{
  "visitId": "uuid",
  "officerId": "12",
  "visitType": "mixed",
  "startTime": "2026-05-10T15:55:00Z",
  "endTime": "2026-05-10T16:00:00Z",
  "startOdometer": 4523.12,
  "endOdometer": 4524.62,
  "gpsDistance": 1.99,
  "privateGpsDistance": 1.33,
  "publicGpsDistance": 0.66,
  "odometerDistance": 1.50,
  "variance": 0.0,
  "gpsTrail": [
    {
      "latitude": 23.7383983,
      "longitude": 90.378195,
      "timestamp": "2026-05-10T15:55:05Z",
      "accuracy": 5.0
    }
  ],
  "odometerHistory": [
    {
      "odometer": 4523.12,
      "timestamp": "2026-05-10T15:55:00Z",
      "mode": "PRIVATE",
      "eventType": "START"
    },
    {
      "odometer": 4524.45,
      "timestamp": "2026-05-10T15:56:30Z",
      "mode": "PRIVATE",
      "eventType": "SWITCH_TO_PUBLIC"
    },
    {
      "odometer": 4524.45,
      "timestamp": "2026-05-10T15:58:30Z",
      "mode": "PRIVATE",
      "eventType": "SWITCH_TO_PRIVATE"
    },
    {
      "odometer": 4524.62,
      "timestamp": "2026-05-10T16:00:00Z",
      "mode": "PRIVATE",
      "eventType": "END"
    }
  ],
  "segments": [
    {
      "segmentType": "private",
      "startTime": "2026-05-10T15:55:00Z",
      "endTime": "2026-05-10T15:56:30Z",
      "gpsDistance": 1.33,
      "odometerDistance": 1.33
    },
    {
      "segmentType": "public",
      "startTime": "2026-05-10T15:56:30Z",
      "endTime": "2026-05-10T15:58:30Z",
      "gpsDistance": 0.66
    }
  ],
  "photoPaths": ["/path/to/odometer.jpg"],
  "deviceId": "BP41.250916.009.A1",
  "appVersion": "1.0.0"
}
```

---

## 5. Backend Requirements

### 5.1 Database Schema (Recommended)

**Tables Needed:**

**users**
```sql
CREATE TABLE users (
  id VARCHAR(50) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE,
  phone VARCHAR(20),
  role VARCHAR(50) DEFAULT 'Field Officer',
  branch VARCHAR(255),
  password_hash VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  is_active BOOLEAN DEFAULT TRUE
);
```

**attendance**
```sql
CREATE TABLE attendance (
  id VARCHAR(100) PRIMARY KEY,
  officer_id VARCHAR(50) REFERENCES users(id),
  punch_in_time TIMESTAMP NOT NULL,
  punch_out_time TIMESTAMP,
  punch_in_location JSONB,
  punch_out_location JSONB,
  punch_in_photo_path VARCHAR(500),
  punch_out_photo_path VARCHAR(500),
  work_duration_seconds INTEGER,
  device_id VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

**visits**
```sql
CREATE TABLE visits (
  id VARCHAR(100) PRIMARY KEY,
  officer_id VARCHAR(50) REFERENCES users(id),
  visit_type VARCHAR(20) NOT NULL, -- 'public', 'private', 'mixed'
  status VARCHAR(50) DEFAULT 'submitted',
  start_time TIMESTAMP NOT NULL,
  end_time TIMESTAMP NOT NULL,
  start_odometer DECIMAL(10,2),
  end_odometer DECIMAL(10,2),
  gps_distance DECIMAL(10,2) NOT NULL,
  private_gps_distance DECIMAL(10,2),
  public_gps_distance DECIMAL(10,2),
  odometer_distance DECIMAL(10,2),
  variance_percentage DECIMAL(5,2),
  is_variance_acceptable BOOLEAN DEFAULT TRUE,
  reimbursement_amount DECIMAL(10,2),
  exception_reason TEXT,
  device_id VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

**gps_trails**
```sql
CREATE TABLE gps_trails (
  id SERIAL PRIMARY KEY,
  visit_id VARCHAR(100) REFERENCES visits(id),
  latitude DECIMAL(10,7) NOT NULL,
  longitude DECIMAL(10,7) NOT NULL,
  timestamp TIMESTAMP NOT NULL,
  accuracy DECIMAL(5,1),
  altitude DECIMAL(8,2),
  speed DECIMAL(5,2),
  heading DECIMAL(5,2),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_gps_trails_visit_id ON gps_trails(visit_id);
```

**visit_segments** (for mixed mode)
```sql
CREATE TABLE visit_segments (
  id VARCHAR(100) PRIMARY KEY,
  visit_id VARCHAR(100) REFERENCES visits(id),
  segment_type VARCHAR(20) NOT NULL, -- 'public' or 'private'
  start_time TIMESTAMP NOT NULL,
  end_time TIMESTAMP NOT NULL,
  gps_distance DECIMAL(10,2),
  odometer_distance DECIMAL(10,2),
  start_odometer DECIMAL(10,2),
  end_odometer DECIMAL(10,2),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_visit_segments_visit_id ON visit_segments(visit_id);
```

**odometer_history**
```sql
CREATE TABLE odometer_history (
  id SERIAL PRIMARY KEY,
  visit_id VARCHAR(100) REFERENCES visits(id),
  odometer DECIMAL(10,2) NOT NULL,
  timestamp TIMESTAMP NOT NULL,
  mode VARCHAR(20) NOT NULL, -- 'PRIVATE' or 'PUBLIC'
  event_type VARCHAR(50) NOT NULL, -- 'START', 'SWITCH_TO_PUBLIC', 'SWITCH_TO_PRIVATE', 'END'
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_odometer_history_visit_id ON odometer_history(visit_id);
```

**exceptions**
```sql
CREATE TABLE exceptions (
  id VARCHAR(100) PRIMARY KEY,
  visit_id VARCHAR(100) REFERENCES visits(id),
  exception_type VARCHAR(100) NOT NULL,
  description TEXT,
  status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'approved', 'rejected'
  reviewed_by VARCHAR(50) REFERENCES users(id),
  reviewed_at TIMESTAMP,
  review_notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

**sessions**
```sql
CREATE TABLE sessions (
  id VARCHAR(100) PRIMARY KEY,
  user_id VARCHAR(50) REFERENCES users(id),
  session_token VARCHAR(255) UNIQUE NOT NULL,
  device_id VARCHAR(100),
  expires_at TIMESTAMP NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  is_active BOOLEAN DEFAULT TRUE
);
```

### 5.2 API Endpoints to Implement

**Authentication**
```
POST   /api/auth/login
POST   /api/auth/logout
POST   /api/auth/refresh-token
POST   /api/auth/forgot-password
POST   /api/auth/reset-password
```

**Attendance**
```
POST   /api/attendance/punch-in
POST   /api/attendance/punch-out
GET    /api/attendance/history?officer_id={id}&date={date}
GET    /api/attendance/status?officer_id={id}
```

**Visits**
```
POST   /api/visits/submit
GET    /api/visits/{id}
GET    /api/visits/history?officer_id={id}&from={date}&to={date}
POST   /api/visits/{id}/verify-geo
GET    /api/visits/{id}/gps-trail
```

**Submissions**
```
GET    /api/submissions/history?officer_id={id}
GET    /api/submissions/{id}
GET    /api/submissions/{id}/status
PUT    /api/submissions/{id}/review (BI team only)
```

**Exceptions**
```
GET    /api/exceptions?status={status}
GET    /api/exceptions/{id}
PUT    /api/exceptions/{id}/approve (BI team only)
PUT    /api/exceptions/{id}/reject (BI team only)
```

**File Upload**
```
POST   /api/files/upload (for photos, receipts)
GET    /api/files/{id}
```

### 5.3 Business Logic to Implement

**Variance Calculation**
```python
def calculate_variance(odometer_distance, gps_distance):
    if odometer_distance == 0:
        return 0
    variance = abs(gps_distance - odometer_distance) / odometer_distance * 100
    return variance

def is_variance_acceptable(variance):
    return variance <= 15.0
```

**Reimbursement Calculation**
```python
PRIVATE_RATE = 5.0  # ₹5.0 per km
PUBLIC_RATE = 1.0   # ₹1.0 per km

def calculate_reimbursement(visit):
    if visit.visit_type == 'private':
        return visit.odometer_distance * PRIVATE_RATE
    elif visit.visit_type == 'public':
        return visit.total_public_transport_cost  # Actual cost from receipt
    elif visit.visit_type == 'mixed':
        private_amount = visit.private_gps_distance * PRIVATE_RATE
        public_amount = visit.public_gps_distance * PUBLIC_RATE
        return private_amount + public_amount
```

**Exception Detection**
```python
def detect_exceptions(visit):
    exceptions = []
    
    # Variance exception
    if visit.variance_percentage > 15.0:
        exceptions.append({
            'type': 'HIGH_VARIANCE',
            'description': f'Variance {visit.variance_percentage}% exceeds 15% threshold'
        })
    
    # Short visit exception
    duration = (visit.end_time - visit.start_time).total_seconds()
    if duration < 30:
        exceptions.append({
            'type': 'SHORT_VISIT',
            'description': f'Visit duration {duration}s is less than 30s minimum'
        })
    
    # Missing data
    if visit.visit_type in ['private', 'mixed'] and not visit.odometer_distance:
        exceptions.append({
            'type': 'MISSING_ODOMETER',
            'description': 'Odometer reading missing for private/mixed visit'
        })
    
    return exceptions
```

---

## 6. Current Implementation Status

### ✅ Completed Features
- Authentication flow (simulated)
- Attendance punch in/out
- All three visit modes (private, public, mixed)
- GPS tracking with background service
- Kalman filter for GPS smoothing
- Destination verification
- Odometer validation
- Variance calculation (fixed for mixed mode)
- Mode switching in mixed mode
- Odometer history tracking
- Visit submission flow
- BI submission service
- Exception handling
- Submission history display
- Debug logging for API design

### 🔄 In Progress
- Responsive typography system (spec created)

### ⏳ Pending (Backend Integration)
- Real authentication API
- Real attendance API
- Real visit submission API
- File upload for photos/receipts
- BI review dashboard
- Admin panel
- Real-time sync
- Offline mode with queue

---

## 7. Known Issues & Recent Fixes

### Recently Fixed
1. **Mixed Mode Variance Calculation** - Was using total GPS distance instead of private GPS distance only
2. **Mixed Mode Odometer Validation** - Was comparing against total GPS instead of private GPS
3. **Ending Odometer Validation** - Was rejecting equal values when switching from private to public
4. **Short Visit Exception** - Threshold changed from 5 minutes to 30 seconds

### Current Issues
- Text styles are hardcoded throughout the app (being addressed with typography system)
- No real backend integration yet
- No offline mode
- No data sync mechanism

---

## 8. Development Guidelines

### Code Organization
- Use Riverpod for state management
- Follow feature-based folder structure
- Keep business logic in services
- Use models for data structures
- Implement proper error handling

### API Integration Pattern
```dart
// Current (Prototype)
final result = await PrototypeBackendService.instance.login(...);

// Future (Real Backend)
final result = await BackendService.instance.login(...);
// Implementation in lib/services/backend/http_client_service.dart
```

### Debug Logging
All API calls are logged with `DebugLogger` showing exact JSON structures:
```dart
DebugLogger.logJsonRequest('POST /visits/submit', payload);
DebugLogger.logJsonResponse('POST /visits/submit', response);
```

Check console logs to see exact API structures needed for backend.

---

## 9. Testing Strategy

### Unit Tests
- Model serialization/deserialization
- Business logic (variance, reimbursement)
- Utility functions

### Integration Tests
- API client
- Database operations
- State management

### Widget Tests
- Screen rendering
- User interactions
- Navigation flows

### E2E Tests
- Complete user journeys
- Multi-mode visit flows
- Submission and review process

---

## 10. Deployment Considerations

### Mobile App
- Android: Minimum SDK 21 (Android 5.0)
- iOS: Minimum iOS 12.0
- Permissions needed: Location (always), Camera, Storage

### Backend
- RESTful API with JSON
- PostgreSQL or MySQL database
- File storage for photos (S3, Cloud Storage)
- Authentication with JWT tokens
- Rate limiting and security

### Infrastructure
- API server (Node.js, Python, Go, etc.)
- Database server
- File storage service
- Background job processor (for GPS analysis)
- Monitoring and logging

---

## 11. Future Enhancements

### Phase 1 (Backend Integration)
- Implement all API endpoints
- Real authentication
- File upload service
- Database setup

### Phase 2 (Advanced Features)
- Offline mode with sync queue
- Real-time location sharing
- Push notifications
- Advanced analytics dashboard

### Phase 3 (Optimization)
- Performance optimization
- Battery optimization
- Network optimization
- Caching strategies

### Phase 4 (Enterprise Features)
- Multi-tenant support
- Role-based access control
- Advanced reporting
- Integration with payroll systems

---

## 12. Contact & Support

**Project Type:** Field Officer Tracking & Reimbursement System  
**Technology:** Flutter (Mobile) + Backend (To Be Implemented)  
**Current Phase:** Frontend Complete, Backend Integration Pending  

**Key Files for Backend Developers:**
- `.kiro/DEBUG_LOGGING_IMPLEMENTATION_COMPLETE.md` - API structures
- `.kiro/API_RESPONSE_VERIFICATION_GUIDE.md` - API response formats
- `lib/services/prototype_backend_service.dart` - API endpoint signatures
- `lib/models/backend/` - Backend data models

---

## Appendix: Quick Start for AI Tools

**To understand this project, focus on:**

1. **Core Concept**: Field officer tracking with GPS validation and reimbursement
2. **Three Visit Modes**: Private (motorbike), Public (bus/taxi), Mixed (combination)
3. **Key Validation**: Odometer vs GPS distance variance must be ≤ 15%
4. **Critical Logic**: In mixed mode, odometer only tracks private segments
5. **Backend Status**: Currently simulated, all endpoints defined and ready
6. **Data Flow**: App → GPS Tracking → Validation → Submission → BI Review → Approval

**Most Important Files:**
- `lib/models/visit.dart` - Core data model
- `lib/services/prototype_backend_service.dart` - API signatures
- `lib/screens/mixed_visits/mixed_mode_active_screen.dart` - Complex logic example
- `.kiro/specs/` - Feature specifications

**Debug Logs Show Exact API Structures** - Run the app and check console for JSON payloads!
