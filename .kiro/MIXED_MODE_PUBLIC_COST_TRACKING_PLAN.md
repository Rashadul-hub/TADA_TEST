# Mixed Mode Public Segment Cost Tracking - Implementation Plan

## Current Situation

From the logs, I can see:
- Mixed Mode starts in PRIVATE
- User switches to PUBLIC (logs show: "SWITCHING TO PUBLIC MODE")
- User switches back to PRIVATE (logs show: "SWITCHING TO PRIVATE MODE")
- Currently, NO travel costs are being captured for public segments

## Requirement

When officers switch to PUBLIC mode during a Mixed Mode visit, they need to input **travel costs** for those public segments with descriptions.

### Key Points:
1. **Multiple Cost Entries**: Each public segment can have multiple costs (e.g., bus + rickshaw)
2. **Description Required**: Each cost needs a description (e.g., "Bus fare", "Rickshaw", "CNG")
3. **Per-Segment Tracking**: Costs are associated with specific public segments
4. **Reimbursement Calculation**: Public segment costs are 100% reimbursable (not per-km)

## Current Flow

**When switching from PRIVATE → PUBLIC:**
1. User clicks "Switch to PUBLIC Mode" button
2. Dialog opens asking for:
   - Current location (auto-fetched)
   - Destination location (search)
   - Last odometer reading
3. User submits → Starts public segment

**When switching from PUBLIC → PRIVATE:**
1. User clicks "Switch to PRIVATE Mode" button
2. Dialog opens asking for:
   - Current odometer reading
3. User submits → Ends public segment, starts private segment

## Required Changes

### 1. Add Cost Input to PUBLIC → PRIVATE Switch Dialog

**Location**: `_showPrivateModeSetupDialog` method in `mixed_mode_active_screen.dart`

**Add UI Elements:**
```dart
// List of cost entries
List<PublicSegmentCost> costEntries = [];

// Add Cost Entry Button
// Cost Entry Form (appears when adding)
//   - Amount TextField (number input)
//   - Description TextField (text input)
//   - Add/Cancel buttons

// Display added costs as chips/cards
// Show total cost calculation
```

### 2. Create Data Model for Public Segment Costs

**New Model**: `lib/models/public_segment_cost.dart`

```dart
class PublicSegmentCost {
  final String id;
  final double amount;
  final String description;
  final DateTime timestamp;
  
  PublicSegmentCost({
    required this.id,
    required this.amount,
    required this.description,
    required this.timestamp,
  });
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'description': description,
    'timestamp': timestamp.toIso8601String(),
  };
}
```

### 3. Update Visit Segment Model

**File**: `lib/models/visit_segment.dart`

**Add field:**
```dart
class VisitSegment {
  // ... existing fields ...
  final List<PublicSegmentCost>? publicCosts; // NEW
  final double totalPublicCost; // NEW - calculated from publicCosts
  
  // ... rest of model ...
}
```

### 4. Update Segment Summary Screen

**File**: `lib/screens/mixed_visits/mixed_mode_segment_summary_screen.dart`

**Add section showing public costs:**
```dart
// Public Segment Costs Card (if any public segments)
if (hasPublicSegments) {
  Card(
    child: Column(
      children: [
        Text('Public Segment Costs'),
        ...publicCosts.map((cost) => 
          Row(
            children: [
              Text(cost.description),
              Text('৳${cost.amount}'),
            ],
          ),
        ),
        Divider(),
        Text('Total Public Cost: ৳${totalPublicCost}'),
      ],
    ),
  ),
}
```

### 5. Update Reimbursement Calculation

**Current Calculation:**
- Private segments: distance × ৳5.0/km
- Public segments: distance × ৳1.0/km

**New Calculation:**
- Private segments: distance × ৳5.0/km (unchanged)
- Public segments: **100% of actual costs** (from cost entries)

## UI Design

### PUBLIC → PRIVATE Switch Dialog (Enhanced)

