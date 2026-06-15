# Design Document: Attendance History Feature

## Overview

The Attendance History feature provides officers with a comprehensive, paginated view of their past attendance records. The screen displays punch-in and punch-out history with detailed information including dates, times, locations, and photos. The feature integrates seamlessly with the existing dashboard navigation using GoRouter and leverages Riverpod for reactive state management.

### Key Design Principles

- **Consistency**: Follows established app design patterns from DashboardScreen and SubmissionHistoryScreen
- **Performance**: Implements lazy loading and pagination for large datasets (100+ records)
- **Accessibility**: Clear visual hierarchy, readable typography, and intuitive navigation
- **Responsiveness**: Adapts to mobile and tablet screen sizes
- **Offline-First**: Works with cached attendance data from AppState

---

## Architecture

### State Management Flow

```
AppState (attendanceHistory: List<Attendance>)
    ↓
appStateProvider (Riverpod)
    ↓
AttendanceHistoryScreen (ConsumerStatefulWidget)
    ↓
Filtered/Sorted List → UI Components
```

### Integration Points

1. **AppState**: Provides `attendanceHistory` list containing all Attendance records
2. **Riverpod**: `appStateProvider` watches AppState changes and triggers UI updates
3. **GoRouter**: Routes to `/attendance-history` from dashboard
4. **Navigation**: Back button returns to `/dashboard`

### Data Flow

1. User taps "View Attendance History" on dashboard
2. GoRouter navigates to `/attendance-history`
3. AttendanceHistoryScreen initializes and reads `appStateProvider`
4. Screen filters/sorts attendance data based on user preferences
5. UI renders list with pagination (10 records per page)
6. User interactions (filter, sort, tap record) update local state
7. Tapping a record navigates to detail view or opens photo viewer

---

## Screen Layout

### Main Attendance History Screen

```
┌─────────────────────────────────────┐
│ ← Attendance History                │  ← AppBar with back button
├─────────────────────────────────────┤
│ [📅 Date Range] [↕️ Sort]           │  ← FilterBar
├─────────────────────────────────────┤
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ ID: ATT-2024-001                │ │  ← AttendanceHistoryCard
│ │ Officer: OFF-12345              │ │
│ │ Org: Downtown Branch            │ │
│ │ 📅 Jan 15, 2024                 │ │
│ │ ⏰ 09:00 AM - 05:30 PM (8h 30m) │ │
│ │ 📍 Office, Downtown             │ │
│ │ [📷] [📷]                       │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ ID: ATT-2024-002                │ │
│ │ Officer: OFF-12345              │ │
│ │ Org: Downtown Branch            │ │
│ │ 📅 Jan 14, 2024                 │ │
│ │ ⏰ 09:45 AM - 05:15 PM (7h 30m) │ │
│ │ 📍 Office, Downtown             │ │
│ │ [📷] [📷]                       │ │
│ └─────────────────────────────────┘ │
│                                     │
│ [← Previous] [1 2 3 ...] [Next →]  │  ← Pagination
│                                     │
└─────────────────────────────────────┘
```

### Empty State

```
┌─────────────────────────────────────┐
│ ← Attendance History                │
├─────────────────────────────────────┤
│                                     │
│           📭                        │
│                                     │
│   No attendance records found       │
│                                     │
│   [Return to Dashboard]             │
│                                     │
└─────────────────────────────────────┘
```

### Loading State

```
┌─────────────────────────────────────┐
│ ← Attendance History                │
├─────────────────────────────────────┤
│                                     │
│        ⟳ Loading...                 │
│                                     │
└─────────────────────────────────────┘
```

---

## Components and Interfaces

### 1. AttendanceHistoryCard

Displays a single attendance record with all key information.

**Props:**
- `attendance: Attendance` - The attendance record to display
- `organizationName: String?` - Organization/branch name from User model
- `onTap: VoidCallback` - Callback when card is tapped
- `onPhotoTap: (String photoPath) -> void` - Callback when photo is tapped

