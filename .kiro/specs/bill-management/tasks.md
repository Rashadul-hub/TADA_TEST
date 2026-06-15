# Implementation Plan: Bill Management

## Overview

This implementation plan creates a comprehensive bill management system for field officers to view, track, and manage their reimbursement bills. The system integrates with the ERP system through the Backend API to provide real-time bill status updates, supports offline viewing with local caching, and provides mode-specific detail views for Private, Public, and Mixed mode bills.

## Tasks

- [x] 1. Set up data models and enums
  - Create `lib/models/bill.dart` with Bill model including all fields (billId, visitId, officerId, visitType, submissionDate, status, statusHistory, visitDetails, reimbursement, exceptions)
  - Create `lib/models/bill_status.dart` with BillStatus enum and extension for display names and badge colors
  - Create `lib/models/visit_details.dart` with VisitDetails model for visit-specific information
  - Create `lib/models/reimbursement_breakdown.dart` with ReimbursementBreakdown and ReimbursementAdjustment models
  - Create `lib/models/status_history_entry.dart` with StatusHistoryEntry model
  - Create `lib/models/bill_exception.dart` with BillException model
  - Create `lib/models/odometer_history_entry.dart` with OdometerHistoryEntry model
  - Create `lib/models/bill_filter.dart` with BillFilter and DateRange models
  - Create `lib/models/bill_sort.dart` with BillSort enum and extension
  - Implement JSON serialization (fromJson/toJson) for all models
  - Implement copyWith methods for mutable models
  - _Requirements: 1.1, 1.2, 2.1, 2.2, 3.1, 3.2, 4.1, 5.1, 6.1, 7.1, 10.1, 12.1_

- [x] 2. Implement service layer for API communication and caching
  - [x] 2.1 Create BillService for API communication
    - Create `lib/services/bill_service.dart` with methods for fetching pending bills, completed bills, bill history, and bill details
    - Implement getPendingBills(officerId) method with offline fallback
    - Implement getCompletedBills(officerId, fromDate, toDate) method with offline fallback
    - Implement getBillHistory(officerId, filter) method with offline fallback
    - Implement getBillDetails(billId) method with offline fallback
    - Implement getBillStatus(billId) method for status sync
    - Implement exportBillAsPdf(billId) method for PDF generation
    - Handle connectivity checks and error fallback to cache
    - _Requirements: 1.1, 2.1, 3.1, 9.1, 9.2, 9.3, 11.2, 11.3_

  - [x] 2.2 Create BillCacheService for local persistence
    - Create `lib/services/bill_cache_service.dart` using Hive for local storage
    - Implement initialize() method to open Hive box
    - Implement cacheBills(bills) method to store multiple bills
    - Implement updateCachedBill(bill) method to update single bill
    - Implement getCachedBill(billId) method to retrieve single bill
    - Implement getCachedBills(filter) method with filtering logic for status, visitType, dateRange, and searchQuery
    - Implement clearCache() method
    - Implement getCacheTimestamp() and updateCacheTimestamp() methods
    - _Requirements: 13.1, 13.2, 13.6_

  - [x] 2.3 Create BillExportService for PDF generation
    - Create `lib/services/bill_export_service.dart` with exportBill, shareBill, and openBill methods
    - Implement exportBill(billId) method that calls BillService.exportBillAsPdf
    - Implement shareBill(filePath) method using share_plus package
    - Implement openBill(filePath) method using open_file package
    - Handle export errors with appropriate error messages
    - _Requirements: 11.1, 11.2, 11.4, 11.5, 11.6_

  - [x] 2.4 Create BillSyncService for periodic synchronization
    - Create `lib/services/bill_sync_service.dart` with periodic sync functionality
    - Implement startPeriodicSync(officerId) method with 5-minute timer
    - Implement stopPeriodicSync() method to cancel timer
    - Implement syncBills(officerId) method to fetch and cache all bills
    - Implement syncBillStatus(billId) method to sync specific bill status
    - Update cache timestamp after successful sync
    - _Requirements: 9.1, 9.2, 9.3, 9.4_

  - [x] 2.5 Create BillNotificationHandler for push notifications
    - Create `lib/services/bill_notification_handler.dart` with FCM integration
    - Implement initialize() method to set up local notifications
    - Implement handleFcmMessage(message) method to process FCM messages
    - Implement _showNotification method for local notifications with different messages for APPROVED, PAID, and REJECTED statuses
    - Implement _onNotificationTapped method to navigate to bill detail screen
    - Handle notification permissions
    - _Requirements: 15.1, 15.2, 15.3, 15.4, 15.5_

