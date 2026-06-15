# TADA Tracking System - Complete AI-Ready Documentation

**Version:** 1.0.0  
**Last Updated:** June 15, 2026  
**Framework:** Flutter 3.10.4  
**Purpose:** Comprehensive project documentation for AI tools and developers

---

## 📋 Table of Contents

1. [Executive Summary](#executive-summary)
2. [Project Architecture](#project-architecture)
3. [Technology Stack](#technology-stack)
4. [Directory Structure](#directory-structure)
5. [Core Features & User Flows](#core-features--user-flows)
6. [Data Models & Schemas](#data-models--schemas)
7. [State Management](#state-management)
8. [Backend Integration](#backend-integration)
9. [GPS & Location Services](#gps--location-services)
10. [UI/UX Components](#uiux-components)
11. [Business Logic & Calculations](#business-logic--calculations)
12. [Testing & Quality](#testing--quality)
13. [Deployment Guide](#deployment-guide)
14. [API Reference](#api-reference)
15. [Code Examples](#code-examples)
16. [Troubleshooting](#troubleshooting)

---

## 📊 Executive Summary

### Project Overview

**TADA Tracking System** is a sophisticated Flutter mobile application designed for field officers to track attendance, visits, and travel reimbursements with GPS-based distance verification. The system prevents fraud through odometer-GPS variance checking and supports three distinct travel modes.

### Business Context

- **Industry:** Field Operations Management & Reimbursement
- **Target Users:** Field Officers, BI Review Teams, System Administrators
- **Key Problem:** Travel fraud prevention and accurate reimbursement calculation
- **Solution:** GPS-validated odometer readings with 15% variance tolerance

### Current Status

✅ **Frontend:** 100% Complete (Production-ready UI/UX)  
🔄 **Backend:** Prototype with simulated responses (Integration-ready)  
📋 **Specs:** Multiple feature specifications documented  
🧪 **Testing:** Unit tests for core services


### Key Metrics

- **Total Files:** 150+ Dart files
- **Lines of Code:** ~25,000+ LOC
- **Screens:** 40+ screens
- **Models:** 30+ data models
- **Services:** 25+ service classes
- **Providers:** 9 Riverpod providers
- **Dependencies:** 30+ packages

---

## 🏗️ Project Architecture

### Architectural Pattern

The application follows a **Clean Architecture** approach with clear separation of concerns:

```
┌─────────────────────────────────────────┐
│         Presentation Layer              │
│  (Screens, Widgets, UI Components)      │
└─────────────┬───────────────────────────┘
              │
┌─────────────▼───────────────────────────┐
│       State Management Layer            │
│    (Riverpod Providers, Notifiers)      │
└─────────────┬───────────────────────────┘
              │
┌─────────────▼───────────────────────────┐
│         Business Logic Layer            │
│        (Services, Utilities)            │
└─────────────┬───────────────────────────┘
              │
┌─────────────▼───────────────────────────┐
│           Data Layer                    │
│  (Models, Local Storage, API Client)    │
└─────────────────────────────────────────┘
```

### Design Patterns Used

1. **Provider Pattern** - Riverpod for state management
2. **Repository Pattern** - Service layer abstraction
3. **Factory Pattern** - Model creation and serialization
4. **Observer Pattern** - State notifications and updates
5. **Strategy Pattern** - Different visit mode strategies
6. **Builder Pattern** - API payload construction


---

## 💻 Technology Stack

### Core Framework

**Flutter 3.10.4**
- **Language:** Dart
- **Platform:** Cross-platform (Android/iOS)
- **Build System:** Gradle (Android), CocoaPods (iOS)

### State Management

```yaml
riverpod: ^2.4.0
flutter_riverpod: ^2.4.0
```

**Why Riverpod:**
- Compile-time safety
- No BuildContext dependency
- Easy testing
- Auto-dispose providers
- Reactive programming

### Navigation

```yaml
go_router: ^12.0.0
```

**Features:**
- Declarative routing
- Deep linking support
- Auth guards
- Nested navigation
- Route parameters

### Location & Maps

```yaml
geolocator: ^10.1.0        # GPS location tracking
geocoding: ^2.1.0          # Reverse geocoding
flutter_map: ^8.3.0        # OpenStreetMap rendering
latlong2: ^0.9.1           # Lat/Long calculations
```

### Local Storage

```yaml
hive_flutter: ^1.1.0       # NoSQL database
hive: ^2.2.0              # Core Hive
shared_preferences: ^2.2.0 # Key-value storage
```

### HTTP & Networking

```yaml
dio: ^5.4.0               # HTTP client
http: ^1.6.0              # Standard HTTP
connectivity_plus: ^5.0.0 # Network connectivity
```


### Background Services

```yaml
flutter_background_service: ^5.0.0
flutter_local_notifications: ^17.0.0
```

**Purpose:**
- GPS tracking during active visits
- Location point collection (every 10 seconds)
- Background distance calculation
- Survives app termination

### UI & Animations

```yaml
google_fonts: ^6.1.0      # Poppins font family
flutter_animate: ^4.2.0   # Smooth animations
animate_do: ^3.1.2        # Pre-built animations
```

### Firebase Integration

```yaml
firebase_core: ^2.24.0
firebase_messaging: ^14.6.0
```

**Usage:**
- Push notifications
- Bill status updates
- Remote configuration

### File Handling

```yaml
image_picker: ^1.0.0      # Camera & gallery
camera: ^0.10.0           # Direct camera access
pdf: ^3.11.1              # PDF generation
share_plus: ^7.2.0        # File sharing
open_file: ^3.3.2         # File viewer
```

### Utilities

```yaml
uuid: ^4.0.0              # Unique ID generation
intl: ^0.19.0             # Internationalization
permission_handler: ^11.0.0 # Runtime permissions
device_info_plus: ^10.1.0  # Device identification
fluttertoast: ^8.2.0      # Toast notifications
url_launcher: ^6.3.2      # External URLs
polyline_do: ^0.1.0       # Polyline encoding
```


---

## 📁 Directory Structure

### High-Level Organization

```
tada_tracking_system/
├── android/                    # Android platform code
├── ios/                        # iOS platform code
├── lib/                        # Flutter application code
│   ├── config/                 # App configuration
│   ├── models/                 # Data models
│   ├── providers/              # Riverpod providers
│   ├── screens/                # UI screens
│   ├── services/               # Business logic
│   ├── utils/                  # Utility functions
│   ├── widgets/                # Reusable widgets
│   ├── app.dart                # App root widget
│   └── main.dart               # Entry point
├── test/                       # Unit & widget tests
├── assets/                     # Static assets
├── .kiro/                      # Kiro AI documentation
│   ├── specs/                  # Feature specifications
│   └── *.md                    # Various documentation
├── pubspec.yaml                # Dependencies
└── analysis_options.yaml       # Linter rules
```

### Detailed lib/ Structure

```
lib/
├── config/
│   ├── app_config.dart         # App constants & config
│   ├── responsive_scaler.dart  # Responsive sizing
│   ├── routes.dart             # GoRouter configuration
│   ├── theme.dart              # Material theme
│   └── typography.dart         # Text styles
│
├── models/
│   ├── backend/                # Backend API models
│   │   ├── bi_verification_models.dart
│   │   ├── gps_verification_models.dart
│   │   └── visit_submission_models.dart
│   ├── app_state.dart          # Global app state
│   ├── visit.dart              # Visit data model
│   ├── attendance.dart         # Attendance record
│   ├── bill.dart               # Reimbursement bill
│   ├── visit_segment.dart      # Mixed mode segment
│   ├── location_data.dart      # GPS location point
│   ├── odometer_reading.dart   # Odometer reading
│   └── ...                     # 20+ additional models
│
├── providers/
│   ├── app_state_provider.dart           # Global state
│   ├── visit_route_tracker_provider.dart # GPS tracking
│   ├── destination_verification_provider.dart
│   ├── backend_services_provider.dart    # API services
│   ├── attendance_provider.dart          # Attendance mgmt
│   ├── bill_provider.dart                # Bill management
│   ├── submission_provider.dart          # Visit submission
│   ├── location_tracking_provider.dart   # Location tracking
│   └── fcm_provider.dart                 # Push notifications
│
├── screens/                     # UI Screens (40+)
│   ├── auth/                   # Authentication screens
│   │   ├── login_screen.dart
│   │   ├── forgot_password_screen.dart
│   │   ├── reset_password_screen.dart
│   │   ├── change_password_screen.dart
│   │   └── splash_screen.dart
│   │
│   ├── attendance/             # Attendance screens
│   │   ├── attendance_screen.dart
│   │   ├── odometer_image_capture_screen.dart
│   │   ├── visit_end_map_summary_screen.dart
│   │   └── history/
│   │       └── attendance_history_screen.dart
│   │
│   ├── dashboard/              # Dashboard screens
│   │   ├── dashboard_screen.dart
│   │   ├── profile_screen.dart
│   │   └── analytics_dashboard_screen.dart
│   │
│   ├── private_visits/         # Private mode screens (7 screens)
│   │   ├── private_mode_start_screen.dart
│   │   ├── private_visit_active_screen.dart
│   │   ├── private_visit_end_screen.dart
│   │   ├── private_visit_verification_screen.dart
│   │   ├── private_visit_summary_screen.dart
│   │   ├── live_map_private_screen.dart
│   │   └── switch_to_private_screen.dart
│   │
│   ├── public_visits/          # Public mode screens (5 screens)
│   │   ├── public_visit_active_screen.dart
│   │   ├── public_visit_end_screen.dart
│   │   ├── public_visit_summary_screen.dart
│   │   ├── live_map_public_screen.dart
│   │   └── switch_to_public_screen.dart
│   │
│   ├── mixed_visits/           # Mixed mode screens (8 screens)
│   │   ├── mixed_mode_start_screen.dart
│   │   ├── mixed_mode_active_screen.dart
│   │   ├── mixed_mode_end_screen.dart
│   │   ├── mixed_mode_segment_summary_screen.dart
│   │   ├── mixed_mode_verification_screen.dart
│   │   ├── mixed_mode_final_summary_screen.dart
│   │   └── live_map_mixed_screen.dart
│   │
│   ├── bills/                  # Bill management screens
│   │   ├── pending_bills_screen.dart
│   │   ├── completed_bills_screen.dart
│   │   ├── bill_history_screen.dart
│   │   ├── bill_detail_screen.dart
│   │   └── bill_list_body.dart
│   │
│   ├── submissions/            # Submission screens
│   │   ├── submission_confirmation_screen.dart
│   │   ├── submission_status_screen.dart
│   │   └── submission_history_screen.dart
│   │
│   ├── confirmations/          # Confirmation dialogs
│   │   ├── punch_in_confirmation_screen.dart
│   │   └── punch_out_confirmation_screen.dart
│   │
│   ├── visits/                 # Generic visit screens
│   │   ├── active_visit_screen.dart
│   │   ├── visit_mode_selection_screen.dart
│   │   └── visit_summary_screen.dart
│   │
│   └── location/
│       └── location_picker_screen.dart
```


### Services Directory

```
lib/services/
├── backend/                              # Backend integration
│   ├── bi_submission_service.dart        # BI system API
│   ├── bi_verification_service.dart      # GPS/BI verification
│   ├── gps_verification_service.dart     # GPS validation
│   ├── http_client_service.dart          # HTTP wrapper
│   ├── visit_payload_builder.dart        # API payload builder
│   ├── visit_persistence_service.dart    # Visit storage
│   ├── prototype_backend_service.dart    # Simulated backend
│   ├── configuration_manager.dart        # Config management
│   ├── error_handler_service.dart        # Error handling
│   ├── audit_logger.dart                 # Audit logging
│   ├── retry_manager.dart                # Request retry logic
│   └── gps_response_parser.dart          # GPS response parsing
│
├── location/                             # Location services
│   ├── location_service.dart             # GPS location
│   ├── background_location_service.dart  # Background tracking
│   └── nominatim_service.dart            # Reverse geocoding
│
├── routing/
│   └── osrm_service.dart                 # Route calculation
│
├── core/                                 # Core services
│   ├── local_database_service.dart       # Hive database
│   ├── notification_service.dart         # Local notifications
│   ├── camera_service.dart               # Camera handling
│   └── session_manager.dart              # Session management
│
├── session/                              # Session lifecycle
│   ├── session_state_manager.dart        # State persistence
│   ├── auto_resume_manager.dart          # Auto-resume logic
│   ├── service_lifecycle_controller.dart # Service control
│   ├── graceful_shutdown_handler.dart    # Cleanup
│   └── error_recovery_mechanism.dart     # Error recovery
│
├── visits/                               # Visit operations
│   ├── submission_service.dart           # Visit submission
│   ├── reimbursement_service.dart        # Reimbursement calc
│   └── exception_service.dart            # Exception handling
│
├── analytics/
│   └── analytics_service.dart            # Analytics tracking
│
├── bill_service.dart                     # Bill management
├── bill_cache_service.dart               # Bill caching
├── bill_sync_service.dart                # Bill synchronization
├── bill_validator.dart                   # Bill validation
├── bill_export_service.dart              # Export bills
├── bill_bulk_export_service.dart         # Bulk export
├── bill_notification_handler.dart        # Bill notifications
├── submission_bill_mapper.dart           # Bill mapping
├── fcm_service.dart                      # Firebase messaging
├── prototype_backend_service.dart        # Prototype backend
└── prototype_bill_bridge.dart            # Bill bridge
```


### Widgets Directory

```
lib/widgets/
├── visit_map_widget.dart                # Interactive map with polylines
├── location_search_field.dart           # Location autocomplete
├── visit_stats_card.dart                # Statistics display
├── visit_timer_display.dart             # Active visit timer
├── visit_pulse_indicator.dart           # GPS tracking indicator
├── visit_error_display.dart             # Error messages
├── reimbursement_breakdown_card.dart    # Cost breakdown
├── status_timeline_widget.dart          # Status timeline
├── summary_row_widget.dart              # Summary data row
├── amount_row_widget.dart               # Amount display
├── public_cost_entry_widget.dart        # Public cost input
├── app_button.dart                      # Custom button
├── app_card.dart                        # Custom card
├── app_text_input.dart                  # Text input
├── app_password_input.dart              # Password input
├── app_ui_components.dart               # UI components
├── mobile_layout.dart                   # Mobile layout wrapper
├── bill_card_widget.dart                # Bill card display
├── bill_sheet_ui.dart                   # Bill bottom sheet
├── bill_filter_bottom_sheet.dart        # Filter UI
├── bill_sort_bottom_sheet.dart          # Sort UI
├── bill_bulk_export_bottom_sheet.dart   # Export UI
├── bill_image_viewer.dart               # Image viewer
├── bill_exception_section.dart          # Exception display
├── dashboard_bill_summary_widget.dart   # Dashboard summary
├── private_bill_detail_section.dart     # Private bill details
├── public_bill_detail_section.dart      # Public bill details
└── mixed_bill_detail_section.dart       # Mixed bill details
```

### Utils Directory

```
lib/utils/
├── app_utils.dart                       # General utilities
├── debug_logger.dart                    # JSON logging
├── time_formatter.dart                  # Time formatting
├── attendance_formatter.dart            # Attendance formatting
└── bill_ui_status.dart                  # Bill status mapping
```


---

## 🎯 Core Features & User Flows

### 1. Authentication Flow

**Screens:** `LoginScreen`, `ForgotPasswordScreen`, `ResetPasswordScreen`

```mermaid
graph LR
    A[Launch App] --> B[Splash Screen]
    B --> C{Logged In?}
    C -->|Yes| D[Dashboard]
    C -->|No| E[Login Screen]
    E --> F{Valid Credentials?}
    F -->|Yes| D
    F -->|No| E
    E --> G[Forgot Password]
    G --> H[Reset Password]
    H --> E
```

**Key Features:**
- Phone number-based authentication
- OTP verification
- Password reset via OTP
- Session persistence
- Auto-login on app restart

**State Management:**
```dart
// AppState tracks authentication
class AppState {
  final bool isLoggedIn;
  final String? sessionId;
  final User? currentUser;
  // ...
}
```


### 2. Attendance Management

**Screens:** `AttendanceScreen`, `PunchInConfirmationScreen`, `PunchOutConfirmationScreen`

**Punch In Flow:**
```
1. Officer navigates to Attendance
2. System captures current GPS location
3. Officer takes selfie/photo
4. System records:
   - Timestamp
   - GPS coordinates
   - Photo path
   - Device ID
5. Punch-in confirmed
6. Officer can now start visits
```

**Punch Out Flow:**
```
1. Officer ends day by punching out
2. System ensures no active visits
3. Captures GPS + photo
4. Calculates total work duration
5. Submits attendance record
6. Auto-logout after punch-out
```

**Data Model:**
```dart
class Attendance {
  final String id;
  final String officerId;
  final DateTime punchInTime;
  final DateTime? punchOutTime;
  final LocationData punchInLocation;
  final LocationData? punchOutLocation;
  final String? punchInPhotoPath;
  final String? punchOutPhotoPath;
  final Duration? workDuration;
}
```

### 3. Visit Tracking - Three Modes

#### Mode 1: Private Mode (Motorbike/Personal Vehicle)

**Screens:**
- `PrivateModeStartScreen`
- `PrivateVisitActiveScreen`
- `PrivateVisitEndScreen`
- `PrivateVisitVerificationScreen`
- `PrivateVisitSummaryScreen`

**Complete Flow:**
```
START
  │
  ├─> Officer enters starting odometer (e.g., 4523.12 km)
  ├─> Takes photo of odometer
  ├─> Sets destination (optional)
  ├─> Starts visit
  │
ACTIVE TRACKING (PrivateVisitActiveScreen)
  │
  ├─> GPS tracking begins (background service)
  ├─> Location points collected every 10 seconds
  ├─> Live distance calculation
  ├─> Live map view available
  ├─> Destination proximity alerts
  │
END
  │
  ├─> Officer ends visit
  ├─> Enters ending odometer (e.g., 4529.25 km)
  ├─> Takes photo of odometer
  │
VERIFICATION
  │
  ├─> System calculates:
  │   • Odometer Distance = 6.13 km
  │   • GPS Distance = 6.45 km
  │   • Variance = |6.45 - 6.13| / 6.13 × 100 = 5.22%
  │
  ├─> Variance Check:
  │   • If ≤ 15%: APPROVED ✓
  │   • If > 15%: EXCEPTION (BI Review Required)
  │
SUMMARY & SUBMISSION
  │
  ├─> Display visit summary
  ├─> Reimbursement = Odometer Distance × ₹5.0/km
  ├─> Submit to BI system
  │
DONE
```

**Key Business Rules:**
- Ending odometer must be ≥ starting odometer
- Variance tolerance: 15%
- Minimum visit duration: 30 seconds
- Reimbursement rate: ₹5.0 per km


#### Mode 2: Public Mode (Bus/Taxi/Public Transport)

**Screens:**
- `PublicVisitActiveScreen`
- `PublicVisitEndScreen`
- `PublicVisitSummaryScreen`

**Complete Flow:**
```
START
  │
  ├─> Officer starts public visit (no odometer needed)
  ├─> Sets destination (optional)
  │
ACTIVE TRACKING
  │
  ├─> GPS tracking begins
  ├─> Location points collected
  ├─> Distance calculated from GPS only
  │
END
  │
  ├─> Officer ends visit
  ├─> Enters actual travel cost (e.g., ₹150)
  ├─> Uploads receipt photo
  │
SUMMARY & SUBMISSION
  │
  ├─> Display:
  │   • GPS Distance: 8.3 km
  │   • Travel Cost: ₹150 (from receipt)
  │   • Reimbursement: ₹150 (actual cost)
  │
  ├─> Submit with receipt
  │
DONE
```

**Key Business Rules:**
- No odometer required
- Receipt photo mandatory
- Reimbursement = Actual cost (not GPS-based)
- GPS distance recorded for verification only

#### Mode 3: Mixed Mode (Combination)

**Screens:**
- `MixedModeStartScreen`
- `MixedModeActiveScreen`
- `SwitchToPublicScreen`
- `SwitchToPrivateScreen`
- `MixedModeEndScreen`
- `MixedModeSegmentSummaryScreen`
- `MixedModeVerificationScreen`
- `MixedModeFinalSummaryScreen`

**Complete Flow:**
```
START
  │
  ├─> Officer chooses starting mode (PRIVATE or PUBLIC)
  │
  ├─ IF PRIVATE:
  │   • Enter starting odometer: 4523.12 km
  │   • Take photo
  │
  ├─ IF PUBLIC:
  │   • No odometer needed
  │
ACTIVE TRACKING (MixedModeActiveScreen)
  │
  ├─> GPS tracking active
  ├─> Officer can switch modes anytime
  │
MODE SWITCH: PRIVATE → PUBLIC
  │
  ├─> Officer clicks "Switch to Public"
  ├─> System records:
  │   • Current odometer: 4524.45 km (frozen)
  │   • GPS coordinates at switch point
  │   • Timestamp
  │   • Private segment distance: 1.33 km
  │
  ├─> Continue in PUBLIC mode
  ├─> Odometer remains frozen at 4524.45 km
  ├─> GPS continues tracking
  │
MODE SWITCH: PUBLIC → PRIVATE
  │
  ├─> Officer clicks "Switch to Private"
  ├─> Enters current odometer: 4524.45 km (must match frozen value)
  ├─> Takes photo
  ├─> System validates: odometer unchanged ✓
  ├─> Public segment distance: 0.66 km
  ├─> Enter public segment cost: ₹50
  │
  ├─> Continue in PRIVATE mode
  ├─> Odometer active again
  │
END
  │
  ├─> Officer ends visit in current mode
  │
  ├─ IF ending in PRIVATE:
  │   • Enter final odometer: 4524.62 km
  │   • Take photo
  │
  ├─ IF ending in PUBLIC:
  │   • Enter final public cost
  │   • Upload receipt
  │
VERIFICATION
  │
  ├─> System calculates per segment:
  │   
  │   Segment 1 (PRIVATE): 
  │   • Start: 4523.12 km, End: 4524.45 km
  │   • Odometer: 1.33 km, GPS: 1.33 km
  │   
  │   Segment 2 (PUBLIC):
  │   • GPS: 0.66 km
  │   • Cost: ₹50
  │   
  │   Segment 3 (PRIVATE):
  │   • Start: 4524.45 km, End: 4524.62 km
  │   • Odometer: 0.17 km, GPS: 0.17 km
  │
  ├─> Total Private:
  │   • Odometer Distance: 1.50 km (1.33 + 0.17)
  │   • GPS Distance: 1.50 km (1.33 + 0.17)
  │   • Variance: 0% ✓
  │
  ├─> Total Public:
  │   • GPS Distance: 0.66 km
  │   • Cost: ₹50
  │
REIMBURSEMENT CALCULATION
  │
  ├─> Private Amount = 1.50 km × ₹5.0/km = ₹7.50
  ├─> Public Amount = ₹50.00
  ├─> Total Reimbursement = ₹57.50
  │
DONE
```


**Critical Mixed Mode Rules:**

1. **Odometer Tracking:**
   - ONLY tracks during PRIVATE segments
   - PUBLIC segments DO NOT affect odometer
   - Odometer frozen when switching to PUBLIC
   - Must match frozen value when switching back to PRIVATE

2. **Variance Calculation:**
   - Compares ONLY private odometer vs private GPS
   - Formula: `|private_gps_distance - private_odometer_distance| / private_odometer_distance × 100`
   - Public segments do NOT affect variance

3. **Reimbursement:**
   - Private: Distance-based (₹5.0/km)
   - Public: Cost-based (actual receipt amount)
   - Total = Private Amount + Public Amount

**Example Scenario:**
```
Officer travels 10 km total:
- 7 km by motorbike (private)
- 3 km by bus (public, cost ₹30)

Variance check:
- Private odometer: 7.0 km
- Private GPS: 7.2 km
- Variance: |7.2 - 7.0| / 7.0 × 100 = 2.86% ✓ (within 15%)

Reimbursement:
- Private: 7.0 km × ₹5.0 = ₹35.00
- Public: ₹30.00 (actual cost)
- Total: ₹65.00
```


### 4. GPS Tracking & Location Services

**Primary Service:** `BackgroundLocationService`

**Features:**
- Background location tracking (survives app termination)
- 10-second interval collection
- Kalman filter for GPS smoothing
- Noise filtering (< 5m movements ignored)
- Auto-resume on app restart

**Location Data Structure:**
```dart
class LocationData {
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final double accuracy;    // GPS accuracy in meters
  final double altitude;
  final double speed;       // m/s
  final double heading;     // degrees
}
```

**Distance Calculation:**
Uses Haversine formula for accurate GPS distance:
```dart
double calculateDistance(LocationData p1, LocationData p2) {
  const R = 6371000; // Earth radius in meters
  final dLat = _toRadians(p2.latitude - p1.latitude);
  final dLon = _toRadians(p2.longitude - p1.longitude);
  
  final a = sin(dLat / 2) * sin(dLat / 2) +
            cos(_toRadians(p1.latitude)) * 
            cos(_toRadians(p2.latitude)) *
            sin(dLon / 2) * sin(dLon / 2);
  
  final c = 2 * atan2(sqrt(a), sqrt(1 - a));
  return R * c; // Distance in meters
}
```

**Destination Verification:**
```dart
class DestinationVerification {
  final String destinationName;
  final double destinationLat;
  final double destinationLon;
  final double thresholdMeters; // Default: 500m
  
  bool isNearDestination(LocationData currentLocation) {
    final distance = calculateDistance(
      currentLocation,
      LocationData(
        latitude: destinationLat,
        longitude: destinationLon,
        timestamp: DateTime.now(),
      ),
    );
    return distance <= thresholdMeters;
  }
}
```


### 5. Bill Management System

**Screens:**
- `PendingBillsScreen` - Bills awaiting officer action
- `CompletedBillsScreen` - Approved/paid bills
- `BillHistoryScreen` - All bills with filters
- `BillDetailScreen` - Detailed bill view

**Bill Lifecycle:**
```
PENDING → SUBMITTED → APPROVED → PAID
                    ↓
                  REJECTED
```

**Bill Status Mapping:**
```dart
enum BillStatus {
  pending,        // Draft, not yet submitted
  submitted,      // Submitted to BI
  underReview,    // Being reviewed by BI
  approved,       // Approved by BI
  rejected,       // Rejected by BI
  paid,           // Payment processed
  cancelled,      // Cancelled by officer
}
```

**Bill Model:**
```dart
class Bill {
  final String id;
  final String officerId;
  final DateTime createdAt;
  final DateTime? submittedAt;
  final BillStatus status;
  final double totalAmount;
  final double totalDistance;
  final String visitMode;        // 'private', 'public', 'mixed'
  final List<String> visitIds;   // Associated visits
  final String? rejectionReason;
  final DateTime? approvedAt;
  final DateTime? paidAt;
  final List<BillException> exceptions;
}
```

**Bill Features:**
- **Filtering:** By status, date range, amount
- **Sorting:** By date, amount, status
- **Search:** By bill ID, visit ID
- **Export:** PDF/CSV export
- **Bulk Operations:** Bulk export, bulk submission


---

## 📊 Data Models & Schemas

### Core Models

#### 1. Visit Model

```dart
class Visit {
  final String id;                    // UUID
  final String officerId;             // Foreign key
  final VisitType visitType;          // public, private, mixed
  final VisitStatus status;           // active, completed, submitted, etc.
  final DateTime startTime;
  final DateTime? endTime;
  final LocationData? startLocation;
  final LocationData? endLocation;
  final List<VisitSegment> segments;  // For mixed mode
  final double? totalGpsDistance;     // Total GPS distance in km
  final double? totalOdometerDistance; // Total odometer distance
  final double? totalPublicTransportCost;
  final double? variancePercentage;
  final bool isVarianceAcceptable;    // Variance <= 15%
  final double? reimbursementAmount;
  final String? exceptionReason;
  final String? notes;
}

enum VisitType { public, private, mixed }

enum VisitStatus {
  active,
  completed,
  submitted,
  pendingReview,
  approved,
  rejected
}
```

#### 2. VisitSegment Model (Mixed Mode)

```dart
class VisitSegment {
  final String id;
  final VisitType segmentType;        // public or private
  final DateTime startTime;
  final DateTime? endTime;
  final double? gpsDistance;
  final double? odometerDistance;
  final double? startOdometer;
  final double? endOdometer;
  final double? publicTransportCost;
  final String? receiptPhotoPath;
  final bool isActive;
  final bool isVerified;
  final List<LocationData> locationPoints;
}
```

#### 3. LocationData Model

```dart
class LocationData {
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final double accuracy;     // meters
  final double altitude;     // meters
  final double speed;        // m/s
  final double heading;      // degrees (0-360)
  
  // Computed properties
  String get latLngString => '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
  
  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'timestamp': timestamp.toIso8601String(),
    'accuracy': accuracy,
    'altitude': altitude,
    'speed': speed,
    'heading': heading,
  };
}
```


#### 4. OdometerHistoryEntry Model

```dart
class OdometerHistoryEntry {
  final double odometer;              // Reading in km
  final DateTime timestamp;
  final String mode;                  // "PRIVATE" or "PUBLIC"
  final String eventType;             // Event that triggered recording
  
  // Event types:
  // - "START": Visit started in private mode
  // - "SWITCH_TO_PUBLIC": Mode switched from private to public
  // - "SWITCH_TO_PRIVATE": Mode switched from public to private
  // - "END": Visit ended in private mode
}
```

**Example Odometer History for Mixed Mode:**
```json
[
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
]
```

#### 5. Attendance Model

```dart
class Attendance {
  final String id;
  final String officerId;
  final DateTime punchInTime;
  final DateTime? punchOutTime;
  final LocationData punchInLocation;
  final LocationData? punchOutLocation;
  final String? punchInPhotoPath;
  final String? punchOutPhotoPath;
  final Duration? workDuration;
  final String deviceId;
  
  // Computed properties
  bool get isActive => punchOutTime == null;
  String get durationString => _formatDuration(workDuration);
}
```

#### 6. Bill Model

```dart
class Bill {
  final String id;
  final String officerId;
  final DateTime createdAt;
  final DateTime? submittedAt;
  final BillStatus status;
  final double totalAmount;
  final double totalDistance;
  final String visitMode;
  final List<String> visitIds;
  final String? rejectionReason;
  final DateTime? approvedAt;
  final DateTime? paidAt;
  final List<BillException> exceptions;
  final List<StatusHistoryEntry> statusHistory;
}

class BillException {
  final String id;
  final String type;              // 'HIGH_VARIANCE', 'SHORT_VISIT', etc.
  final String description;
  final String status;            // 'pending', 'approved', 'rejected'
  final DateTime createdAt;
}

class StatusHistoryEntry {
  final BillStatus status;
  final DateTime timestamp;
  final String? remarks;
  final String? updatedBy;
}
```


### Backend API Models

#### Visit Submission Payload

```dart
class VisitSubmissionPayload {
  final String visitId;
  final String officerId;
  final String visitType;           // 'public', 'private', 'mixed'
  final DateTime startTime;
  final DateTime endTime;
  final double? startOdometer;
  final double? endOdometer;
  final double gpsDistance;
  final double? privateGpsDistance;  // For mixed mode
  final double? publicGpsDistance;   // For mixed mode
  final double? odometerDistance;
  final double? variance;
  final List<LocationData> gpsTrail;
  final List<OdometerHistoryEntry> odometerHistory;
  final List<SegmentPayload> segments;  // For mixed mode
  final List<String> photoPaths;
  final String deviceId;
  final String appVersion;
}

class SegmentPayload {
  final String segmentType;         // 'public' or 'private'
  final DateTime startTime;
  final DateTime endTime;
  final double gpsDistance;
  final double? odometerDistance;   // For private segments
  final double? transportCost;      // For public segments
}
```

**Example JSON Payload:**
```json
{
  "visitId": "v_20260510_160000_abc123",
  "officerId": "12",
  "visitType": "mixed",
  "startTime": "2026-05-10T15:55:00.000Z",
  "endTime": "2026-05-10T16:00:00.000Z",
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
      "timestamp": "2026-05-10T15:55:05.000Z",
      "accuracy": 5.0,
      "altitude": 0.0,
      "speed": 0.0,
      "heading": 0.0
    }
  ],
  "odometerHistory": [
    {
      "odometer": 4523.12,
      "timestamp": "2026-05-10T15:55:00.000Z",
      "mode": "PRIVATE",
      "eventType": "START"
    }
  ],
  "segments": [
    {
      "segmentType": "private",
      "startTime": "2026-05-10T15:55:00.000Z",
      "endTime": "2026-05-10T15:56:30.000Z",
      "gpsDistance": 1.33,
      "odometerDistance": 1.33
    }
  ],
  "photoPaths": ["/storage/odometer_start.jpg", "/storage/odometer_end.jpg"],
  "deviceId": "BP41.250916.009.A1",
  "appVersion": "1.0.0"
}
```


---

## 🔄 State Management

### Riverpod Architecture

The app uses **Riverpod 2.4.0** for state management with the following providers:

#### 1. AppStateProvider (Global State)

```dart
final appStateProvider = StateNotifierProvider<AppStateNotifier, AppState>((ref) {
  return AppStateNotifier();
});

class AppState {
  final bool isLoggedIn;
  final String? sessionId;
  final User? currentUser;
  final String deviceId;
  final String? activeVisitId;
  final VisitType? currentVisitType;
  final bool isPunchedIn;
  final bool appInitialized;
  final bool isHardLocked;
}
```

**Responsibilities:**
- Authentication state
- Active visit tracking
- Attendance state
- Session management
- App initialization

**Key Methods:**
```dart
// Login/Logout
void login(User user, String sessionId);
void logout();

// Visit management
void startVisit(String visitId, VisitType type);
void endVisit();

// Attendance
void punchIn();
void punchOut();

// Session restoration
void restoreSession(String visitId, VisitType type);
```


#### 2. VisitRouteTrackerProvider (GPS Tracking)

```dart
final visitRouteTrackerProvider = StateNotifierProvider<VisitRouteTrackerNotifier, VisitRouteState>((ref) {
  return VisitRouteTrackerNotifier();
});

class VisitRouteState {
  final List<LocationData> locationPoints;
  final double totalDistance;
  final bool isTracking;
  final LocationData? lastLocation;
  final DateTime? trackingStartTime;
}
```

**Responsibilities:**
- GPS location point collection
- Real-time distance calculation
- Location point filtering and smoothing
- Session persistence

**Key Methods:**
```dart
// Start/stop tracking
void startTracking(String visitId, VisitType type);
void stopTracking();

// Add location points
void addLocationPoint(LocationData point);

// Get tracking data
List<LocationData> getLocationPoints();
double getTotalDistance();

// Session management
void restoreSession(String visitId, VisitType type);
```

#### 3. DestinationVerificationProvider

```dart
final destinationVerificationProvider = StateNotifierProvider<DestinationVerificationNotifier, DestinationVerificationState>((ref) {
  return DestinationVerificationNotifier();
});

class DestinationVerificationState {
  final String? destinationName;
  final double? destinationLat;
  final double? destinationLon;
  final double? distanceToDestination;
  final bool hasReachedDestination;
  final bool isMonitoring;
}
```

**Responsibilities:**
- Destination setting
- Proximity monitoring
- Arrival notifications


#### 4. BillProvider

```dart
final billProvider = StateNotifierProvider<BillNotifier, BillState>((ref) {
  return BillNotifier();
});

class BillState {
  final List<Bill> bills;
  final bool isLoading;
  final String? error;
  final BillFilter? currentFilter;
  final BillSort? currentSort;
}
```

**Responsibilities:**
- Bill CRUD operations
- Filtering and sorting
- Status updates
- Local caching

**Key Methods:**
```dart
// Fetch bills
Future<void> fetchBills();
Future<void> fetchPendingBills();
Future<void> fetchCompletedBills();

// Bill operations
Future<void> submitBill(String billId);
Future<void> cancelBill(String billId);

// Filtering/Sorting
void applyFilter(BillFilter filter);
void applySort(BillSort sort);
```

---

## 💼 Business Logic & Calculations

### 1. Distance Calculation

**Haversine Formula Implementation:**

```dart
/// Calculates distance between two GPS points using Haversine formula
/// Returns distance in meters
double calculateDistance(LocationData p1, LocationData p2) {
  const R = 6371000; // Earth radius in meters
  
  final lat1 = p1.latitude * pi / 180;
  final lat2 = p2.latitude * pi / 180;
  final dLat = (p2.latitude - p1.latitude) * pi / 180;
  final dLon = (p2.longitude - p1.longitude) * pi / 180;
  
  final a = sin(dLat / 2) * sin(dLat / 2) +
            cos(lat1) * cos(lat2) *
            sin(dLon / 2) * sin(dLon / 2);
  
  final c = 2 * atan2(sqrt(a), sqrt(1 - a));
  
  return R * c; // Distance in meters
}

/// Calculates total distance from list of location points
double calculateTotalDistance(List<LocationData> points) {
  if (points.length < 2) return 0.0;
  
  double total = 0.0;
  for (int i = 1; i < points.length; i++) {
    total += calculateDistance(points[i - 1], points[i]);
  }
  
  return total / 1000; // Convert to kilometers
}
```


### 2. Variance Calculation

**Private Mode:**
```dart
double calculatePrivateVariance(double odometerDistance, double gpsDistance) {
  if (odometerDistance == 0) return 0.0;
  
  return ((gpsDistance - odometerDistance).abs() / odometerDistance) * 100;
}

bool isVarianceAcceptable(double variance) {
  return variance <= 15.0;
}
```

**Mixed Mode (Critical):**
```dart
/// For mixed mode, ONLY compare private segments
double calculateMixedVariance(
  double totalPrivateOdometerDistance,
  double totalPrivateGpsDistance,
) {
  if (totalPrivateOdometerDistance == 0) return 0.0;
  
  return ((totalPrivateGpsDistance - totalPrivateOdometerDistance).abs() / 
          totalPrivateOdometerDistance) * 100;
}

/// Example:
/// Total journey: 10 km
/// Private: Odometer 7.0 km, GPS 7.2 km
/// Public: GPS 3.0 km
/// Variance = |7.2 - 7.0| / 7.0 × 100 = 2.86%
/// (Public segment GPS is NOT included in variance)
```

### 3. Reimbursement Calculation

**Constants:**
```dart
const double PRIVATE_RATE = 5.0;  // ₹5.0 per km
const double PUBLIC_RATE = 1.0;   // ₹1.0 per km (fallback)
```

**Private Mode:**
```dart
double calculatePrivateReimbursement(double odometerDistance) {
  return odometerDistance * PRIVATE_RATE;
}

/// Example: 10 km × ₹5.0 = ₹50.00
```

**Public Mode:**
```dart
double calculatePublicReimbursement(double actualCost) {
  return actualCost; // Actual cost from receipt
}

/// Example: Receipt shows ₹150 → Reimbursement = ₹150
```

**Mixed Mode:**
```dart
double calculateMixedReimbursement(
  double totalPrivateGpsDistance,
  double totalPublicCost,
) {
  final privateAmount = totalPrivateGpsDistance * PRIVATE_RATE;
  final publicAmount = totalPublicCost;
  
  return privateAmount + publicAmount;
}

/// Example:
/// Private: 7.2 km × ₹5.0 = ₹36.00
/// Public: ₹30.00 (actual cost)
/// Total: ₹66.00
```


### 4. Exception Detection

```dart
class ExceptionType {
  static const String HIGH_VARIANCE = 'HIGH_VARIANCE';
  static const String SHORT_VISIT = 'SHORT_VISIT';
  static const String MISSING_ODOMETER = 'MISSING_ODOMETER';
  static const String MISSING_RECEIPT = 'MISSING_RECEIPT';
  static const String INVALID_DATA = 'INVALID_DATA';
}

List<BillException> detectExceptions(Visit visit) {
  final exceptions = <BillException>[];
  
  // High variance exception
  if (visit.variancePercentage != null && visit.variancePercentage! > 15.0) {
    exceptions.add(BillException(
      id: 'exc_${DateTime.now().millisecondsSinceEpoch}',
      type: ExceptionType.HIGH_VARIANCE,
      description: 'Variance ${visit.variancePercentage!.toStringAsFixed(2)}% exceeds 15% threshold',
      status: 'pending',
      createdAt: DateTime.now(),
    ));
  }
  
  // Short visit exception
  final duration = visit.endTime!.difference(visit.startTime).inSeconds;
  if (duration < 30) {
    exceptions.add(BillException(
      id: 'exc_${DateTime.now().millisecondsSinceEpoch}_2',
      type: ExceptionType.SHORT_VISIT,
      description: 'Visit duration ${duration}s is less than 30s minimum',
      status: 'pending',
      createdAt: DateTime.now(),
    ));
  }
  
  // Missing odometer for private/mixed
  if ((visit.visitType == VisitType.private || visit.visitType == VisitType.mixed) &&
      visit.totalOdometerDistance == null) {
    exceptions.add(BillException(
      id: 'exc_${DateTime.now().millisecondsSinceEpoch}_3',
      type: ExceptionType.MISSING_ODOMETER,
      description: 'Odometer reading missing for private/mixed visit',
      status: 'pending',
      createdAt: DateTime.now(),
    ));
  }
  
  return exceptions;
}
```

---

## 🔌 Backend Integration

### Current Implementation

**Status:** Prototype backend with simulated responses

**Service:** `PrototypeBackendService`

```dart
class PrototypeBackendService {
  static final PrototypeBackendService instance = PrototypeBackendService._();
  
  // Simulated API calls
  Future<ApiResponse> login(String phone, String password);
  Future<ApiResponse> punchIn(PunchInData data);
  Future<ApiResponse> punchOut(PunchOutData data);
  Future<ApiResponse> submitVisit(VisitSubmissionPayload payload);
  Future<ApiResponse> getSubmissionStatus(String submissionId);
}
```


### Required API Endpoints

#### Authentication Endpoints

```
POST   /api/auth/login
Request:
{
  "phone": "+8801712345678",
  "password": "password123",
  "deviceId": "BP41.250916.009.A1"
}

Response:
{
  "success": true,
  "data": {
    "sessionId": "sess_abc123",
    "user": {
      "id": "12",
      "name": "John Doe",
      "role": "Field Officer",
      "email": "john@example.com",
      "phone": "+8801712345678",
      "branch": "Dhaka Office"
    },
    "expiresAt": "2026-05-17T12:00:00Z"
  }
}

POST   /api/auth/logout
POST   /api/auth/refresh-token
POST   /api/auth/forgot-password
POST   /api/auth/reset-password
```

#### Attendance Endpoints

```
POST   /api/attendance/punch-in
Request:
{
  "officerId": "12",
  "timestamp": "2026-05-10T09:00:00Z",
  "location": {
    "latitude": 23.7383983,
    "longitude": 90.378195
  },
  "photoPath": "/storage/punch_in_photo.jpg",
  "deviceId": "BP41.250916.009.A1"
}

Response:
{
  "success": true,
  "data": {
    "attendanceId": "att_20260510_090000",
    "punchInTime": "2026-05-10T09:00:00Z",
    "status": "active"
  }
}

POST   /api/attendance/punch-out
GET    /api/attendance/history
GET    /api/attendance/status
```


#### Visit Endpoints

```
POST   /api/visits/submit
Request:
{
  "visitId": "v_20260510_160000_abc123",
  "officerId": "12",
  "visitType": "mixed",
  "startTime": "2026-05-10T15:55:00.000Z",
  "endTime": "2026-05-10T16:00:00.000Z",
  "startOdometer": 4523.12,
  "endOdometer": 4524.62,
  "gpsDistance": 1.99,
  "privateGpsDistance": 1.33,
  "publicGpsDistance": 0.66,
  "odometerDistance": 1.50,
  "variance": 0.0,
  "gpsTrail": [...],
  "odometerHistory": [...],
  "segments": [...],
  "photoPaths": [...],
  "deviceId": "BP41.250916.009.A1",
  "appVersion": "1.0.0"
}

Response:
{
  "success": true,
  "data": {
    "submissionId": "sub_20260510_160100",
    "status": "submitted",
    "reimbursementAmount": 57.50,
    "hasExceptions": false,
    "exceptionIds": []
  }
}

GET    /api/visits/{id}
GET    /api/visits/history
POST   /api/visits/{id}/verify-geo
GET    /api/visits/{id}/gps-trail
```

#### Bill Endpoints

```
GET    /api/bills/pending
GET    /api/bills/completed
GET    /api/bills/history
GET    /api/bills/{billId}
POST   /api/bills/{billId}/submit
POST   /api/bills/{billId}/cancel
PUT    /api/bills/{billId}/review (BI team only)
```

#### File Upload Endpoint

```
POST   /api/files/upload
Request: multipart/form-data
- file: [binary data]
- type: 'odometer' | 'receipt' | 'attendance'
- visitId: 'v_...'

Response:
{
  "success": true,
  "data": {
    "fileId": "file_abc123",
    "path": "/uploads/odometer_20260510_160000.jpg",
    "url": "https://api.example.com/files/file_abc123"
  }
}

GET    /api/files/{fileId}
```


### Database Schema (PostgreSQL)

```sql
-- Users table
CREATE TABLE users (
  id VARCHAR(50) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE,
  phone VARCHAR(20) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  role VARCHAR(50) DEFAULT 'Field Officer',
  branch VARCHAR(255),
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Attendance table
CREATE TABLE attendance (
  id VARCHAR(100) PRIMARY KEY,
  officer_id VARCHAR(50) REFERENCES users(id),
  punch_in_time TIMESTAMP NOT NULL,
  punch_out_time TIMESTAMP,
  punch_in_location JSONB NOT NULL,
  punch_out_location JSONB,
  punch_in_photo_path VARCHAR(500),
  punch_out_photo_path VARCHAR(500),
  work_duration_seconds INTEGER,
  device_id VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_attendance_officer ON attendance(officer_id);
CREATE INDEX idx_attendance_date ON attendance(DATE(punch_in_time));

-- Visits table
CREATE TABLE visits (
  id VARCHAR(100) PRIMARY KEY,
  officer_id VARCHAR(50) REFERENCES users(id),
  visit_type VARCHAR(20) NOT NULL,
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
  app_version VARCHAR(20),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_visits_officer ON visits(officer_id);
CREATE INDEX idx_visits_status ON visits(status);
CREATE INDEX idx_visits_date ON visits(DATE(start_time));

-- GPS Trail table
CREATE TABLE gps_trails (
  id SERIAL PRIMARY KEY,
  visit_id VARCHAR(100) REFERENCES visits(id) ON DELETE CASCADE,
  latitude DECIMAL(10,7) NOT NULL,
  longitude DECIMAL(10,7) NOT NULL,
  timestamp TIMESTAMP NOT NULL,
  accuracy DECIMAL(5,1),
  altitude DECIMAL(8,2),
  speed DECIMAL(5,2),
  heading DECIMAL(5,2),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_gps_trails_visit ON gps_trails(visit_id);
CREATE INDEX idx_gps_trails_timestamp ON gps_trails(timestamp);

-- Visit Segments table (for mixed mode)
CREATE TABLE visit_segments (
  id VARCHAR(100) PRIMARY KEY,
  visit_id VARCHAR(100) REFERENCES visits(id) ON DELETE CASCADE,
  segment_type VARCHAR(20) NOT NULL,
  start_time TIMESTAMP NOT NULL,
  end_time TIMESTAMP NOT NULL,
  gps_distance DECIMAL(10,2),
  odometer_distance DECIMAL(10,2),
  start_odometer DECIMAL(10,2),
  end_odometer DECIMAL(10,2),
  transport_cost DECIMAL(10,2),
  receipt_photo_path VARCHAR(500),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_visit_segments_visit ON visit_segments(visit_id);

-- Odometer History table
CREATE TABLE odometer_history (
  id SERIAL PRIMARY KEY,
  visit_id VARCHAR(100) REFERENCES visits(id) ON DELETE CASCADE,
  odometer DECIMAL(10,2) NOT NULL,
  timestamp TIMESTAMP NOT NULL,
  mode VARCHAR(20) NOT NULL,
  event_type VARCHAR(50) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_odometer_history_visit ON odometer_history(visit_id);

-- Bills table
CREATE TABLE bills (
  id VARCHAR(100) PRIMARY KEY,
  officer_id VARCHAR(50) REFERENCES users(id),
  status VARCHAR(50) DEFAULT 'pending',
  total_amount DECIMAL(10,2) NOT NULL,
  total_distance DECIMAL(10,2) NOT NULL,
  visit_mode VARCHAR(20) NOT NULL,
  rejection_reason TEXT,
  approved_at TIMESTAMP,
  approved_by VARCHAR(50) REFERENCES users(id),
  paid_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  submitted_at TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_bills_officer ON bills(officer_id);
CREATE INDEX idx_bills_status ON bills(status);

-- Bill Visits (junction table)
CREATE TABLE bill_visits (
  bill_id VARCHAR(100) REFERENCES bills(id) ON DELETE CASCADE,
  visit_id VARCHAR(100) REFERENCES visits(id) ON DELETE CASCADE,
  PRIMARY KEY (bill_id, visit_id)
);

-- Exceptions table
CREATE TABLE exceptions (
  id VARCHAR(100) PRIMARY KEY,
  visit_id VARCHAR(100) REFERENCES visits(id) ON DELETE CASCADE,
  bill_id VARCHAR(100) REFERENCES bills(id) ON DELETE SET NULL,
  exception_type VARCHAR(100) NOT NULL,
  description TEXT,
  status VARCHAR(50) DEFAULT 'pending',
  reviewed_by VARCHAR(50) REFERENCES users(id),
  reviewed_at TIMESTAMP,
  review_notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_exceptions_visit ON exceptions(visit_id);
CREATE INDEX idx_exceptions_status ON exceptions(status);

-- Sessions table
CREATE TABLE sessions (
  id VARCHAR(100) PRIMARY KEY,
  user_id VARCHAR(50) REFERENCES users(id) ON DELETE CASCADE,
  session_token VARCHAR(255) UNIQUE NOT NULL,
  device_id VARCHAR(100),
  expires_at TIMESTAMP NOT NULL,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_sessions_user ON sessions(user_id);
CREATE INDEX idx_sessions_token ON sessions(session_token);
```


---

## 🎨 UI/UX Components

### Theme Configuration

**File:** `lib/config/theme.dart`

```dart
class AppTheme {
  // Primary colors
  static const Color primaryColor = Color(0xFF1976D2);
  static const Color secondaryColor = Color(0xFF388E3C);
  static const Color accentColor = Color(0xFFFF9800);
  
  // Status colors
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFF9800);
  static const Color errorColor = Color(0xFFF44336);
  static const Color infoColor = Color(0xFF2196F3);
  
  // Visit mode colors
  static const Color privateColor = Color(0xFF9C27B0);
  static const Color publicColor = Color(0xFF00BCD4);
  static const Color mixedColor = Color(0xFFFF5722);
}
```

### Typography System

**File:** `lib/config/typography.dart`

```dart
class AppTypography {
  static const String fontFamily = 'Poppins';
  
  // Heading styles
  static TextStyle h1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.bold,
  );
  
  static TextStyle h2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );
  
  static TextStyle h3 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );
  
  // Body styles
  static TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.normal,
  );
  
  static TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.normal,
  );
  
  static TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.normal,
  );
}
```


### Responsive Scaling

**File:** `lib/config/responsive_scaler.dart`

```dart
class ResponsiveScaler {
  static double getResponsiveFontSize(BuildContext context, double baseSize) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    if (screenWidth < 360) {
      return baseSize * 0.9;
    } else if (screenWidth > 600) {
      return baseSize * 1.1;
    }
    return baseSize;
  }
  
  static double getResponsiveSpacing(BuildContext context, double baseSpacing) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    if (screenWidth < 360) {
      return baseSpacing * 0.8;
    } else if (screenWidth > 600) {
      return baseSpacing * 1.2;
    }
    return baseSpacing;
  }
}
```

### Custom Widgets

#### VisitMapWidget

**File:** `lib/widgets/visit_map_widget.dart`

Interactive map displaying:
- Route polylines
- Start/end markers
- Mode switch markers (mixed mode)
- Current location indicator
- Zoom controls

#### VisitStatsCard

**File:** `lib/widgets/visit_stats_card.dart`

Displays visit statistics:
- Total distance
- Duration
- Reimbursement amount
- Variance percentage
- Status indicators

#### ReimbursementBreakdownCard

**File:** `lib/widgets/reimbursement_breakdown_card.dart`

Shows cost breakdown:
- Private distance × rate
- Public transport cost
- Total reimbursement
- Exceptions (if any)


---

## 🧪 Testing & Quality

### Test Structure

```
test/
├── models/
│   ├── visit_test.dart
│   ├── location_data_test.dart
│   └── bill_test.dart
├── services/
│   ├── backend/
│   │   └── visit_payload_builder_test.dart
│   ├── location/
│   │   └── location_service_test.dart
│   └── visits/
│       └── reimbursement_service_test.dart
├── providers/
│   ├── app_state_provider_test.dart
│   └── visit_route_tracker_provider_test.dart
└── widgets/
    ├── visit_map_widget_test.dart
    └── visit_stats_card_test.dart
```

### Unit Test Example

```dart
// test/services/visits/reimbursement_service_test.dart
void main() {
  group('ReimbursementService', () {
    test('calculates private reimbursement correctly', () {
      final service = ReimbursementService();
      final amount = service.calculatePrivateReimbursement(10.0);
      expect(amount, 50.0); // 10 km × ₹5.0
    });
    
    test('calculates mixed reimbursement correctly', () {
      final service = ReimbursementService();
      final amount = service.calculateMixedReimbursement(
        totalPrivateGpsDistance: 7.0,
        totalPublicCost: 30.0,
      );
      expect(amount, 65.0); // (7 × ₹5.0) + ₹30
    });
    
    test('calculates variance correctly', () {
      final service = ReimbursementService();
      final variance = service.calculateVariance(10.0, 11.0);
      expect(variance, 10.0); // |11 - 10| / 10 × 100
    });
    
    test('detects high variance exception', () {
      final service = ReimbursementService();
      final exceptions = service.detectExceptions(
        variancePercentage: 20.0,
        duration: 300,
      );
      expect(exceptions.length, 1);
      expect(exceptions[0].type, 'HIGH_VARIANCE');
    });
  });
}
```

### Running Tests

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/services/visits/reimbursement_service_test.dart

# Run tests with coverage
flutter test --coverage
```


---

## 🚀 Deployment Guide

### Build Configuration

**Android:**

File: `android/app/build.gradle.kts`

```kotlin
android {
    namespace = "com.example.tada_tracking_system"
    compileSdk = 34
    
    defaultConfig {
        applicationId = "com.example.tada_tracking_system"
        minSdk = 21
        targetSdk = 34
        versionCode = 1
        versionName = "1.0.0"
    }
}
```

**iOS:**

File: `ios/Runner/Info.plist`

```xml
<key>CFBundleVersion</key>
<string>1</string>
<key>CFBundleShortVersionString</key>
<string>1.0.0</string>
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>This app needs location access for tracking visits</string>
<key>NSCameraUsageDescription</key>
<string>This app needs camera access for capturing odometer photos</string>
```

### Permissions

**Android:** `android/app/src/main/AndroidManifest.xml`

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION" />
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
```

**iOS:** Automatically handled via Info.plist


### Build Commands

```bash
# Get dependencies
flutter pub get

# Run app in debug mode
flutter run

# Build Android APK
flutter build apk --release

# Build Android App Bundle
flutter build appbundle --release

# Build iOS (requires macOS)
flutter build ios --release

# Run tests
flutter test

# Analyze code
flutter analyze

# Format code
flutter format .
```

### Environment Configuration

Create `.env` file for environment variables:

```bash
# API Configuration
API_BASE_URL=https://api.example.com
API_TIMEOUT=30000

# Firebase Configuration
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_API_KEY=your-api-key

# Feature Flags
ENABLE_DEBUG_LOGGING=true
ENABLE_OFFLINE_MODE=false

# Map Configuration
OSRM_BASE_URL=https://router.project-osrm.org
```

---

## 📝 Code Examples

### Example 1: Starting a Private Visit

```dart
Future<void> startPrivateVisit(BuildContext context, WidgetRef ref) async {
  final appState = ref.read(appStateProvider);
  final visitTracker = ref.read(visitRouteTrackerProvider.notifier);
  
  // 1. Generate visit ID
  final visitId = 'v_${DateTime.now().millisecondsSinceEpoch}_${const Uuid().v4()}';
  
  // 2. Update app state
  ref.read(appStateProvider.notifier).startVisit(visitId, VisitType.private);
  
  // 3. Start GPS tracking
  await visitTracker.startTracking(visitId, VisitType.private);
  
  // 4. Navigate to active screen
  context.go('/private-visit-active', extra: {
    'startOdometer': 4523.12,
  });
}
```


### Example 2: Switching Modes in Mixed Visit

```dart
Future<void> switchToPublicMode(WidgetRef ref) async {
  final visitTracker = ref.read(visitRouteTrackerProvider.notifier);
  
  // 1. Record current odometer (frozen)
  final currentOdometer = 4524.45;
  final currentLocation = await LocationService.getCurrentLocation();
  
  // 2. Create odometer history entry
  final historyEntry = OdometerHistoryEntry(
    odometer: currentOdometer,
    timestamp: DateTime.now(),
    mode: 'PRIVATE',
    eventType: 'SWITCH_TO_PUBLIC',
  );
  
  // 3. End current private segment
  await visitTracker.endCurrentSegment(currentOdometer);
  
  // 4. Start new public segment
  await visitTracker.startNewSegment(VisitType.public);
  
  // 5. Continue GPS tracking (odometer frozen)
  // GPS tracking continues automatically
}

Future<void> switchToPrivateMode(WidgetRef ref, double odometerReading) async {
  final visitTracker = ref.read(visitRouteTrackerProvider.notifier);
  
  // 1. Validate odometer matches frozen value
  final frozenOdometer = 4524.45;
  if (odometerReading != frozenOdometer) {
    throw Exception('Odometer mismatch! Expected $frozenOdometer, got $odometerReading');
  }
  
  // 2. Record public segment cost
  final publicCost = 50.0;
  
  // 3. Create odometer history entry
  final historyEntry = OdometerHistoryEntry(
    odometer: odometerReading,
    timestamp: DateTime.now(),
    mode: 'PRIVATE',
    eventType: 'SWITCH_TO_PRIVATE',
  );
  
  // 4. End current public segment
  await visitTracker.endCurrentSegment(null, publicCost: publicCost);
  
  // 5. Start new private segment
  await visitTracker.startNewSegment(VisitType.private, startOdometer: odometerReading);
  
  // 6. Odometer tracking resumes
}
```


### Example 3: Submitting a Visit

```dart
Future<void> submitVisit(BuildContext context, WidgetRef ref) async {
  final appState = ref.read(appStateProvider);
  final visitTracker = ref.read(visitRouteTrackerProvider);
  
  try {
    // 1. Build submission payload
    final payload = VisitPayloadBuilder.build(
      visitId: appState.activeVisitId!,
      officerId: appState.currentUser!.id,
      visitType: appState.currentVisitType!,
      startTime: visitTracker.trackingStartTime!,
      endTime: DateTime.now(),
      locationPoints: visitTracker.locationPoints,
      odometerHistory: visitTracker.odometerHistory,
      segments: visitTracker.segments,
      deviceId: appState.deviceId,
    );
    
    // 2. Submit to backend
    final response = await BiSubmissionService.instance.submitVisit(payload);
    
    if (response.success) {
      // 3. Clear active visit
      ref.read(appStateProvider.notifier).endVisit();
      
      // 4. Stop GPS tracking
      await ref.read(visitRouteTrackerProvider.notifier).stopTracking();
      
      // 5. Navigate to confirmation
      context.go('/submission-confirmation', extra: {
        'submissionId': response.data['submissionId'],
        'totalAmount': response.data['reimbursementAmount'],
        'totalDistance': payload.gpsDistance,
        'mode': payload.visitType,
        'exceptionIds': response.data['exceptionIds'] ?? [],
      });
    } else {
      throw Exception(response.error ?? 'Submission failed');
    }
  } catch (e) {
    // Handle error
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Submission failed: $e')),
    );
  }
}
```


### Example 4: Calculating Variance for Mixed Mode

```dart
class MixedModeVarianceCalculator {
  /// CRITICAL: Only private segments count toward variance
  static double calculateVariance({
    required List<VisitSegment> segments,
    required List<OdometerHistoryEntry> odometerHistory,
  }) {
    // 1. Extract private segments only
    final privateSegments = segments.where((s) => s.segmentType == VisitType.private).toList();
    
    // 2. Calculate total private GPS distance
    double totalPrivateGpsDistance = 0.0;
    for (final segment in privateSegments) {
      totalPrivateGpsDistance += segment.gpsDistance ?? 0.0;
    }
    
    // 3. Calculate total private odometer distance from history
    double totalPrivateOdometerDistance = 0.0;
    
    // Find all PRIVATE mode entries
    final privateEntries = odometerHistory.where((h) => h.mode == 'PRIVATE').toList();
    
    if (privateEntries.length >= 2) {
      // Start odometer (first PRIVATE entry)
      final startOdometer = privateEntries.first.odometer;
      
      // End odometer (last PRIVATE entry)
      final endOdometer = privateEntries.last.odometer;
      
      // Calculate total private distance
      totalPrivateOdometerDistance = endOdometer - startOdometer;
    }
    
    // 4. Calculate variance
    if (totalPrivateOdometerDistance == 0) {
      return 0.0;
    }
    
    return ((totalPrivateGpsDistance - totalPrivateOdometerDistance).abs() / 
            totalPrivateOdometerDistance) * 100;
  }
}

// Example usage:
void example() {
  final segments = [
    VisitSegment(
      id: 's1',
      segmentType: VisitType.private,
      gpsDistance: 1.33,
      startOdometer: 4523.12,
      endOdometer: 4524.45,
      // ...
    ),
    VisitSegment(
      id: 's2',
      segmentType: VisitType.public,
      gpsDistance: 0.66,
      // No odometer for public segment
      // ...
    ),
    VisitSegment(
      id: 's3',
      segmentType: VisitType.private,
      gpsDistance: 0.17,
      startOdometer: 4524.45,
      endOdometer: 4524.62,
      // ...
    ),
  ];
  
  final odometerHistory = [
    OdometerHistoryEntry(odometer: 4523.12, timestamp: DateTime.now(), mode: 'PRIVATE', eventType: 'START'),
    OdometerHistoryEntry(odometer: 4524.45, timestamp: DateTime.now(), mode: 'PRIVATE', eventType: 'SWITCH_TO_PUBLIC'),
    OdometerHistoryEntry(odometer: 4524.45, timestamp: DateTime.now(), mode: 'PRIVATE', eventType: 'SWITCH_TO_PRIVATE'),
    OdometerHistoryEntry(odometer: 4524.62, timestamp: DateTime.now(), mode: 'PRIVATE', eventType: 'END'),
  ];
  
  final variance = MixedModeVarianceCalculator.calculateVariance(
    segments: segments,
    odometerHistory: odometerHistory,
  );
  
  // Result:
  // Total Private GPS: 1.33 + 0.17 = 1.50 km
  // Total Private Odometer: 4524.62 - 4523.12 = 1.50 km
  // Variance: |1.50 - 1.50| / 1.50 × 100 = 0%
  
  print('Variance: ${variance.toStringAsFixed(2)}%');
}
```


---

## 🔧 Troubleshooting

### Common Issues

#### Issue 1: GPS Tracking Not Working

**Symptoms:**
- No location points collected
- Distance remains 0.0
- Background service not running

**Solutions:**
1. Check location permissions:
   ```dart
   final permission = await Geolocator.checkPermission();
   if (permission == LocationPermission.denied) {
     await Geolocator.requestPermission();
   }
   ```

2. Verify background service is running:
   ```dart
   final isRunning = await FlutterBackgroundService().isRunning();
   print('Background service running: $isRunning');
   ```

3. Check GPS accuracy:
   ```dart
   final position = await Geolocator.getCurrentPosition(
     desiredAccuracy: LocationAccuracy.high,
   );
   print('GPS accuracy: ${position.accuracy}m');
   ```

#### Issue 2: High Variance Exceptions

**Symptoms:**
- Frequent variance > 15%
- Legitimate trips flagged as exceptions

**Causes:**
- GPS signal loss in buildings/tunnels
- Incorrect odometer readings
- Mixed mode calculation errors

**Solutions:**
1. Verify odometer readings are accurate
2. Check GPS signal quality during trip
3. For mixed mode, ensure only private segments counted:
   ```dart
   // Correct: Only private GPS vs private odometer
   final privateGps = segments
       .where((s) => s.segmentType == VisitType.private)
       .fold(0.0, (sum, s) => sum + (s.gpsDistance ?? 0));
   
   // Incorrect: Using total GPS (includes public)
   final totalGps = segments.fold(0.0, (sum, s) => sum + (s.gpsDistance ?? 0));
   ```


#### Issue 3: App State Lost After Termination

**Symptoms:**
- Active visit lost after app restart
- GPS tracking doesn't resume
- Officer has to start new visit

**Solutions:**
1. Ensure session persistence is enabled:
   ```dart
   // In main.dart initialization
   final sessionManager = SharedPreferencesSessionManager();
   await sessionManager.saveActiveSession(
     visitId: visitId,
     visitType: visitType,
     pointsCollected: points.length,
   );
   ```

2. Implement auto-resume:
   ```dart
   final autoResumeManager = DefaultAutoResumeManager(
     sessionManager: sessionManager,
     serviceController: serviceController,
   );
   
   final resumed = await autoResumeManager.attemptAutoResume();
   ```

3. Restore GPS points from background service:
   ```dart
   final restoredPoints = await BackgroundLocationService.getStoredPoints(visitId);
   ```

#### Issue 4: Odometer Validation Fails in Mixed Mode

**Symptoms:**
- "Odometer mismatch" error when switching modes
- Can't switch from public back to private
- Expected odometer doesn't match input

**Cause:**
- Trying to increment odometer during public segment
- Not understanding odometer freeze concept

**Solution:**
When switching from public to private, odometer must match the frozen value:

```dart
// CORRECT:
// Start private: 4523.12 km
// Travel 1.33 km → odometer 4524.45 km
// Switch to PUBLIC → odometer FROZEN at 4524.45 km
// Travel 0.66 km in public → odometer STILL 4524.45 km ✓
// Switch to PRIVATE → must enter 4524.45 km ✓

// INCORRECT:
// Switch to PRIVATE → enter 4525.11 km ✗ (added public distance)
```


#### Issue 5: Bill Sync Failures

**Symptoms:**
- Bills not appearing in list
- Status not updating
- Export failures

**Solutions:**
1. Check network connectivity:
   ```dart
   final connectivity = await Connectivity().checkConnectivity();
   if (connectivity == ConnectivityResult.none) {
     // No internet
   }
   ```

2. Verify bill cache:
   ```dart
   await BillCacheService.instance.clearCache();
   await BillCacheService.instance.syncBills();
   ```

3. Check bill status mapping:
   ```dart
   final uiStatus = BillUIStatus.fromBillStatus(bill.status);
   print('Backend status: ${bill.status}');
   print('UI status: $uiStatus');
   ```

---

## 📚 Additional Documentation

### Specification Documents

The `.kiro/specs/` directory contains detailed specifications for various features:

1. **attendance-history** - Attendance history viewing with filters
2. **backend-integration-private-mode** - Private mode backend integration
3. **bill-management** - Bill creation, submission, and management
4. **destination-verification-mixed-mode** - Destination tracking for mixed mode
5. **mixed-mode-critical-fixes** - Critical bug fixes for mixed mode
6. **mixed-mode-enhancements** - Mixed mode feature enhancements
7. **mixed-mode-public-cost-tracking** - Public cost tracking in mixed mode
8. **mixed-mode-segment-creation-fix** - Segment creation fixes
9. **reimbursement-summary-enhancement** - Enhanced reimbursement display
10. **responsive-typography-system** - Typography system implementation

Each spec contains:
- **requirements.md** - Business requirements
- **design.md** - Technical design
- **tasks.md** - Implementation tasks


### Key Documentation Files

Located in `.kiro/`:

- **PROJECT_OVERVIEW.md** - High-level project overview
- **COMPLETE_API_STRUCTURES_VERIFIED.md** - API structure verification
- **API_RESPONSE_VERIFICATION_GUIDE.md** - API response formats
- **DEBUG_LOGGING_IMPLEMENTATION_COMPLETE.md** - Debug logging guide
- **API_RESPONSE_PRINT_STATEMENTS.md** - API debugging statements
- **BILL_GENERATION_ANALYSIS.md** - Bill generation logic
- **MIXED_MODE_STATE_ALIGNMENT_ANALYSIS.md** - Mixed mode state management
- **PERFORMANCE_MEMORY_LEAK_FIXES.md** - Performance optimizations
- **QUICK_START_DEBUG_LOGGING.md** - Quick start for debugging

---

## 🎓 Learning Resources

### For New Developers

**Start Here:**
1. Read **PROJECT_OVERVIEW.md** for business context
2. Review **pubspec.yaml** to understand dependencies
3. Study `lib/models/app_state.dart` for state structure
4. Examine `lib/config/routes.dart` for navigation flow
5. Run the app and check console logs for API structures

**Key Concepts to Understand:**
1. **Three Visit Modes** - Private, Public, Mixed
2. **Variance Calculation** - Odometer vs GPS validation
3. **Mixed Mode Odometer Freeze** - Critical concept
4. **Background GPS Tracking** - Survives app termination
5. **State Management** - Riverpod providers
6. **Session Restoration** - Auto-resume functionality


### For Backend Developers

**Integration Checklist:**

1. **Implement API Endpoints** (see API Reference section)
2. **Set Up Database** (see Database Schema section)
3. **Configure Authentication** (JWT tokens recommended)
4. **Implement File Upload** (for photos/receipts)
5. **Set Up Push Notifications** (Firebase Cloud Messaging)
6. **Create BI Review Dashboard** (for exception handling)
7. **Implement Variance Validation** (server-side)
8. **Set Up Audit Logging** (for compliance)

**Testing Integration:**
```dart
// Replace PrototypeBackendService with real implementation
// File: lib/services/backend/http_client_service.dart

class HttpClientService {
  static const String baseUrl = 'https://api.yourdomain.com';
  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: Duration(seconds: 30),
    receiveTimeout: Duration(seconds: 30),
  ));
  
  Future<ApiResponse> post(String endpoint, dynamic data) async {
    try {
      final response = await _dio.post(endpoint, data: data);
      return ApiResponse.fromJson(response.data);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }
}
```

**Debug Logging:**
All API calls are logged via `DebugLogger`:
```bash
# Check console output for exact JSON structures
flutter run

# Look for log entries like:
🔷 [API REQUEST] POST /visits/submit
📤 Payload: { "visitId": "...", ... }

🔷 [API RESPONSE] POST /visits/submit
📥 Response: { "success": true, ... }
```

---

## 📊 Project Statistics

### Codebase Metrics

- **Total Dart Files:** 150+
- **Total Lines of Code:** ~25,000+
- **Models:** 30+
- **Services:** 25+
- **Screens:** 40+
- **Providers:** 9
- **Widgets:** 30+
- **Dependencies:** 30+

### Feature Coverage

✅ **100% Complete:**
- Authentication & login
- Attendance tracking
- Private mode visits
- Public mode visits
- Mixed mode visits
- GPS tracking & validation
- Odometer validation
- Variance calculation
- Reimbursement calculation
- Bill management
- Exception handling
- Destination verification
- Background services
- Session restoration

🔄 **In Progress:**
- Backend integration (prototype ready)
- Responsive typography (spec created)

⏳ **Planned:**
- Offline mode with sync queue
- Advanced analytics dashboard
- Multi-language support
- Admin panel


---

## 🔑 Key Takeaways for AI Tools

### Critical Business Rules

1. **Variance Tolerance: 15%**
   - Any variance > 15% creates exception
   - Requires BI review for approval

2. **Mixed Mode Odometer Rules:**
   - Odometer ONLY tracks private segments
   - Odometer FREEZES during public segments
   - Must match frozen value when switching back
   - Variance compares ONLY private odometer vs private GPS

3. **Reimbursement Rates:**
   - Private: ₹5.0 per km (distance-based)
   - Public: Actual cost (receipt-based)
   - Mixed: Private rate + Public cost

4. **Minimum Requirements:**
   - Visit duration: ≥ 30 seconds
   - GPS accuracy: ≤ 20 meters preferred
   - Location points: Every 10 seconds

### Architecture Patterns

1. **State Management:** Riverpod with StateNotifier
2. **Navigation:** GoRouter with auth guards
3. **API Client:** Dio with retry mechanism
4. **Local Storage:** Hive + SharedPreferences
5. **Background Services:** flutter_background_service

### File Organization

```
Critical Files for AI Understanding:
├── lib/models/visit.dart           # Core visit model
├── lib/models/app_state.dart       # Global state
├── lib/providers/app_state_provider.dart
├── lib/services/prototype_backend_service.dart
├── lib/screens/mixed_visits/mixed_mode_active_screen.dart
└── .kiro/PROJECT_OVERVIEW.md
```

### Testing Strategy

1. **Unit Tests:** Business logic, calculations
2. **Widget Tests:** UI components, interactions
3. **Integration Tests:** API client, state management
4. **E2E Tests:** Complete user journeys

### Performance Considerations

1. **GPS Tracking:** 10-second intervals
2. **Location Filtering:** < 5m movements ignored
3. **Background Service:** Survives app termination
4. **Local Caching:** Bills, visits, session state
5. **Memory Management:** Proper dispose in providers

---

## 🆘 Support & Contact

**Project Type:** Field Officer Tracking & Reimbursement System  
**Technology:** Flutter 3.10.4 (Mobile) + Backend (To Be Implemented)  
**Status:** Frontend Complete, Backend Integration Ready

**For AI Tools:**
- This document provides complete project understanding
- All business logic is documented with examples
- API structures are defined and logged
- Database schema is provided
- Code examples cover common scenarios

**Next Steps for Development:**
1. Implement real backend API
2. Set up database with provided schema
3. Configure Firebase for push notifications
4. Test integration with mobile app
5. Deploy to production

---

## 📄 Document Version

**Version:** 1.0.0  
**Last Updated:** June 15, 2026  
**Generated For:** AI Tools & Developers  
**Maintained By:** Project Team

---

## 📜 Appendix

### Glossary

- **TA/DA:** Traveling Allowance / Dally Allowance
- **BI:** Business Intelligence (review team)
- **GPS:** Global Positioning System
- **Variance:** Difference between odometer and GPS distance
- **Odometer:** Vehicle distance meter
- **Private Mode:** Using personal vehicle (motorbike)
- **Public Mode:** Using public transport (bus/taxi)
- **Mixed Mode:** Combination of private and public
- **Segment:** Individual journey portion in mixed mode
- **Reimbursement:** Payment for travel expenses
- **Exception:** Visit requiring manual BI review

### Acronyms

- **API:** Application Programming Interface
- **UI:** User Interface
- **UX:** User Experience
- **GPS:** Global Positioning System
- **BI:** Business Intelligence
- **JWT:** JSON Web Token
- **SQL:** Structured Query Language
- **REST:** Representational State Transfer
- **CRUD:** Create, Read, Update, Delete
- **E2E:** End-to-End

---

**END OF DOCUMENTATION**

*This comprehensive documentation is designed to help AI tools and developers deeply understand every aspect of the TADA Tracking System project. For specific questions or clarifications, refer to the relevant sections above.*

