# Implementation Plan: Attendance History Feature

## Overview

This implementation plan breaks down the Attendance History feature into discrete, sequential coding tasks. Each task builds on previous work and focuses on creating reusable components, state management providers, utility functions, and integration with the existing app architecture. The feature will display paginated attendance records with filtering, sorting, and photo viewing capabilities.

## Tasks

- [x] 1. Set up project structure and core utilities
  - Create directory structure for attendance history screens and components
  - Create `lib/screens/attendance/history/` directory for main screen and detail view
  - Create `lib/screens/attendance/history/widgets/` directory for reusable components
  - Create `lib/utils/attendance_formatter.dart` with date, time, and duration formatting functions
  - _Requirements: 1.1, 2.1, 10.1, 11.1_

- [x] 2. Create utility functions for formatting
  - [x] 2.1 Implement date formatting utility
    - Create function `formatAttendanceDate(DateTime date)` returning "MMM dd, yyyy"
    - Create function `formatTime(DateTime time)` returning "hh:mm a"
    - Test with various date/time inputs
    - _Requirements: 2.1, 10.1_

  - [ ]* 2.2 Write unit tests for date formatting
    - Test date format with various dates
    - Test time format with various times
    - Test edge cases (midnight, noon, year boundaries)
    - _Requirements: 2.1_

  - [x] 2.3 Implement duration formatting utility
    - Create function `formatWorkDuration(Duration duration)` returning "Xh Ym"
    - Create function `calculateWorkDuration(DateTime punchIn, DateTime? punchOut)` returning formatted string or "-- --"
    - Handle null punch-out times
    - _Requirements: 10.1, 10.2, 10.3_

  - [ ]* 2.4 Write unit tests for duration formatting
    - Test duration calculation with complete punch times
    - Test with null punch-out times
    - Test edge cases (same day, overnight, 12+ hours)
    - _Requirements: 10.1, 10.4_

- [x] 3. Create metadata display utilities
  - [x] 3.1 Implement metadata formatting functions
    - Create `lib/utils/attendance_formatter.dart` if not already created
    - Add function `formatHistoryId(String id)` returning "ID: [id]"
    - Add function `formatOfficerId(String officerId)` returning "Officer: [officerId]"
    - Add function `formatOrganization(String? branch)` returning "Org: [branch]" or "Org: Not specified"
    - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5, 11.6, 11.7_

  - [ ]* 3.2 Write unit tests for metadata formatting
    - Test history ID formatting
    - Test officer ID formatting
    - Test organization formatting with and without branch
    - _Requirements: 11.1, 11.2, 11.3_

- [x] 4. Create LocationDisplay component
  - [x] 4.1 Implement LocationDisplay widget
    - Create `lib/screens/attendance/history/widgets/location_display.dart`
    - Accept `location: LocationData?`, `label: String`, `onTap: VoidCallback?` parameters
    - Display address if available, otherwise show coordinates in "lat, lng" format
    - Display "Location not available" if no location data
    - Use LocationData model from existing codebase
    - _Requirements: 3.1, 3.2, 3.3, 3.4_

  - [ ]* 4.2 Write widget tests for LocationDisplay
    - Test rendering with full location data
    - Test rendering with coordinates only
    - Test rendering with no location data
    - Test tap callback
    - _Requirements: 3.1_

- [x] 5. Create AttendancePhotoViewer component
  - [x] 5.1 Implement AttendancePhotoViewer widget
    - Create `lib/screens/attendance/history/widgets/attendance_photo_viewer.dart`
    - Accept `photoPath: String`, `title: String`, `onClose: VoidCallback` parameters
    - Display full-screen image with pinch-to-zoom capability
    - Show error placeholder if photo fails to load (use Icons.image_not_supported)
    - Include close button (X) in top-right corner
    - Use flutter_animate for fade-in animation (200ms)
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 9.5_

  - [ ]* 5.2 Write widget tests for AttendancePhotoViewer
    - Test rendering with valid photo path
    - Test error placeholder display
    - Test close button functionality
    - Test animation
    - _Requirements: 4.3, 4.4_