- [~] 3. Checkpoint - Verify service layer implementation
  - Ensure all tests pass, ask the user if questions arise.

- [x] 4. Implement state management with Riverpod
  - [x] 4.1 Create BillProvider for state management
    - Create `lib/providers/bill_provider.dart` with BillState and BillNotifier classes
    - Implement BillState with bills list, isLoading, error, isOffline, and lastSyncTime fields
    - Implement BillNotifier with fetchPendingBills, fetchCompletedBills, and fetchBillHistory methods
    - Implement refresh() method for pull-to-refresh functionality
    - Implement sortBills(sortOption) method to sort bills by date or amount
    - Implement refreshBillStatus(billId) method for single bill status update
    - Handle loading states and error states appropriately
    - _Requirements: 1.1, 1.8, 2.1, 3.1, 9.4, 14.4_

  - [x] 4.2 Create provider definitions
    - Create billServiceProvider, billCacheServiceProvider, billNotifierProvider, billFilterProvider, and billSortProvider
    - Wire up dependencies between providers
    - Ensure officerId is available from currentOfficerIdProvider
    - _Requirements: 1.1, 2.1, 3.1_

- [x] 5. Implement reusable UI widgets
  - [x] 5.1 Create BillCardWidget
    - Create `lib/widgets/bill_card_widget.dart` to display bill summary in list views
    - Display visit type icon with appropriate color (bike for private, bus for public, swap for mixed)
    - Display status badge with color-coded status
    - Display bill ID (truncated), submission date, and reimbursement amount
    - Display exception indicator if bill has exceptions
    - Handle onTap callback to navigate to detail screen
    - _Requirements: 1.2, 1.4, 1.5, 2.2, 2.4, 2.5, 2.6, 10.1_

  - [x] 5.2 Create StatusTimelineWidget
    - Create `lib/widgets/status_timeline_widget.dart` to display chronological status history
    - Display each status change with icon, status name, timestamp, and source system
    - Display reviewer notes if available
    - Display payment reference if status is PAID
    - Use timeline UI with connecting lines between status entries
    - Display most recent status at the top
    - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7_

  - [x] 5.3 Create BillFilterBottomSheet
    - Create `lib/widgets/bill_filter_bottom_sheet.dart` for filtering bills
    - Implement date range filter section with preset options (Last 7 Days, Last 30 Days, Last 90 Days)
    - Implement status filter section with chips for each BillStatus
    - Implement visit type filter section with chips for each VisitType
    - Implement Clear All button to reset filters
    - Implement Apply Filters button to apply selected filters
    - Update billFilterProvider when filters are applied
    - _Requirements: 3.2, 3.3, 3.4, 3.5, 3.6, 3.8, 3.9_

  - [x] 5.4 Create DashboardBillSummaryWidget
    - Create `lib/widgets/dashboard_bill_summary_widget.dart` for dashboard integration
    - Display Pending Bills card with count and total amount
    - Display This Month card with total amount and bill count for current month
    - Display Last Payment card with date and amount of most recent payment
    - Handle navigation to appropriate screens when cards are tapped
    - Display zero values when no bills exist
    - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5, 8.6, 8.7, 8.8_

