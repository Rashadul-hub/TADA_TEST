# Requirements Document

## Introduction

This feature enables officers to track multiple public transport costs during both Public Mode visits and Mixed Mode visits. 

**Current Limitations:**
- **Public Mode**: Officers can only enter a single total cost, but may use multiple transport types (bus + rickshaw + CNG)
- **Mixed Mode**: Public segments are reimbursed at ৳1.0/km based on GPS distance, which does not reflect actual expenses

**Enhancement:**
This feature allows officers to enter multiple travel costs with descriptions (bus fare, rickshaw, CNG, etc.) and receive 100% reimbursement of actual costs. This applies to:
1. Standalone Public Mode visits (entire visit)
2. Public segments within Mixed Mode visits (per segment)

## Glossary

- **Public_Mode_Visit**: A standalone visit where the officer uses only public transportation
- **Mixed_Mode_Visit**: A visit where officers alternate between PRIVATE and PUBLIC transport modes
- **Public_Segment**: A portion of a Mixed Mode visit where the officer uses public transportation
- **Private_Segment**: A portion of a Mixed Mode visit where the officer uses private vehicle
- **Cost_Entry**: A single travel expense record containing amount and description
- **Mode_Switch_Dialog**: UI dialog displayed when switching between transport modes in Mixed Mode
- **End_Visit_Dialog**: UI dialog displayed when ending a Public Mode visit
- **Segment_Summary**: Screen displaying all segments and reimbursement calculations (Mixed Mode)
- **Visit_Summary**: Screen displaying visit details and reimbursement (Public Mode)
- **Cost_Entry_UI**: User interface for adding travel cost entries
- **Reimbursement_Calculator**: Component that calculates total reimbursement amounts

## Requirements

### Requirement 1: Cost Entry Data Model

**User Story:** As a developer, I want a structured data model for public segment costs, so that cost information can be stored and processed consistently.

#### Acceptance Criteria

1. THE Public_Segment_Cost_Model SHALL contain an identifier field
2. THE Public_Segment_Cost_Model SHALL contain an amount field storing positive decimal values
3. THE Public_Segment_Cost_Model SHALL contain a description field storing text
4. THE Public_Segment_Cost_Model SHALL contain a timestamp field
5. THE Public_Segment_Cost_Model SHALL provide JSON serialization capability
6. THE Public_Segment_Cost_Model SHALL provide JSON deserialization capability

### Requirement 2: Visit Segment Cost Storage

**User Story:** As a developer, I want visit segments to store multiple cost entries, so that all public transport expenses can be tracked per segment.

#### Acceptance Criteria

1. THE Visit_Segment_Model SHALL contain a list field for storing Public_Segment_Cost instances
2. THE Visit_Segment_Model SHALL calculate total cost from all cost entries
3. WHEN a Public_Segment is created, THE Visit_Segment_Model SHALL initialize an empty cost list
4. THE Visit_Segment_Model SHALL serialize cost entries to JSON format
5. THE Visit_Segment_Model SHALL deserialize cost entries from JSON format

### Requirement 3: Cost Entry Input Interface (Mixed Mode)

**User Story:** As an officer, I want to add multiple travel costs when switching from PUBLIC to PRIVATE mode in Mixed Mode, so that I can accurately report all public transport expenses for that segment.

#### Acceptance Criteria

1. WHEN switching from PUBLIC to PRIVATE mode in Mixed Mode, THE Mode_Switch_Dialog SHALL display the Cost_Entry_UI
2. THE Cost_Entry_UI SHALL provide an input field for amount in BDT
3. THE Cost_Entry_UI SHALL provide an input field for description
4. THE Cost_Entry_UI SHALL provide an action to add a cost entry
5. THE Cost_Entry_UI SHALL display all added cost entries with amount and description
6. THE Cost_Entry_UI SHALL display a running total of all cost entries
7. THE Cost_Entry_UI SHALL provide an action to remove individual cost entries
8. WHEN the officer submits the dialog, THE System SHALL store all cost entries with the Public_Segment

