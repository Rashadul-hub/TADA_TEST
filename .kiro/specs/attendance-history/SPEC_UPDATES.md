# Attendance History Spec Updates

## Changes Made (Based on User Feedback)

### ❌ Removed: Status Badge Component
- **Previous**: Each attendance card displayed a status badge (Present/Late/Absent) with color coding
- **Reason**: User requested removal of status badge

### ✅ Added: Metadata Display
Each attendance history card now displays:

1. **History ID** (Attendance Record ID)
   - Format: `ID: ATT-2024-001`
   - Source: `attendance.id`

2. **Officer ID**
   - Format: `Officer: OFF-12345`
   - Source: `attendance.officerId`

3. **Organization Name**
   - Format: `Org: Downtown Branch`
   - Source: `appState.user?.branch`
   - Fallback: `Org: Not specified` (if branch is null)

### Updated Card Layout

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

### Styling Changes
- Metadata section (ID, Officer, Org) has light blue background (#EFF6FF)
- Removed status badge color coding (green/orange/red)

### Updated Sort Options
- **Removed**: Sort by Status
- **Added**: Sort by Officer ID (A-Z)

**New Sort Options:**
- Date (Newest First) - default
- Date (Oldest First)
- Officer ID (A-Z)
- Duration (Longest → Shortest)

## Files Updated

1. **requirements.md**
   - Updated Requirement 11 from "Display Attendance Status" to "Display Attendance Record Metadata"
   - Added acceptance criteria for History ID, Officer ID, and Organization Name display

2. **design.md**
   - Updated AttendanceHistoryCard component layout
   - Removed StatusBadge component section
   - Updated screen layout mockups
   - Updated FilterBar sort options

3. **tasks.md**
   - Removed Task 3 (Create StatusBadge component)
   - Added Task 3 (Create metadata display utilities)
   - Updated Task 6 (AttendanceHistoryCard) to include metadata display
   - Updated Task 9 (AttendanceHistoryScreen) to pass organization name
   - Updated Task 11 (sorting logic) to replace status sort with officer ID sort

## Implementation Notes

### Data Sources
- **History ID**: `attendance.id` (String)
- **Officer ID**: `attendance.officerId` (String)
- **Organization Name**: `appState.user?.branch` (String?)

### Formatting Functions
Create in `lib/utils/attendance_formatter.dart`:
```dart
String formatHistoryId(String id) => "ID: $id";
String formatOfficerId(String officerId) => "Officer: $officerId";
String formatOrganization(String? branch) => 
  branch != null ? "Org: $branch" : "Org: Not specified";
```

### Component Props Update
```dart
AttendanceHistoryCard({
  required Attendance attendance,
  String? organizationName,  // NEW: Pass from appState.user?.branch
  required VoidCallback onTap,
  required Function(String) onPhotoTap,
})
```

## Ready for Implementation

All spec documents have been updated to reflect these changes. The implementation tasks are ready to be executed.

**Next Steps:**
1. Review the updated spec documents
2. Begin implementation starting with Task 1
3. Follow the sequential task order in tasks.md