- [x] 6. Create AttendanceHistoryCard component
  - [x] 6.1 Implement AttendanceHistoryCard widget
    - Create `lib/screens/attendance/history/widgets/attendance_history_card.dart`
    - Accept `attendance: Attendance`, `organizationName: String?`, `onTap: VoidCallback`, `onPhotoTap: (String) -> void` parameters
    - Display metadata section with light blue background (#EFF6FF): History ID, Officer ID, Organization Name
    - Display date, punch times, work duration, locations, and photo thumbnails
    - Show notes if available
    - Use LocationDisplay component for locations
    - Apply consistent styling: 12px border radius, white background, 16px padding
    - Use AppTheme colors and AppTypography
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 3.1, 3.2, 4.1, 4.2, 11.1, 11.2, 11.3, 11.4, 11.5, 11.6, 11.7, 9.1, 9.2, 9.3, 9.4_

  - [ ]* 6.2 Write widget tests for AttendanceHistoryCard
    - Test rendering with complete attendance data
    - Test rendering with missing optional fields (notes, photos, locations, organization)
    - Test metadata display (ID, Officer ID, Organization)
    - Test tap callbacks
    - Test photo thumbnail display
    - _Requirements: 2.1, 2.2, 11.1, 11.2, 11.3_

- [x] 7. Create FilterBar component
  - [x] 7.1 Implement FilterBar widget
    - Create `lib/screens/attendance/history/widgets/filter_bar.dart`
    - Accept `onDateRangeChanged`, `onSortChanged`, `currentSort` callbacks and state
    - Provide date range filter options: Last 7 days, Last 30 days, Last 90 days, Custom, Clear
    - Provide sort options: Date (Newest), Date (Oldest), Status, Duration
    - Display selected filters visually
    - Use AppTheme colors and AppTypography
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 6.1, 6.2, 6.3, 6.4_

  - [ ]* 7.2 Write widget tests for FilterBar
    - Test date range selection
    - Test sort option selection
    - Test filter application callbacks
    - Test clear filter functionality
    - _Requirements: 5.1, 6.1_

- [-] 8. Create Riverpod providers for state management
  - [x] 8.1 Implement attendance filtering provider
    - Create `lib/providers/attendance_provider.dart`
    - Create `attendanceHistoryProvider` to watch `appStateProvider.attendanceHistory`
    - Create `FilterState` class with `startDate`, `endDate`, `sortOption` fields
    - Create `filterStateProvider` as StateNotifierProvider for managing filter state
    - _Requirements: 14.1, 14.2, 14.3, 14.4_

  - [x] 8.2 Implement filtered attendance provider
    - Create `filteredAttendanceProvider` that combines attendance data with filter state
    - Apply date range filtering based on `filterStateProvider`
    - Apply sorting based on selected sort option
    - Return filtered and sorted list
    - _Requirements: 5.2, 6.2_

  - [x] 8.3 Implement pagination provider
    - Create `PaginationState` class with `currentPage`, `recordsPerPage` fields
    - Create `paginationProvider` as StateNotifierProvider
    - Implement page navigation methods: `nextPage()`, `previousPage()`, `goToPage(int)`
    - Calculate total pages based on filtered attendance count
    - _Requirements: 1.5, 18.4_

  - [ ]* 8.4 Write unit tests for providers
    - Test attendance history provider watches AppState correctly
    - Test filter state updates
    - Test filtered attendance calculation
    - Test pagination calculations
    - _Requirements: 14.1, 14.2_

- [x] 9. Create AttendanceHistoryScreen main widget
  - [x] 9.1 Implement AttendanceHistoryScreen
    - Create `lib/screens/attendance/history/attendance_history_screen.dart`
    - Create ConsumerStatefulWidget that watches `appStateProvider` and `filteredAttendanceProvider`
    - Implement AppBar with back button and title "Attendance History"
    - Implement FilterBar with date range and sort options
    - Implement paginated list of AttendanceHistoryCard components
    - Pass organization name from `appState.user?.branch` to each card
    - Use `ListView.builder` for efficient rendering
    - Apply flutter_animate for card entry animations (300ms fade + slide up)
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 5.1, 5.2, 5.3, 5.4, 6.1, 6.2, 6.3, 6.4, 9.1, 9.2, 9.3, 9.4, 9.5, 11.1, 11.2, 11.3, 13.1, 13.2, 13.3, 13.4, 14.1, 14.2, 14.3, 14.4_

  - [x] 9.2 Implement empty state UI
    - Display empty state when `attendanceHistory` is empty
    - Show icon (Icons.inbox or similar), message "No attendance records found"
    - Include "Return to Dashboard" button that navigates back
    - Use AppTheme colors and AppTypography
    - _Requirements: 7.1, 7.2, 7.3, 7.4_

  - [x] 9.3 Implement loading state UI
    - Display loading indicator while data is being fetched
    - Show centered CircularProgressIndicator
    - _Requirements: 1.4, 12.1_

  - [x] 9.4 Implement error handling
    - Display error message if data loading fails
    - Include retry button that triggers data refresh
    - Show error banner for network issues
    - _Requirements: 12.2, 12.3, 12.4_

  - [x] 9.5 Implement pagination UI
    - Display pagination controls: Previous, page numbers, Next buttons
    - Update displayed records based on current page
    - Disable Previous button on first page, Next button on last page
    - _Requirements: 1.5, 18.4_

  - [ ]* 9.6 Write integration tests for AttendanceHistoryScreen
    - Test screen renders with attendance data
    - Test empty state display
    - Test loading state display
    - Test filter application
    - Test sort application
    - Test pagination navigation
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5_

- [ ] 10. Create AttendanceDetailScreen
  - [ ] 10.1 Implement AttendanceDetailScreen
    - Create `lib/screens/attendance/history/attendance_detail_screen.dart`
    - Accept `attendanceId: String` parameter
    - Display full attendance record details
    - Show full-size photos if available
    - Show location on map if available (use existing VisitMapWidget pattern)
    - Include back button to return to history list
    - _Requirements: 15.1, 15.2, 15.3, 15.4, 15.5_

  - [ ]* 10.2 Write integration tests for AttendanceDetailScreen
    - Test detail screen renders with attendance data
    - Test photo viewer opens on photo tap
    - Test back button navigation
    - _Requirements: 15.1, 15.2_

- [x] 11. Create utility functions for filtering and sorting
  - [x] 11.1 Implement filtering logic
    - Create function `filterByDateRange(List<Attendance>, DateTime? start, DateTime? end)` in `attendance_provider.dart`
    - Filter attendance records within date range
    - Handle null start/end dates (no filtering)
    - _Requirements: 5.2, 5.3, 5.4_

  - [x] 11.2 Implement sorting logic
    - Create function `sortAttendance(List<Attendance>, SortOption)` in `attendance_provider.dart`
    - Implement sort by date (newest/oldest)
    - Implement sort by officer ID (A-Z)
    - Implement sort by duration (longest → shortest)
    - _Requirements: 6.1, 6.2, 6.3, 6.4_

  - [ ]* 11.3 Write unit tests for filtering and sorting
    - Test date range filtering with various ranges
    - Test all sort options
    - Test combined filtering and sorting
    - _Requirements: 5.2, 6.2_

- [x] 12. Add route to GoRouter configuration
  - [x] 12.1 Update GoRouter configuration
    - Add route `/attendance-history` to GoRouter in `lib/app.dart` or routing configuration
    - Add nested route `/attendance-history/:id` for detail view
    - Map routes to AttendanceHistoryScreen and AttendanceDetailScreen
    - _Requirements: 8.1, 8.2_

  - [x] 12.2 Test route navigation
    - Verify navigation to `/attendance-history` works
    - Verify navigation to detail view with ID parameter works
    - Verify back button navigation works
    - _Requirements: 8.1, 8.2, 8.3, 8.4_

- [x] 13. Add navigation option to Dashboard
  - [x] 13.1 Update DashboardScreen
    - Add navigation button/option to Attendance History screen
    - Use icon `Icons.history` or `Icons.calendar_today`
    - Button text: "Attendance History" or "View History"
    - Implement navigation: `context.go('/attendance-history')`
    - Place near "Recent Activity" section or in app menu
    - _Requirements: 8.1, 8.2_

  - [x] 13.2 Test dashboard navigation
    - Verify button appears on dashboard
    - Verify tapping button navigates to attendance history
    - Verify back button returns to dashboard
    - _Requirements: 8.1, 8.2, 8.3, 8.4_

- [x] 14. Checkpoint - Core functionality complete
  - Ensure all components render correctly
  - Verify filtering and sorting work as expected
  - Verify pagination functions properly
  - Ensure navigation works end-to-end
  - Ask the user if questions arise

- [x] 15. Implement responsive layout
  - [x] 15.1 Implement mobile layout
    - Ensure single-column layout on mobile devices
    - Verify readable font sizes and spacing
    - Test on various mobile screen sizes
    - _Requirements: 13.1, 13.3, 13.4_

  - [x] 15.2 Implement tablet layout
    - Implement multi-column layout for tablets if appropriate
    - Adjust spacing and font sizes for larger screens
    - Test on tablet screen sizes
    - _Requirements: 13.2, 13.3, 13.4_

  - [ ]* 15.3 Write responsive layout tests
    - Test layout on mobile screen sizes
    - Test layout on tablet screen sizes
    - Test layout rotation handling
    - _Requirements: 13.1, 13.2_

- [x] 16. Implement performance optimizations
  - [x] 16.1 Optimize image loading
    - Implement lazy loading for photo thumbnails
    - Use thumbnail size (100x100px) for previews
    - Load full-size image only in photo viewer
    - Implement image caching strategy
    - _Requirements: 18.3, 18.4_

  - [x] 16.2 Optimize list rendering
    - Use `ListView.builder` with efficient item builders
    - Implement `RepaintBoundary` for cards
    - Use `const` constructors where possible
    - _Requirements: 18.2, 18.4_

  - [x] 16.3 Implement memory management
    - Dispose Riverpod listeners on screen close
    - Clear image cache when leaving screen
    - Limit cached records to 500 most recent
    - _Requirements: 18.4_

  - [ ]* 16.4 Write performance tests
    - Test screen load time (target: < 2 seconds)
    - Test scroll performance (target: 60 FPS)
    - Test memory usage with 100+ records
    - _Requirements: 18.1, 18.2, 18.3, 18.4, 18.5_

- [ ] 17. Implement accessibility features
  - [ ] 17.1 Add semantic labels
    - Add `Semantics` widgets for complex components
    - Provide meaningful labels for all interactive elements
    - Announce loading and error states
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_

  - [ ] 17.2 Verify color contrast
    - Ensure all text meets WCAG AA standards (4.5:1 minimum)
    - Use both color and icon/text for status indicators
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_

  - [ ] 17.3 Verify touch targets
    - Ensure minimum touch target size: 48x48dp
    - Verify card tap area is at least 56dp height
    - Verify photo thumbnails are at least 80x80dp
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_

  - [ ]* 17.4 Write accessibility tests
    - Test semantic labels with screen reader
    - Test color contrast ratios
    - Test touch target sizes
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_

- [ ] 18. Final checkpoint - All tests pass
  - Ensure all unit tests pass
  - Ensure all widget tests pass
  - Ensure all integration tests pass
  - Verify no console errors or warnings
  - Ask the user if questions arise

- [ ] 19. Code review and cleanup
  - [ ] 19.1 Review code quality
    - Ensure consistent code style and formatting
    - Remove any debug print statements
    - Verify all imports are used
    - Check for unused variables or functions
    - _Requirements: All_

  - [ ] 19.2 Verify documentation
    - Add doc comments to all public functions and classes
    - Verify comments are clear and accurate
    - _Requirements: All_

  - [ ] 19.3 Final verification
    - Run full test suite
    - Verify no linting errors
    - Verify app builds successfully
    - Test feature end-to-end on device/emulator
    - _Requirements: All_

## Notes

- Tasks marked with `*` are optional and can be skipped for faster MVP
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation
- Follow existing app patterns from DashboardScreen and SubmissionHistoryScreen
- Use AppTheme colors and AppTypography for consistent styling
- Use flutter_animate for smooth transitions and animations
- Implement proper error handling for missing photos and locations
- Ensure responsive design works on mobile and tablet devices
