# Requirements Document

## Introduction

This feature enhances the Private and Public mode summary screens to display reimbursement breakdowns before submission, matching the existing Mixed mode functionality. Officers need to see the bill amounts they will receive before submitting visits to the BI system. Additionally, this feature removes unused code files that are not part of any active navigation flow.

## Glossary

- **Private_Mode_Summary_Screen**: The screen displayed after private visit verification showing visit details before BI submission
- **Public_Mode_Summary_Screen**: The screen displayed after public visit end showing visit details before BI submission
- **Mixed_Mode_Segment_Summary_Screen**: The existing screen that displays reimbursement breakdown for mixed mode visits
- **Reimbursement_Breakdown_Card**: A UI component displaying distance, rate, and total reimbursement amount
- **BI_System**: Backend Intelligence system that receives and processes visit submissions
- **Rate_Config_Service**: An unused service file containing rate configuration logic
- **Submission_Review_Screen**: An unused screen file not navigated to from any mode
- **Odometer_Distance**: Distance calculated from vehicle odometer readings (km)
- **Travel_Cost**: The actual cost paid for public transportation (BDT)
- **Private_Rate**: Reimbursement rate for private vehicle travel (₹5.0/km)
- **Public_Reimbursement_Rate**: Reimbursement percentage for public transport (100%)

## Requirements

### Requirement 1: Display Private Mode Reimbursement

**User Story:** As an officer, I want to see my reimbursement amount on the Private mode summary screen, so that I know the bill amount before submitting to BI.

#### Acceptance Criteria

1. WHEN the Private_Mode_Summary_Screen is displayed, THE System SHALL display a Reimbursement_Breakdown_Card
2. THE Reimbursement_Breakdown_Card SHALL display the Odometer_Distance in kilometers with 2 decimal places
3. THE Reimbursement_Breakdown_Card SHALL display the Private_Rate as "₹5.0/km"
4. THE Reimbursement_Breakdown_Card SHALL calculate total reimbursement as Odometer_Distance multiplied by Private_Rate
5. THE Reimbursement_Breakdown_Card SHALL display the total reimbursement in BDT with 2 decimal places
6. THE Reimbursement_Breakdown_Card SHALL use the same visual design as Mixed_Mode_Segment_Summary_Screen

### Requirement 2: Display Public Mode Reimbursement

**User Story:** As an officer, I want to see my reimbursement amount on the Public mode summary screen, so that I know the bill amount before submitting to BI.

#### Acceptance Criteria

1. WHEN the Public_Mode_Summary_Screen is displayed, THE System SHALL display a Reimbursement_Breakdown_Card
2. THE Reimbursement_Breakdown_Card SHALL display the Travel_Cost in BDT with 2 decimal places
3. THE Reimbursement_Breakdown_Card SHALL display the Public_Reimbursement_Rate as "100%"
4. THE Reimbursement_Breakdown_Card SHALL display total reimbursement equal to Travel_Cost
5. THE Reimbursement_Breakdown_Card SHALL use the same visual design as Mixed_Mode_Segment_Summary_Screen

### Requirement 3: Remove Unused Service Files

**User Story:** As a developer, I want unused service files removed from the codebase, so that the codebase remains clean and maintainable.

#### Acceptance Criteria

1. THE System SHALL delete the file at path "lib/services/rate_config_service.dart"
2. IF a file exists at path "lib/services/analytics/rate_config_service.dart", THEN THE System SHALL delete it
3. THE System SHALL remove all import statements referencing "rate_config_service.dart"
4. THE System SHALL remove all import statements referencing "RateConfigService"

### Requirement 4: Remove Unused Screen Files

**User Story:** As a developer, I want unused screen files removed from the codebase, so that the codebase remains clean and maintainable.

#### Acceptance Criteria

1. THE System SHALL delete the file at path "lib/screens/submissions/submission_review_screen.dart"
2. THE System SHALL remove all import statements referencing "submission_review_screen.dart"
3. THE System SHALL remove all import statements referencing "SubmissionReviewScreen"
4. IF route definitions reference "submission-review" or "SubmissionReviewScreen", THEN THE System SHALL remove those route definitions

### Requirement 5: Remove Unused Test Files

**User Story:** As a developer, I want unused test files removed from the codebase, so that the test suite remains relevant.

#### Acceptance Criteria

1. IF a test file exists for "rate_config_service.dart", THEN THE System SHALL delete it
2. IF a test file exists for "submission_review_screen.dart", THEN THE System SHALL delete it

### Requirement 6: Verify Application Build

**User Story:** As a developer, I want the application to build successfully after cleanup, so that I know no dependencies were broken.

#### Acceptance Criteria

1. WHEN all file deletions and modifications are complete, THE System SHALL compile without errors
2. THE System SHALL report zero import errors
3. THE System SHALL report zero reference errors
4. IF the application uses route definitions, THEN THE System SHALL validate all routes resolve correctly

### Requirement 7: Maintain Visual Consistency

**User Story:** As an officer, I want the reimbursement display to look consistent across all modes, so that the interface is familiar and easy to understand.

#### Acceptance Criteria

1. THE Private_Mode_Summary_Screen Reimbursement_Breakdown_Card SHALL use the same card elevation as Mixed_Mode_Segment_Summary_Screen
2. THE Private_Mode_Summary_Screen Reimbursement_Breakdown_Card SHALL use the same border radius as Mixed_Mode_Segment_Summary_Screen
3. THE Private_Mode_Summary_Screen Reimbursement_Breakdown_Card SHALL use the same text styles as Mixed_Mode_Segment_Summary_Screen
4. THE Public_Mode_Summary_Screen Reimbursement_Breakdown_Card SHALL use the same card elevation as Mixed_Mode_Segment_Summary_Screen
5. THE Public_Mode_Summary_Screen Reimbursement_Breakdown_Card SHALL use the same border radius as Mixed_Mode_Segment_Summary_Screen
6. THE Public_Mode_Summary_Screen Reimbursement_Breakdown_Card SHALL use the same text styles as Mixed_Mode_Segment_Summary_Screen