### Requirement 3B: Cost Entry Input When Ending Visit in PUBLIC Mode (Mixed Mode)

**User Story:** As an officer, I want to add multiple travel costs when ending a Mixed Mode visit while in PUBLIC mode, so that I can accurately report all public transport expenses for the final segment.

#### Acceptance Criteria

1. WHEN ending a Mixed Mode visit while in PUBLIC mode, THE End_Visit_Dialog SHALL display the Cost_Entry_UI
2. THE Cost_Entry_UI SHALL provide an input field for amount in BDT
3. THE Cost_Entry_UI SHALL provide an input field for description
4. THE Cost_Entry_UI SHALL provide an action to add a cost entry
5. THE Cost_Entry_UI SHALL display all added cost entries with amount and description
6. THE Cost_Entry_UI SHALL display a running total of all cost entries
7. THE Cost_Entry_UI SHALL provide an action to remove individual cost entries
8. THE End_Visit_Dialog SHALL also collect the ending odometer reading
9. WHEN the officer submits the dialog, THE System SHALL store all cost entries with the final Public_Segment
10. THE System SHALL close the public segment before ending the visit

### Requirement 3A: Cost Entry Input Interface (Public Mode)

**User Story:** As an officer, I want to add multiple travel costs when ending a Public Mode visit, so that I can accurately report all public transport expenses used during the entire visit.

#### Acceptance Criteria

1. WHEN ending a Public Mode visit, THE End_Visit_Dialog SHALL display the Cost_Entry_UI
2. THE Cost_Entry_UI SHALL provide an input field for amount in BDT
3. THE Cost_Entry_UI SHALL provide an input field for description
4. THE Cost_Entry_UI SHALL provide an action to add a cost entry
5. THE Cost_Entry_UI SHALL display all added cost entries with amount and description
6. THE Cost_Entry_UI SHALL display a running total of all cost entries
7. THE Cost_Entry_UI SHALL provide an action to remove individual cost entries
8. THE Cost_Entry_UI SHALL replace the single "Travel Fare" input field
9. WHEN the officer submits the dialog, THE System SHALL store all cost entries with the Public_Mode_Visit

### Requirement 4: Cost Entry Validation

**User Story:** As a system, I want to validate cost entries, so that only valid data is stored.

#### Acceptance Criteria

1. WHEN an officer enters an amount, THE System SHALL verify the amount is a positive number
2. WHEN an officer enters an amount, THE System SHALL verify the amount is greater than zero
3. WHEN an officer enters a description, THE System SHALL verify the description is not empty
4. IF the amount is invalid, THEN THE System SHALL display an error message and prevent adding the entry
5. IF the description is empty, THEN THE System SHALL display an error message and prevent adding the entry
6. THE System SHALL allow submitting the dialog with zero cost entries

### Requirement 5: Cost Display in Segment Summary (Mixed Mode)

**User Story:** As an officer, I want to see all public segment costs in the Mixed Mode segment summary screen, so that I can verify my expense entries before submission.

#### Acceptance Criteria

1. WHEN the Segment_Summary displays public segments, THE System SHALL show all cost entries for each segment
2. FOR EACH cost entry, THE Segment_Summary SHALL display the description
3. FOR EACH cost entry, THE Segment_Summary SHALL display the amount in BDT
4. THE Segment_Summary SHALL display the total cost per public segment
5. THE Segment_Summary SHALL display the sum of all public segment costs
6. WHERE a public segment has zero cost entries, THE Segment_Summary SHALL display ৳0.00 as the segment cost

### Requirement 5A: Cost Display in Visit Summary (Public Mode)

**User Story:** As an officer, I want to see all travel costs in the Public Mode bottom sheet, so that I can verify my expense entries before submission.

#### Acceptance Criteria