```
┌─────────────────────────────────────────┐
│  🔄 Switch to PRIVATE Mode              │
├─────────────────────────────────────────┤
│                                         │
│  Current Odometer Reading (km)          │
│  ┌───────────────────────────────────┐ │
│  │ 4523.79                           │ │
│  └───────────────────────────────────┘ │
│                                         │
│  ┌───────────────────────────────────┐ │
│  │ 💰 Public Segment Travel Costs    │ │ ← NEW!
│  │                                   │ │
│  │  ┌─────────────────────────────┐ │ │
│  │  │ + Add Travel Cost           │ │ │
│  │  └─────────────────────────────┘ │ │
│  │                                   │ │
│  │  📝 Bus fare          ৳120.00    │ │
│  │  📝 Rickshaw          ৳50.00     │ │
│  │  ─────────────────────────────   │ │
│  │  Total:               ৳170.00    │ │
│  └───────────────────────────────────┘ │
│                                         │
│  ┌───────────────────────────────────┐ │
│  │       SWITCH TO PRIVATE           │ │
│  └───────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

### Add Cost Entry Dialog

```
┌─────────────────────────────────────────┐
│  💰 Add Travel Cost                     │
├─────────────────────────────────────────┤
│                                         │
│  Amount (BDT)                           │
│  ┌───────────────────────────────────┐ │
│  │ 120                               │ │
│  └───────────────────────────────────┘ │
│                                         │
│  Description                            │
│  ┌───────────────────────────────────┐ │
│  │ Bus fare                          │ │
│  └───────────────────────────────────┘ │
│                                         │
│  ┌─────────────┐  ┌─────────────────┐ │
│  │   CANCEL    │  │      ADD        │ │
│  └─────────────┘  └─────────────────┘ │
└─────────────────────────────────────────┘
```

## Implementation Steps

1. ✅ Create `PublicSegmentCost` model
2. ✅ Update `VisitSegment` model to include costs
3. ✅ Add cost entry UI to `_showPrivateModeSetupDialog`
4. ✅ Store costs when creating public segment
5. ✅ Display costs in segment summary screen
6. ✅ Update reimbursement calculation to use actual costs
7. ✅ Test with multiple public segments

## Testing Scenarios

1. **Single Public Segment with One Cost**
   - Start PRIVATE → Switch to PUBLIC → Add one cost (Bus ৳120) → Switch to PRIVATE
   - Expected: Reimbursement shows ৳120 for public segment

2. **Single Public Segment with Multiple Costs**
   - Start PRIVATE → Switch to PUBLIC → Add costs (Bus ৳120, Rickshaw ৳50) → Switch to PRIVATE
   - Expected: Reimbursement shows ৳170 total for public segment

3. **Multiple Public Segments**
   - PRIVATE → PUBLIC (Bus ৳120) → PRIVATE → PUBLIC (CNG ৳80) → PRIVATE
   - Expected: Reimbursement shows ৳200 total for all public segments

4. **No Costs Entered**
   - Switch to PUBLIC → Switch to PRIVATE without adding costs
   - Expected: Public segment reimbursement = ৳0.00

## Current Reimbursement Rates

- **Private Mode (standalone):** ৳5.0/km
- **Public Mode (standalone):** 100% of travel cost
- **Mixed Mode Private segments:** ৳5.0/km
- **Mixed Mode Public segments:** 100% of actual costs (NEW) ✅

## Files to Modify

1. `lib/models/public_segment_cost.dart` (NEW)
2. `lib/models/visit_segment.dart` (UPDATE)
3. `lib/screens/mixed_visits/mixed_mode_active_screen.dart` (UPDATE - add cost UI)
4. `lib/screens/mixed_visits/mixed_mode_segment_summary_screen.dart` (UPDATE - display costs)
5. `lib/screens/mixed_visits/mixed_mode_verification_screen.dart` (UPDATE - if needed)

## Notes

- This aligns Mixed Mode public segments with standalone Public Mode (100% reimbursement)
- Officers can now accurately track all public transport costs during mixed visits
- The ৳1.0/km rate for public segments is replaced with actual cost tracking
- This provides better accountability and accurate reimbursement
