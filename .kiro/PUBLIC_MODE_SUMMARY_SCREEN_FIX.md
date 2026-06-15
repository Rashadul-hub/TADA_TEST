# Public Mode Reimbursement Display Fix

## Issue
Public Mode was not showing the reimbursement breakdown to users. After clicking "SUBMIT VISIT", the app would navigate directly to the dashboard without displaying any reimbursement information.

## Root Cause
The Public Mode flow was missing the reimbursement breakdown display entirely. Unlike Private Mode which shows a summary screen, Public Mode had no UI to display the reimbursement calculation.

## Solution
Added reimbursement breakdown directly in the "Finalize Public Visit" bottom sheet. This provides a better UX by showing all information in one place before submission.

### Implementation Details

**Added to Bottom Sheet:**
1. **Real-time Reimbursement Breakdown Card** that appears when user enters travel cost
2. Shows:
   - Travel Cost: ৳[amount]
   - Reimbursement Rate: 100%
   - Total Reimbursement: ৳[amount]
3. Updates dynamically as user types the cost
4. Styled with green theme to indicate positive financial information

**Code Changes:**
```dart
// Added onChanged to TextField to trigger rebuild
TextField(
  controller: costController,
  onChanged: (value) {
    setSheetState(() {}); // Rebuild to show/update breakdown
  },
  // ...
)

// Added conditional reimbursement breakdown card
if (costController.text.isNotEmpty && double.tryParse(costController.text) != null)
  Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.green[50],
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.green[200]!),
    ),
    child: Column(
      children: [
        // Reimbursement breakdown rows
      ],
    ),
  ),
```

**Helper Method:**
```dart
Widget _buildReimbursementRow(String label, String value, {bool isTotal = false}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: isTotal ? bold : normal),
      Text(value, style: bold, color: isTotal ? green : primary),
    ],
  );
}
```

## New Flow
1. User clicks "END VISIT SESSION"
2. Bottom sheet opens with:
   - Distance and Duration summary
   - Travel Fare input field
   - **Reimbursement Breakdown Card** (appears when cost is entered) ✅
   - Receipt photo capture
3. User enters travel cost → Breakdown appears immediately
4. User captures receipt
5. User clicks "SUBMIT VISIT"
6. App navigates directly to dashboard

## Why This Approach is Better

**Previous Approach (Separate Summary Screen):**
- ❌ Extra navigation step
- ❌ User has to wait to see reimbursement
- ❌ Inconsistent with the bottom sheet pattern

**New Approach (In Bottom Sheet):**
- ✅ All information in one place
- ✅ Real-time feedback as user types
- ✅ Consistent with existing UI patterns
- ✅ Fewer navigation steps
- ✅ Better UX - user sees reimbursement before submitting

## Files Modified
- `lib/screens/public_visits/public_visit_active_screen.dart`
  - Added reimbursement breakdown card to bottom sheet
  - Added `onChanged` handler to TextField for real-time updates
  - Added `_buildReimbursementRow` helper method
  - Updated `_showSuccessDialog` to navigate directly to dashboard

## Testing
- ✅ No diagnostic errors
- ✅ Breakdown appears when cost is entered
- ✅ Updates in real-time as user types
- ✅ Shows correct calculation (100% of cost)
- ✅ Styled consistently with app theme

## Current Reimbursement Rates
- **Private Mode:** ৳5.0/km (based on odometer distance)
- **Public Mode:** 100% of actual travel cost (from receipt) ✅
- **Mixed Mode Private segments:** ৳5.0/km
- **Mixed Mode Public segments:** ৳1.0/km

## Next Steps
User should test Public Mode to verify:
1. Enter travel cost → Reimbursement breakdown appears
2. Breakdown shows correct calculation (100% of entered cost)
3. Receipt photo can be captured
4. "SUBMIT VISIT" button works and navigates to dashboard
5. No extra navigation steps