- [x] 6. Implement screen components
  - [x] 6.1 Create PendingBillsScreen
    - Create `lib/screens/bills/pending_bills_screen.dart` to display pending bills
    - Fetch pending bills using BillProvider.fetchPendingBills on screen load
    - Display bills in scrollable list using BillCardWidget
    - Implement pull-to-refresh functionality
    - Display loading indicator while fetching bills
    - Display empty state message when no pending bills exist
    - Handle navigation to BillDetailScreen when bill card is tapped
    - Display offline indicator when showing cached data
    - _Requirements: 1.1, 1.2, 1.3, 1.6, 1.7, 1.8, 13.2, 13.3_

  - [x] 6.2 Create CompletedBillsScreen
    - Create `lib/screens/bills/completed_bills_screen.dart` to display completed bills
    - Fetch completed bills using BillProvider.fetchCompletedBills on screen load
    - Display bills in scrollable list using BillCardWidget
    - Implement pull-to-refresh functionality
    - Display loading indicator while fetching bills
    - Display empty state message when no completed bills exist
    - Handle navigation to BillDetailScreen when bill card is tapped
    - Display payment reference for PAID bills
    - _Requirements: 2.1, 2.2, 2.3, 2.5, 2.6, 2.7, 2.8_

  - [x] 6.3 Create BillHistoryScreen
    - Create `lib/screens/bills/bill_history_screen.dart` to display all bills with filtering
    - Fetch bill history using BillProvider.fetchBillHistory on screen load
    - Display bills in scrollable list using BillCardWidget
    - Implement filter button to show BillFilterBottomSheet
    - Implement sort dropdown to change sort order
    - Display active filter count badge on filter button
    - Display bill count matching current filters
    - Implement search field for bill ID or visit ID search
    - Apply filters and sorting to displayed bills
    - Implement pull-to-refresh functionality
    - _Requirements: 3.1, 3.2, 3.7, 3.8, 3.9, 3.10, 14.1, 14.2, 14.3, 14.4, 14.6, 14.7_

  - [x] 6.4 Create BillDetailScreen with mode-specific views
    - Create `lib/screens/bills/bill_detail_screen.dart` as base detail screen
    - Fetch bill details using BillProvider when screen loads
    - Display bill header with visit type, status badge, and submission date
    - Display reimbursement amount prominently
    - Display StatusTimelineWidget for status history
    - Display exceptions section if bill has exceptions
    - Implement Export button to generate PDF
    - Conditionally render mode-specific detail sections based on visitType
    - _Requirements: 1.6, 2.7, 7.1, 10.2, 11.1_

  - [x] 6.5 Create PrivateBillDetailSection
    - Create `lib/widgets/private_bill_detail_section.dart` for private mode bill details
    - Display odometer distance used for reimbursement calculation
    - Display GPS distance for verification
    - Display variance percentage with color-coded indicator (green if ≤15%, red if >15%)
    - Display reimbursement calculation formula (odometer distance × ৳5.0/km)
    - Display final reimbursement amount
    - Display visit duration
    - Provide button to view ending odometer photo
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 4.7, 4.8, 4.9_

  - [x] 6.6 Create PublicBillDetailSection
    - Create `lib/widgets/public_bill_detail_section.dart` for public mode bill details
    - Display GPS distance for reference
    - Display travel cost entered by officer
    - Display reimbursement amount (100% of travel cost)
    - Display visit duration
    - Provide button to view receipt photo with full-screen zoom capability
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 5.6_

  - [x] 6.7 Create MixedBillDetailSection
    - Create `lib/widgets/mixed_bill_detail_section.dart` for mixed mode bill details
    - Display total odometer distance
    - Display total GPS distance (sum of all segments)
    - Display private segment GPS distance separately
    - Display public segment GPS distance separately
    - Display variance calculated against private segment only with color-coded indicator
    - Display private reimbursement calculation (private distance × ৳5.0/km)
    - Display public reimbursement calculation (public distance × ৳1.0/km or actual cost)
    - Display total reimbursement amount (sum of private and public)
    - Display count of private and public segments
    - Provide expandable section showing complete odometer history with mode switches
    - Provide button to view ending odometer photo
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 6.6, 6.7, 6.8, 6.9, 6.10, 6.11, 6.12, 6.13_

  - [x] 6.8 Create BillExceptionSection
    - Create `lib/widgets/bill_exception_section.dart` to display exceptions
    - Display exception type and reason for each exception
    - Display actual variance value and acceptable threshold for HIGH_VARIANCE exceptions
    - Display actual duration and minimum required for SHORT_VISIT exceptions
    - Display entered cost and expected range for UNUSUAL_COST exceptions
    - Display reviewer notes if available
    - _Requirements: 10.2, 10.3, 10.4, 10.5, 10.6, 10.7, 10.8_

- [~] 7. Checkpoint - Verify UI implementation
  - Ensure all tests pass, ask the user if questions arise.

- [x] 8. Integrate dashboard bill summary
  - [x] 8.1 Add DashboardBillSummaryWidget to DashboardScreen
    - Import DashboardBillSummaryWidget in `lib/screens/dashboard/dashboard_screen.dart`
    - Add widget to dashboard layout in appropriate position
    - Ensure BillProvider is initialized when dashboard loads
    - Test navigation from summary cards to bill screens
    - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5, 8.6, 8.7_

- [ ] 9. Implement offline support and data validation
  - [-] 9.1 Add offline indicators to all bill screens
    - Display offline badge when showing cached data
    - Display last sync timestamp
    - Display warning when cached data is older than 24 hours
    - Handle no internet connection message when attempting to refresh offline
    - _Requirements: 13.3, 13.4, 13.6, 13.7_

  - [x] 9.2 Implement data validation in BillService
    - Validate required fields are present when receiving bill data from API
    - Validate reimbursement amount is positive
    - Validate odometer distance is greater than zero for private and mixed modes
    - Validate GPS distance is greater than zero for all bill types
    - Validate variance calculation is correct
    - Validate status timeline entries are in chronological order
    - Display error messages for validation failures
    - _Requirements: 12.1, 12.2, 12.3, 12.4, 12.5, 12.6, 12.7, 12.8_

