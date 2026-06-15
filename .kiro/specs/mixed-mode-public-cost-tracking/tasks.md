# Implementation Plan: Mixed Mode Public Cost Tracking

## Overview

This implementation adds multiple itemized public transport cost tracking to both Public Mode and Mixed Mode visits. Officers can enter multiple cost entries (bus fare, rickshaw, CNG, etc.) with descriptions and receive 100% reimbursement of actual expenses. This replaces the single cost input in Public Mode and the ৳1.0/km GPS-based reimbursement for Mixed Mode public segments.

## Tasks

- [x] 1. Create PublicSegmentCost data model
  - Create `lib/models/public_segment_cost.dart` with id, amount, description, timestamp fields
  - Implement JSON serialization (toJson) and deserialization (fromJson)
  - Implement copyWith method for immutability
  - Add validation: amount must be positive, description must be non-empty
  - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 1.6_

- [x] 2. Create PublicCostEntryWidget (reusable component)
  - [x] 2.1 Create widget structure and state management
    - Create `lib/widgets/public_cost_entry_widget.dart`
    - Accept initialCosts list and onCostsChanged callback
    - Manage local state for cost entries list
    - Implement add/remove cost entry logic
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3A.1, 3A.2, 3A.3, 3A.4, 3B.1, 3B.2, 3B.3, 3B.4_

  - [x] 2.2 Implement cost entry form UI
    - Add amount TextField with numeric keyboard
    - Add description TextField with text keyboard
    - Add "Add Cost" button with validation
    - Add "Cancel" button to hide form
    - Display "Add Travel Cost" button when form hidden
    - _Requirements: 3.5, 3.6, 3.7, 7.1, 7.2, 7.3, 7.4_

  - [x] 2.3 Implement cost list display
    - Display all cost entries with description and amount
    - Show running total of all costs
    - Add remove button for each cost entry
    - Display entries in chronological order
    - Handle empty state (no costs added)
    - _Requirements: 3.5, 3.6, 3.7, 7.5, 7.6, 7.7_

  - [x] 2.4 Add validation and error handling
    - Validate amount is positive number greater than zero
    - Validate description is non-empty string
    - Show error notification for invalid amount
    - Show error notification for empty description
    - Clear input fields after successful add
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5_

- [x] 3. Update VisitSegment model to store costs
  - Add `publicCosts` field as List<PublicSegmentCost> with empty list default
  - Add computed property `totalPublicCost` that sums all cost amounts
  - Update copyWith method to include publicCosts parameter
  - Update toJson to serialize publicCosts list and totalPublicCost
  - Update fromJson to deserialize publicCosts list
  - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5_

- [x] 4. Update Visit model for total cost calculation
  - Add computed property `totalPublicTransportCost` for Public Mode (single value)
  - For Mixed Mode, compute total by summing all public segment costs
  - Handle both Public Mode (single cost) and Mixed Mode (segment costs)
  - _Requirements: 6.1, 6.4, 6.5, 6.6_

- [x] 5. Integrate cost entry in Public Mode end visit dialog
  - [x] 5.1 Replace single cost TextField with PublicCostEntryWidget
    - Update `_showEndVisitBottomSheet()` in `public_visit_active_screen.dart`
    - Remove existing "Travel Fare" TextField
    - Add PublicCostEntryWidget with state management
    - Store costs in local state variable
    - _Requirements: 3A.1, 3A.2, 3A.3, 3A.4, 3A.8_

  - [x] 5.2 Update reimbursement breakdown display
    - Show all cost entries with descriptions in breakdown card
    - Display individual cost amounts
    - Show 100% reimbursement rate
    - Display total reimbursement equal to total cost
    - Handle zero costs case (show ৳0.00)
    - _Requirements: 5A.1, 5A.2, 5A.3, 5A.4, 5A.5, 5A.6, 5A.7_

  - [x] 5.3 Update visit submission to include costs
    - Pass cost entries to `completePublicVisit()` method
    - Store costs in Visit model
    - Include costs in backend payload
    - _Requirements: 3A.9, 9.1, 9.2_

- [ ] 6. Integrate cost entry in Mixed Mode PUBLIC→PRIVATE switch dialog
  - [x] 6.1 Add PublicCostEntryWidget to switch dialog
    - Update `_showSwitchToPrivateDialog()` in `mixed_mode_active_screen.dart`
    - Add PublicCostEntryWidget below odometer input
    - Store costs in local state variable
    - _Requirements: 3.1, 3.2, 3.3, 3.4_

  - [x] 6.2 Update segment creation with costs
    - Pass cost entries when creating public segment
    - Store costs in VisitSegment model
    - Associate costs with correct segment
    - _Requirements: 3.8, 8.1, 8.2, 8.4_

