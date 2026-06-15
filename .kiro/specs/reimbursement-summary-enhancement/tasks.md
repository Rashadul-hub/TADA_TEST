# Implementation Plan: Reimbursement Summary Enhancement

## Overview

This implementation adds reimbursement breakdown displays to Private and Public mode summary screens by creating a reusable widget, integrating it into both screens, and removing unused code files. The approach ensures visual consistency across all visit modes while maintaining clean, DRY code.

## Tasks

- [x] 1. Create reusable ReimbursementBreakdownCard widget
  - Create `lib/widgets/reimbursement_breakdown_card.dart`
  - Implement `ReimbursementRow` data class with label, value, and optional valueColor
  - Implement `ReimbursementBreakdownCard` widget with rows and totalAmount parameters
  - Match styling from Mixed mode: Card elevation 0, border radius 16, border color AppUtils.border
  - Use padding of 20, title style titleSmall with bold weight
  - Display rows with label/value pairs, secondary text color for labels, bold values
  - Add divider before total row
  - Display total with bold bodyMedium style and primary color
  - _Requirements: 1.1, 1.6, 2.5, 7.1, 7.2, 7.3, 7.4, 7.5, 7.6_

- [x] 2. Integrate ReimbursementBreakdownCard into Private mode summary screen
  - Open `lib/screens/private_visits/private_visit_summary_screen.dart`
  - Import `../../widgets/reimbursement_breakdown_card.dart`
  - Add ReimbursementBreakdownCard after the details card with 24px spacing
  - Create rows array with odometer distance (2 decimal places) and rate "৳5.0/km"
  - Calculate totalAmount as `odometerDistance * 5.0`
  - Ensure card displays before the submit button
  - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5_

- [x] 3. Integrate ReimbursementBreakdownCard into Public mode summary screen
  - Open `lib/screens/public_visits/public_visit_summary_screen.dart`
  - Import `../../widgets/reimbursement_breakdown_card.dart`
  - Add ReimbursementBreakdownCard after the details card with 24px spacing
  - Create rows array with travel cost (2 decimal places) and rate "100%"
  - Set totalAmount equal to the travel cost
  - Ensure card displays before the submit button
  - _Requirements: 2.1, 2.2, 2.3, 2.4_

- [x] 4. Checkpoint - Verify reimbursement displays
  - Ensure all tests pass, ask the user if questions arise.

- [x] 5. Delete unused service files
  - Delete `lib/services/rate_config_service.dart`
  - Check if `lib/services/analytics/rate_config_service.dart` exists and delete if present
  - Search for any import statements referencing "rate_config_service.dart" and remove them
  - Search for any import statements referencing "RateConfigService" and remove them
  - _Requirements: 3.1, 3.2, 3.3, 3.4_

- [x] 6. Delete unused screen files and clean up routes
  - Delete `lib/screens/submissions/submission_review_screen.dart`
  - Search for import statements referencing "submission_review_screen.dart" and remove them
  - Search for import statements referencing "SubmissionReviewScreen" and remove them
  - Open `lib/config/routes.dart` and remove any route definitions for "/submission-review" or "SubmissionReviewScreen"
  - _Requirements: 4.1, 4.2, 4.3, 4.4_

- [x] 7. Delete unused test files
  - Check if test file exists for rate_config_service and delete if present
  - Check if test file exists for submission_review_screen and delete if present
  - _Requirements: 5.1, 5.2_

- [x] 8. Verify application builds successfully
  - Run `flutter analyze` to check for errors
  - Verify zero import errors reported
  - Verify zero reference errors reported
  - Verify all route definitions resolve correctly
  - _Requirements: 6.1, 6.2, 6.3, 6.4_

- [x] 9. Final checkpoint - Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- The design uses Dart/Flutter, so all implementation will be in Dart
- Private mode rate: ₹5.0/km (hardcoded)
- Public mode rate: 100% of actual cost (hardcoded)
- Visual consistency is critical - all cards must match Mixed mode styling exactly
- No property-based tests needed as this is a UI enhancement feature
- All file deletions must be followed by import cleanup to prevent build errors