**Layout:**
```
┌─────────────────────────────────────┐
│ ID: ATT-2024-001                    │  ← History ID
│ Officer: OFF-12345                  │  ← Officer ID
│ Org: Downtown Branch                │  ← Organization Name
│                                     │
│ 📅 Jan 15, 2024                     │  ← Date
│                                     │
│ ⏰ 09:00 AM - 05:30 PM (8h 30m)    │  ← Times + Duration
│                                     │
│ 📍 Punch In: Office, Downtown       │  ← Locations
│ 📍 Punch Out: Office, Downtown      │
│                                     │
│ [📷 Punch In] [📷 Punch Out]        │  ← Photo thumbnails
│                                     │
│ Notes: On time, completed all tasks │  ← Notes (if available)
└─────────────────────────────────────┘
```

**Styling:**
- Border radius: 12px
- Background: White with subtle shadow
- Metadata section (ID, Officer, Org): Light blue background (#EFF6FF)
- Padding: 16px

### 2. AttendancePhotoViewer

Full-screen image viewer for punch-in/punch-out photos.

**Props:**
- `photoPath: String` - Path to the photo file
- `title: String` - "Punch In Photo" or "Punch Out Photo"
- `onClose: VoidCallback` - Callback when viewer is closed

**Features:**
- Full-screen display
- Pinch-to-zoom capability
- Error placeholder if photo fails to load
- Close button (X) in top-right corner

### 3. LocationDisplay

Displays location information with optional map integration.

**Props:**
- `location: LocationData?` - Location data (latitude, longitude, address)
- `label: String` - "Punch In Location" or "Punch Out Location"
- `onTap: VoidCallback?` - Optional callback to show map

**Display Format:**
- If address available: "Address, City"
- If only coordinates: "12.34°N, 56.78°E"
- If no location: "Location not available"

### 4. FilterBar

Provides date range and sort options.

**Props:**
- `onDateRangeChanged: (DateTime start, DateTime end) -> void`
- `onSortChanged: (SortOption) -> void`
- `currentSort: SortOption`

**Sort Options:**
- Date (Newest First) - default
- Date (Oldest First)
- Officer ID (A-Z)
- Duration (Longest → Shortest)

**Date Range Options:**
- Last 7 days
- Last 30 days
- Last 90 days
- Custom date range (date picker)
- Clear filter

### 5. StatusBadge

**REMOVED** - Status badge is no longer needed. Replaced with metadata display (Officer ID, Organization Name, History ID).

---

## Data Models

### Attendance (Existing)

```dart
class Attendance {
  final String id;
  final String officerId;
  final DateTime punchInTime;
  final DateTime? punchOutTime;
  final LocationData? punchInLocation;
  final LocationData? punchOutLocation;
  final String? punchInPhotoPath;
  final String? punchOutPhotoPath;
  final DateTime date;
  final String status; // present, absent, late, etc.
  final String? notes;
  
  Duration get workDuration { ... }
}
```

### LocationData (Existing)

```dart
class LocationData {
  final double latitude;
  final double longitude;
  final String? address;
  final String? city;
}
```

### Local State (AttendanceHistoryScreen)

```dart
class _AttendanceHistoryScreenState {
  List<Attendance> filteredAttendance = [];
  DateTime? filterStartDate;
  DateTime? filterEndDate;
  SortOption currentSort = SortOption.dateNewest;
  int currentPage = 1;
  static const int recordsPerPage = 10;
  bool isLoading = false;
}
```

---

## Error Handling

### Missing Photos

- Display placeholder image with "No photo available" text
- Use icon: `Icons.image_not_supported`
- Color: Light gray (#E2E8F0)

### Invalid Locations

- Display coordinates if address unavailable
- Format: "12.34°N, 56.78°E"
- If no location data: "Location not available"

### Data Loading Errors

- Show error message with retry button
- Message: "Failed to load attendance records. Please try again."
- Retry button triggers data refresh

### Network Issues

- Use cached data from AppState
- Show banner: "Showing cached data"
- Provide manual refresh option

---

## Testing Strategy

### Unit Tests

1. **Date Formatting**
   - Test date format "MMM dd, yyyy"
   - Test time format "hh:mm a"
   - Test duration format "Xh Ym"

2. **Duration Calculation**
   - Test work duration calculation from punch times
   - Test incomplete records (no punch out)
   - Test edge cases (same day, overnight)

3. **Filtering**
   - Test date range filtering
   - Test sort options
   - Test combined filters

4. **Status Badge Colors**
   - Test color mapping for each status
   - Test badge rendering

### Integration Tests

1. **Navigation**
   - Test navigation from dashboard to attendance history
   - Test back button navigation
   - Test detail view navigation

2. **Data Loading**
   - Test loading attendance data from AppState
   - Test empty state display
   - Test loading state display

3. **Photo Viewer**
   - Test photo loading and display
   - Test error handling for missing photos
   - Test close functionality

4. **Pagination**
   - Test page navigation
   - Test record count per page
   - Test edge cases (1 page, 100+ pages)

### Widget Tests

1. **AttendanceHistoryCard**
   - Test rendering with complete data
   - Test rendering with missing optional fields
   - Test tap callbacks

2. **FilterBar**
   - Test date range picker
   - Test sort option selection
   - Test filter application

3. **Empty State**
   - Test empty state UI rendering
   - Test return to dashboard button

4. **Loading State**
   - Test loading indicator display
   - Test loading state transitions

---

## File Structure

```
lib/
├── screens/
│   └── attendance/
│       ├── attendance_history_screen.dart      (Main screen)
│       ├── attendance_detail_screen.dart       (Detail view)
│       └── widgets/
│           ├── attendance_history_card.dart
│           ├── attendance_photo_viewer.dart
│           ├── location_display.dart
│           ├── filter_bar.dart
│           └── status_badge.dart
├── providers/
│   └── attendance_provider.dart                (Riverpod providers)
└── utils/
    └── attendance_formatter.dart               (Formatting utilities)

test/
├── screens/
│   └── attendance/
│       ├── attendance_history_screen_test.dart
│       └── widgets/
│           ├── attendance_history_card_test.dart
│           ├── filter_bar_test.dart
│           └── status_badge_test.dart
└── utils/
    └── attendance_formatter_test.dart
```

---

## Styling and Theme

### Colors

- **Primary**: #2563EB (Blue) - Used for headers, active elements
- **Secondary**: #10B981 (Emerald) - Used for success/present status
- **Danger**: #EF4444 (Red) - Used for absent status
- **Warning**: #F59E0B (Orange) - Used for late status
- **Background**: #F1F5F9 (Light) - Screen background
- **Card Background**: #FFFFFF (White) - Card backgrounds
- **Text Primary**: #0F172A (Dark) - Main text
- **Text Secondary**: #64748B (Slate) - Secondary text
- **Border**: #E2E8F0 (Light gray) - Card borders

### Typography

- **Font Family**: Poppins
- **AppBar Title**: 20px, Bold
- **Card Title (Date)**: 16px, SemiBold
- **Card Subtitle (Time)**: 14px, Regular
- **Status Badge**: 12px, SemiBold
- **Body Text**: 14px, Regular
- **Caption**: 12px, Regular

### Spacing

- **Screen Padding**: 24px horizontal, 16px vertical
- **Card Padding**: 16px
- **Card Margin**: 12px bottom
- **Component Gap**: 8px - 16px

### Border Radius

- **Cards**: 12px
- **Buttons**: 12px
- **Badges**: 6px
- **AppBar**: 0px (standard)

### Animations

- **Card Entry**: Fade in + slide up (300ms)
- **Photo Viewer**: Fade in (200ms)
- **Filter Application**: Fade transition (200ms)
- **Page Transitions**: Slide + fade (300ms)

---

## Navigation

### Routes

- **Main Screen**: `/attendance-history`
- **Detail View**: `/attendance-history/:id`
- **Photo Viewer**: Modal overlay (not a route)

### Navigation Flow

```
Dashboard
    ↓ (tap "View Attendance History")
Attendance History Screen
    ↓ (tap record)
Attendance Detail Screen
    ↓ (tap photo)
Photo Viewer (modal)
    ↓ (close)
Attendance Detail Screen
    ↓ (back)
Attendance History Screen
    ↓ (back)
Dashboard
```

### GoRouter Configuration

```dart
GoRoute(
  path: '/attendance-history',
  builder: (context, state) => const AttendanceHistoryScreen(),
  routes: [
    GoRoute(
      path: ':id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return AttendanceDetailScreen(attendanceId: id);
      },
    ),
  ],
),
```

---

## Integration with Dashboard

### Dashboard Changes

1. Add navigation option in dashboard header or menu
2. Button text: "Attendance History" or "View History"
3. Icon: `Icons.history` or `Icons.calendar_today`
4. Placement: Near "Recent Activity" section or in app menu
5. Navigation: `context.go('/attendance-history')`

### Example Implementation

```dart
GestureDetector(
  onTap: () => context.go('/attendance-history'),
  child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: AppTheme.primary.withOpacity(0.1),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.history, color: AppTheme.primary, size: 18),
        const SizedBox(width: 6),
        Text(
          'History',
          style: AppTypography.labelSmall(context, 
            color: AppTheme.primary, 
            weight: FontWeight.w600
          ),
        ),
      ],
    ),
  ),
)
```

---

## Riverpod Providers

### Core Providers

```dart
// Watch attendance history from AppState
final attendanceHistoryProvider = Provider<List<Attendance>>((ref) {
  final appState = ref.watch(appStateProvider);
  return appState.attendanceHistory;
});

// Filtered and sorted attendance
final filteredAttendanceProvider = StateNotifierProvider<
  FilteredAttendanceNotifier,
  List<Attendance>
>((ref) {
  return FilteredAttendanceNotifier(ref);
});

// Pagination state
final attendancePaginationProvider = StateNotifierProvider<
  PaginationNotifier,
  PaginationState
>((ref) {
  return PaginationNotifier();
});
```

### Filter State

```dart
class FilterState {
  final DateTime? startDate;
  final DateTime? endDate;
  final SortOption sortOption;
  
  FilterState({
    this.startDate,
    this.endDate,
    this.sortOption = SortOption.dateNewest,
  });
}

final filterStateProvider = StateNotifierProvider<
  FilterNotifier,
  FilterState
>((ref) {
  return FilterNotifier();
});
```

---

## Performance Considerations

### Lazy Loading

- Load 10 records per page initially
- Load next page on scroll or pagination button tap
- Cache loaded records in memory

### Image Optimization

- Use thumbnail size for photo previews (100x100px)
- Load full-size image only in photo viewer
- Implement image caching with `cached_network_image` package

### List Optimization

- Use `ListView.builder` for efficient rendering
- Implement `RepaintBoundary` for cards
- Use `const` constructors where possible

### Memory Management

- Dispose Riverpod listeners on screen close
- Clear image cache when leaving screen
- Limit cached records to 500 most recent

---

## Accessibility

### Color Contrast

- All text meets WCAG AA standards (4.5:1 minimum)
- Status indicators use both color and icon/text

### Touch Targets

- Minimum touch target size: 48x48dp
- Card tap area: Full card (minimum 56dp height)
- Photo thumbnails: 80x80dp minimum

### Semantic Labels

- AppBar title: "Attendance History"
- Status badge: "Status: Present" (semantic)
- Photo button: "View punch in photo"
- Filter button: "Filter attendance records"

### Screen Reader Support

- Use `Semantics` widget for complex components
- Provide meaningful labels for all interactive elements
- Announce loading and error states

---

## Future Enhancements

1. **Export Functionality**: Export attendance records as PDF/CSV
2. **Search**: Search records by date, status, or location
3. **Analytics**: Show attendance trends and statistics
4. **Notifications**: Alert for late arrivals or missing punch-outs
5. **Offline Sync**: Sync attendance data when connection restored
6. **Biometric Integration**: Link attendance to biometric data
7. **Manager View**: Allow managers to view team attendance
8. **Attendance Corrections**: Request corrections for incorrect records

---

## Success Criteria

- ✅ Attendance records display in reverse chronological order
- ✅ Filtering by date range works correctly
- ✅ Sorting options function as expected
- ✅ Photos load and display properly
- ✅ Empty state displays when no records exist
- ✅ Loading state shows during data fetch
- ✅ Pagination works for 100+ records
- ✅ Navigation to/from screen works smoothly
- ✅ Styling matches app theme and design system
- ✅ Performance: Screen loads within 2 seconds
- ✅ Performance: Smooth 60 FPS scrolling
- ✅ Responsive layout on mobile and tablet
- ✅ Error handling for missing photos/locations
- ✅ Accessibility: WCAG AA compliant