1. WHEN the End_Visit_Dialog displays in Public Mode, THE System SHALL show all cost entries
2. FOR EACH cost entry, THE End_Visit_Dialog SHALL display the description
3. FOR EACH cost entry, THE End_Visit_Dialog SHALL display the amount in BDT
4. THE End_Visit_Dialog SHALL display the total cost of all entries
5. THE Reimbursement_Breakdown_Card SHALL display all cost entries
6. THE Reimbursement_Breakdown_Card SHALL show 100% reimbursement rate
7. THE Reimbursement_Breakdown_Card SHALL display total reimbursement equal to total cost

### Requirement 6: Reimbursement Calculation Update

**User Story:** As an officer, I want public transport reimbursement calculated from actual costs in both Public Mode and Mixed Mode, so that I receive accurate compensation for all public transport expenses.

#### Acceptance Criteria

1. FOR Public Mode visits, THE Reimbursement_Calculator SHALL calculate reimbursement as 100% of total actual costs
2. FOR Mixed Mode private segments, THE Reimbursement_Calculator SHALL calculate reimbursement as distance multiplied by ৳5.0 per kilometer
3. FOR Mixed Mode public segments, THE Reimbursement_Calculator SHALL calculate reimbursement as 100% of total actual costs
4. FOR Mixed Mode visits, THE Reimbursement_Calculator SHALL sum all private segment reimbursements
5. FOR Mixed Mode visits, THE Reimbursement_Calculator SHALL sum all public segment reimbursements
6. THE Reimbursement_Calculator SHALL calculate total reimbursement as the sum of all segment reimbursements
7. WHERE a public segment or visit has zero cost entries, THE Reimbursement_Calculator SHALL use ৳0.00 for that segment or visit

### Requirement 7: Cost Entry User Experience

**User Story:** As an officer, I want an intuitive cost entry interface, so that I can quickly add expenses without confusion.

#### Acceptance Criteria

1. THE Cost_Entry_UI SHALL use numeric keyboard for amount input
2. THE Cost_Entry_UI SHALL use text keyboard for description input
3. WHEN an officer adds a cost entry, THE System SHALL clear the input fields
4. WHEN an officer adds a cost entry, THE System SHALL update the running total within 100 milliseconds
5. THE Cost_Entry_UI SHALL display cost entries in chronological order
6. THE Cost_Entry_UI SHALL use consistent styling with existing application design patterns
7. THE Cost_Entry_UI SHALL provide visual feedback when adding or removing cost entries

### Requirement 8: Multiple Public Segments Support

**User Story:** As an officer, I want to track costs separately for each public segment, so that expenses are associated with the correct travel period.

#### Acceptance Criteria

1. WHEN an officer completes multiple public segments, THE System SHALL store cost entries separately for each segment
2. THE Segment_Summary SHALL display costs grouped by segment
3. THE Reimbursement_Calculator SHALL calculate reimbursement per segment
4. THE System SHALL maintain cost entry order within each segment
5. WHERE an officer switches modes multiple times, THE System SHALL associate costs with the correct public segment

### Requirement 9: Backend Data Submission

**User Story:** As a developer, I want public segment costs included in backend submissions, so that the server can process reimbursement requests.

#### Acceptance Criteria

1. WHEN submitting a Mixed Mode visit, THE System SHALL include all cost entries in the payload
2. THE System SHALL serialize cost entries to JSON format matching backend schema
3. FOR EACH public segment, THE System SHALL include the cost entry list
4. FOR EACH public segment, THE System SHALL include the calculated total cost
5. THE System SHALL include cost entry timestamps in ISO 8601 format

### Requirement 10: Cost Entry Persistence

**User Story:** As an officer, I want my cost entries saved locally, so that data is not lost if the app closes unexpectedly.

#### Acceptance Criteria

1. WHEN an officer adds cost entries, THE System SHALL persist them to local storage
2. WHEN the app restarts, THE System SHALL restore all cost entries for active visits
3. THE System SHALL maintain cost entry data until visit submission completes
4. IF local storage fails, THEN THE System SHALL display an error message and prevent mode switching