- [ ] 7. Add end visit in PUBLIC mode dialog for Mixed Mode
  - [x] 7.1 Create `_showEndVisitInPublicModeDialog()` method
    - Request ending odometer reading
    - Add PublicCostEntryWidget for cost entry
    - Validate odometer and costs
    - _Requirements: 3B.1, 3B.2, 3B.3, 3B.4, 3B.8_

  - [x] 7.2 Handle visit end in PUBLIC mode
    - Close public segment with costs
    - Store costs in final segment
    - Navigate to segment summary screen
    - _Requirements: 3B.9, 3B.10_

  - [x] 7.3 Update `_handleEnd()` to detect current mode
    - Check if current mode is PUBLIC
    - Show appropriate dialog (odometer + costs vs odometer only)
    - Handle both PUBLIC and PRIVATE end scenarios
    - _Requirements: 3B.1, 3B.9, 3B.10_

- [ ] 8. Update MixedModeSegmentSummaryScreen to display costs
  - [x] 8.1 Add public cost breakdown section
    - Create `_buildPublicCostBreakdown()` method
    - Display all public segments with their costs
    - Show cost entries per segment with descriptions
    - Display subtotal per segment
    - Show total of all public segment costs
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5_

  - [x] 8.2 Update reimbursement calculation display
    - Replace ৳1.0/km calculation with actual costs
    - Show "Public Reimbursement (Actual Costs)" label
    - Display 100% of total public costs
    - Keep private segment calculation (৳5.0/km)
    - Update total reimbursement calculation
    - _Requirements: 6.2, 6.3, 6.4, 6.5, 6.6, 6.7_

  - [x] 8.3 Handle zero costs display
    - Show ৳0.00 for segments with no cost entries
    - Display "No costs entered" message
    - _Requirements: 5.6, 6.7_

- [x] 9. Update ReimbursementBreakdownCard for cost entries
  - Add optional `costEntries` parameter to widget
  - Display cost entries section when provided
  - Show each cost with description and amount
  - Add divider between costs and other breakdown rows
  - Maintain existing breakdown row display
  - _Requirements: 5A.5_

- [x] 10. Update AppStateProvider for cost handling
  - Update `completePublicVisit()` to accept cost entries list
  - Update `completeMixedVisit()` to include segment costs
  - Store costs in Visit model before submission
  - Pass costs to backend payload builder
  - _Requirements: 9.1, 9.2, 9.3, 9.4_

- [x] 11. Update VisitPayloadBuilder for backend submission
  - Include publicCosts array in segment payload
  - Include totalPublicCost in segment payload
  - Serialize cost entries to JSON with ISO 8601 timestamps
  - Include cost data for both Public Mode and Mixed Mode visits
  - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_

- [x] 12. Update local database service for cost persistence
  - Store cost entries in local database with visit/segment
  - Restore cost entries when app restarts
  - Maintain cost data until visit submission completes
  - Handle storage failure with error notification
  - _Requirements: 10.1, 10.2, 10.3, 10.4_

- [x] 13. Checkpoint - Test Public Mode cost entry
  - Start Public Mode visit
  - Add multiple cost entries (bus, rickshaw, CNG)
  - Verify costs display in bottom sheet
  - Verify reimbursement calculation (100% of costs)
  - Submit visit and verify costs in payload
  - Ensure all tests pass, ask the user if questions arise.

- [x] 14. Checkpoint - Test Mixed Mode cost entry
  - Start Mixed Mode visit in PRIVATE
  - Switch to PUBLIC, then back to PRIVATE with costs
  - Verify costs stored per segment
  - Verify segment summary displays costs correctly
  - Verify reimbursement calculation per segment
  - Test ending visit in PUBLIC mode with costs
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- PublicCostEntryWidget is reusable across Public Mode and Mixed Mode dialogs
- Zero costs are allowed (defaults to ৳0.00 reimbursement)
- Validation occurs when adding cost entry, not on dialog submit
- Public segments receive 100% reimbursement of actual costs
- Private segments continue using ৳5.0/km rate
- Costs are stored per segment in Mixed Mode
- All cost entries include timestamp for audit trail