- [ ] 10. Implement notification system
  - [-] 10.1 Set up Firebase Cloud Messaging
    - Configure FCM in Android and iOS projects
    - Request notification permissions on first launch
    - Handle permission denial gracefully
    - Store notification preferences
    - _Requirements: 15.5, 15.6, 15.7_

  - [~] 10.2 Wire up notification handler
    - Initialize BillNotificationHandler in app startup
    - Register FCM message handler to call BillNotificationHandler.handleFcmMessage
    - Implement navigation to BillDetailScreen when notification is tapped
    - Test notifications for APPROVED, PAID, and REJECTED status changes
    - _Requirements: 15.1, 15.2, 15.3, 15.4_

- [x] 11. Add navigation routes
  - [x] 11.1 Register bill management routes
    - Add routes for /bills/pending, /bills/completed, /bills/history, and /bills/:billId in app router
    - Ensure proper navigation from dashboard summary cards
    - Ensure proper navigation from notification taps
    - Test deep linking to bill detail screen
    - _Requirements: 1.6, 2.7, 8.5, 8.6, 8.7, 15.4_

- [x] 12. Implement PDF export functionality
  - [x] 12.1 Test PDF generation and download
    - Test exportBillAsPdf method with sample bill data
    - Verify PDF contains all bill details including visit information, distance breakdown, reimbursement calculation, and status timeline
    - Test download to device storage
    - Test success message with open/share options
    - Test error handling when PDF generation fails
    - Display loading indicator during PDF generation
    - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5, 11.6, 11.7_

- [ ] 13. Final integration and testing
  - [x] 13.1 Test end-to-end bill viewing flow
    - Test viewing pending bills from dashboard
    - Test viewing completed bills
    - Test viewing bill history with filters
    - Test viewing bill details for all visit types (private, public, mixed)
    - Test status timeline display
    - Test exception display
    - _Requirements: 1.1, 2.1, 3.1, 4.1, 5.1, 6.1, 7.1, 10.1_

  - [~] 13.2 Test offline functionality
    - Test viewing cached bills when offline
    - Test offline indicator display
    - Test automatic sync when connectivity is restored
    - Test cache timestamp display
    - Test outdated data warning
    - _Requirements: 13.1, 13.2, 13.3, 13.4, 13.5, 13.6, 13.7_

  - [~] 13.3 Test notification flow
    - Test receiving push notifications for status changes
    - Test notification tap navigation to bill detail
    - Test notification permissions
    - _Requirements: 15.1, 15.2, 15.3, 15.4, 15.5, 15.6, 15.7_

  - [x] 13.4 Test filtering and sorting
    - Test date range filters
    - Test status filters
    - Test visit type filters
    - Test search functionality
    - Test multiple filters simultaneously
    - Test clearing filters
    - Test sorting by date and amount
    - _Requirements: 3.2, 3.3, 3.4, 3.5, 3.6, 3.7, 3.8, 3.9, 14.1, 14.2, 14.3, 14.4, 14.5, 14.6, 14.7_

- [~] 14. Final checkpoint - Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- All tasks involve writing, modifying, or testing code for the bill management feature
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation at key milestones
- The implementation follows the existing app architecture using Flutter, Riverpod, Hive, and Dio
- Service layer handles API communication with offline fallback to cached data
- UI components are reusable and follow existing app design patterns
- Mode-specific detail views adapt to show relevant information for Private, Public, and Mixed mode bills
- Notification system integrates with Firebase Cloud Messaging for real-time status updates
- PDF export functionality allows officers to save bill records for personal accounting

## Task Dependency Graph

```json
{
  "waves": [
    { "id": 0, "tasks": ["1"] },
    { "id": 1, "tasks": ["2.1", "2.2"] },
    { "id": 2, "tasks": ["2.3", "2.4", "2.5"] },
    { "id": 3, "tasks": ["4.1"] },
    { "id": 4, "tasks": ["4.2", "5.1", "5.2", "5.3", "5.4"] },
    { "id": 5, "tasks": ["6.1", "6.2", "6.3"] },
    { "id": 6, "tasks": ["6.4"] },
    { "id": 7, "tasks": ["6.5", "6.6", "6.7", "6.8"] },
    { "id": 8, "tasks": ["8.1", "9.1", "9.2"] },
    { "id": 9, "tasks": ["10.1"] },
    { "id": 10, "tasks": ["10.2", "11.1"] },
    { "id": 11, "tasks": ["12.1"] },
    { "id": 12, "tasks": ["13.1", "13.2", "13.3", "13.4"] }
  ]
}
```
