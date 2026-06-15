# Design Document: Mixed Mode Public Cost Tracking

## Overview

This feature enables officers to track multiple public transport costs with descriptions during both Public Mode visits and Mixed Mode visits. Currently, Public Mode visits accept only a single total cost, and Mixed Mode public segments are reimbursed at ৳1.0/km based on GPS distance. This enhancement allows officers to enter multiple itemized travel costs (bus fare, rickshaw, CNG, etc.) and receive 100% reimbursement of actual expenses.

### Scope

**In Scope:**
- Multiple cost entry UI for Public Mode end visit dialog
- Multiple cost entry UI for Mixed Mode PUBLIC→PRIVATE switch dialog
- Multiple cost entry UI for Mixed Mode end visit in PUBLIC mode
- Cost entry data model with amount and description
- Cost storage in visit segments
- Cost display in segment summary screens
- Reimbursement calculation update (100% of actual costs for public segments)
- Backend payload integration

**Out of Scope:**
- Receipt photo capture per cost entry (existing single receipt capture remains)
- Cost editing after submission
- Cost categories or predefined templates
- Currency conversion
- Historical cost analytics

### Key Design Decisions

1. **Reusable Cost Entry Widget**: Create a single `PublicCostEntryWidget` used across Public Mode and Mixed Mode dialogs to ensure consistency
2. **Zero Costs Allowed**: Officers can submit without adding costs (defaults to ৳0.00 reimbursement)
3. **In-Memory Storage**: Costs stored in state until dialog submission, then persisted with segment
4. **100% Reimbursement**: Public segments reimbursed at actual cost, replacing ৳1.0/km rate
5. **Chronological Display**: Cost entries displayed in order added
6. **Validation on Add**: Validate amount and description when adding entry, not on dialog submit

## Architecture

### Component Structure

```
┌─────────────────────────────────────────────────────────────┐
│                    UI Layer                                  │
├─────────────────────────────────────────────────────────────┤
│  PublicVisitActiveScreen                                     │
│    └─ _showEndVisitBottomSheet()                            │
│         └─ PublicCostEntryWidget                            │
│                                                              │
│  MixedModeActiveScreen                                       │
│    ├─ _showSwitchToPrivateDialog()                          │
│    │    └─ PublicCostEntryWidget                            │
│    └─ _showEndVisitInPublicModeDialog()                     │
│         └─ PublicCostEntryWidget                            │
│                                                              │
│  MixedModeSegmentSummaryScreen                               │
│    └─ _buildPublicCostBreakdown()                           │
│                                                              │
│  ReimbursementBreakdownCard                                  │
│    └─ Enhanced to display cost entries                      │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                    Data Layer                                │
├─────────────────────────────────────────────────────────────┤
│  PublicSegmentCost (NEW)                                     │
│    ├─ id: String                                            │
│    ├─ amount: double                                        │
│    ├─ description: String                                   │
│    └─ timestamp: DateTime                                   │
│                                                              │
│  VisitSegment (UPDATED)                                      │
│    ├─ publicCosts: List<PublicSegmentCost>                  │
│    └─ totalPublicCost: double (computed)                    │
│                                                              │
│  Visit (UPDATED)                                             │
│    └─ totalPublicTransportCost: double (computed)           │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                 Business Logic Layer                         │
├─────────────────────────────────────────────────────────────┤
│  AppStateProvider                                            │
│    ├─ completePublicVisit() - updated                       │
│    └─ completeMixedVisit() - updated                        │
│                                                              │
│  VisitPayloadBuilder                                         │
│    └─ buildPayload() - include cost entries                 │
└─────────────────────────────────────────────────────────────┘
```

### Data Flow

**Public Mode Cost Entry:**
```
User adds cost → PublicCostEntryWidget validates → Add to local list
User submits dialog → Store costs in Visit → Calculate reimbursement
→ Display in summary → Include in backend payload
```

**Mixed Mode Cost Entry (PUBLIC→PRIVATE):**
```
User switches mode → Dialog shows PublicCostEntryWidget
User adds costs → Validate and add to local list
User submits → Store costs in VisitSegment → Update segment
→ Display in segment summary → Include in backend payload
```

**Mixed Mode Cost Entry (End in PUBLIC):**
```
User ends visit → Dialog shows odometer + PublicCostEntryWidget
User adds costs → Validate and add to local list
User submits → Close segment with costs → Navigate to summary
→ Display costs in segment summary → Include in backend payload
```

## Components and Interfaces

### 1. PublicSegmentCost Model (NEW)

**File**: `lib/models/public_segment_cost.dart`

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

  PublicSegmentCost copyWith({
    String? id,
    double? amount,
    String? description,
    DateTime? timestamp,
  }) {
    return PublicSegmentCost(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'description': description,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory PublicSegmentCost.fromJson(Map<String, dynamic> json) {
    return PublicSegmentCost(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}
```

**Responsibilities:**
- Store individual cost entry data
- Provide JSON serialization for backend submission
- Immutable data structure with copyWith support

### 2. PublicCostEntryWidget (NEW)

**File**: `lib/widgets/public_cost_entry_widget.dart`

```dart
class PublicCostEntryWidget extends StatefulWidget {
  final List<PublicSegmentCost> initialCosts;
  final ValueChanged<List<PublicSegmentCost>> onCostsChanged;

  const PublicCostEntryWidget({
    Key? key,
    required this.initialCosts,
    required this.onCostsChanged,
  }) : super(key: key);

  @override
  State<PublicCostEntryWidget> createState() => _PublicCostEntryWidgetState();
}

class _PublicCostEntryWidgetState extends State<PublicCostEntryWidget> {
  late List<PublicSegmentCost> _costs;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  bool _isAddingCost = false;

  @override
  void initState() {
    super.initState();
    _costs = List.from(widget.initialCosts);
  }

  void _addCost() {
    // Validate amount
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      NotificationService().showError('Please enter a valid amount greater than 0');
      return;
    }

    // Validate description
    final description = _descriptionController.text.trim();
    if (description.isEmpty) {
      NotificationService().showError('Please enter a description');
      return;
    }

    // Add cost
    final cost = PublicSegmentCost(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      amount: amount,
      description: description,
      timestamp: DateTime.now(),
    );

    setState(() {
      _costs.add(cost);
      _amountController.clear();
      _descriptionController.clear();
      _isAddingCost = false;
    });

    widget.onCostsChanged(_costs);
  }

  void _removeCost(String id) {
    setState(() {
      _costs.removeWhere((cost) => cost.id == id);
    });
    widget.onCostsChanged(_costs);
  }

  double get _totalCost => _costs.fold(0.0, (sum, cost) => sum + cost.amount);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Icon(Icons.payments_outlined, size: 20, color: AppTheme.primary),
            const SizedBox(width: 8),
            Text(
              'Public Transport Costs',
              style: AppTypography.titleSmall(context, weight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Cost entries list
        if (_costs.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              children: [
                ..._costs.map((cost) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cost.description,
                              style: AppTypography.bodyMedium(context, weight: FontWeight.w600),
                            ),
                            Text(
                              '৳${cost.amount.toStringAsFixed(2)}',
                              style: AppTypography.bodySmall(context, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, size: 18, color: Colors.red[400]),
                        onPressed: () => _removeCost(cost.id),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                )),
                const Divider(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total',
                      style: AppTypography.bodyMedium(context, weight: FontWeight.bold),
                    ),
                    Text(
                      '৳${_totalCost.toStringAsFixed(2)}',
                      style: AppTypography.bodyMedium(context, weight: FontWeight.bold, color: AppTheme.primary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Add cost button or form
        if (!_isAddingCost)
          OutlinedButton.icon(
            onPressed: () => setState(() => _isAddingCost = true),
            icon: const Icon(Icons.add, size: 18),
            label: Text(_costs.isEmpty ? 'Add Travel Cost' : 'Add Another Cost'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primary,
              side: BorderSide(color: AppTheme.primary),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Amount (BDT)',
                  style: AppTypography.bodySmall(context, weight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'e.g., 120',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Description',
                  style: AppTypography.bodySmall(context, weight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    hintText: 'e.g., Bus fare',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          setState(() {
                            _amountController.clear();
                            _descriptionController.clear();
                            _isAddingCost = false;
                          });
                        },
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _addCost,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Add'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
```

**Responsibilities:**
- Provide UI for adding/removing cost entries
- Validate amount (positive number) and description (non-empty)
- Display cost entries with descriptions and amounts
- Calculate and display running total
- Notify parent widget of cost changes

### 3. VisitSegment Model Updates

**File**: `lib/models/visit_segment.dart`

**Add fields:**
```dart
class VisitSegment {
  // ... existing fields ...
  
  final List<PublicSegmentCost> publicCosts;
  
  // Computed property
  double get totalPublicCost => publicCosts.fold(0.0, (sum, cost) => sum + cost.amount);
  
  VisitSegment({
    // ... existing parameters ...
    this.publicCosts = const [],
  });
  
  VisitSegment copyWith({
    // ... existing parameters ...
    List<PublicSegmentCost>? publicCosts,
  }) {
    return VisitSegment(
      // ... existing fields ...
      publicCosts: publicCosts ?? this.publicCosts,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      // ... existing fields ...
      'publicCosts': publicCosts.map((cost) => cost.toJson()).toList(),
      'totalPublicCost': totalPublicCost,
    };
  }
  
  factory VisitSegment.fromJson(Map<String, dynamic> json) {
    return VisitSegment(
      // ... existing fields ...
      publicCosts: (json['publicCosts'] as List<dynamic>?)
          ?.map((e) => PublicSegmentCost.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }
}
```

### 4. Visit Model Updates

**File**: `lib/models/visit.dart`

**Add computed property:**
```dart
class Visit {
  // ... existing fields ...
  
  // Computed property for total public transport cost
  double get totalPublicTransportCost {
    if (visitType == VisitType.public) {
      // For public mode, use the single totalPublicTransportCost field
      return totalPublicTransportCost ?? 0.0;
    } else if (visitType == VisitType.mixed) {
      // For mixed mode, sum all public segment costs
      return segments
          .where((segment) => segment.segmentType == VisitType.public)
          .fold(0.0, (sum, segment) => sum + segment.totalPublicCost);
    }
    return 0.0;
  }
}
```

### 5. Screen Updates

#### PublicVisitActiveScreen

**File**: `lib/screens/public_visits/public_visit_active_screen.dart`

**Update `_showEndVisitBottomSheet()`:**
- Replace single cost TextField with `PublicCostEntryWidget`
- Store costs in local state
- Pass costs to `completePublicVisit()`
- Update reimbursement breakdown to show cost entries

#### MixedModeActiveScreen

**File**: `lib/screens/mixed_visits/mixed_mode_active_screen.dart`

**Update `_showSwitchToPrivateDialog()`:**
- Add `PublicCostEntryWidget` below odometer input
- Store costs in local state
- Pass costs when creating public segment

**Add `_showEndVisitInPublicModeDialog()`:**
- Similar to `_showSwitchToPrivateDialog()` but for ending visit
- Request ending odometer + cost entries
- Close public segment with costs
- Navigate to segment summary

#### MixedModeSegmentSummaryScreen

**File**: `lib/screens/mixed_visits/mixed_mode_segment_summary_screen.dart`

**Add public cost breakdown section:**
```dart
Widget _buildPublicCostBreakdown() {
  final publicSegments = segments.where((s) => s.segmentType == VisitType.public).toList();
  
  if (publicSegments.isEmpty) return const SizedBox.shrink();
  
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Public Segment Costs', style: ...),
          const SizedBox(height: 16),
          ...publicSegments.map((segment) => Column(
            children: [
              Text('Segment ${segment.id}'),
              ...segment.publicCosts.map((cost) => Row(
                children: [
                  Text(cost.description),
                  Text('৳${cost.amount.toStringAsFixed(2)}'),
                ],
              )),
              Text('Subtotal: ৳${segment.totalPublicCost.toStringAsFixed(2)}'),
              const Divider(),
            ],
          )),
          Text('Total Public Costs: ৳${totalPublicCost.toStringAsFixed(2)}'),
        ],
      ),
    ),
  );
}
```

**Update reimbursement calculation:**
- Public segments: Use `segment.totalPublicCost` instead of `segment.gpsDistance * 1.0`
- Private segments: Keep `segment.gpsDistance * 5.0`

### 6. ReimbursementBreakdownCard Updates

**File**: `lib/widgets/reimbursement_breakdown_card.dart`

**Add support for cost entries:**
```dart
class ReimbursementBreakdownCard extends StatelessWidget {
  final List<ReimbursementRow> rows;
  final double totalAmount;
  final List<PublicSegmentCost>? costEntries; // NEW

  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          Text('Reimbursement Breakdown'),
          
          // Show cost entries if provided
          if (costEntries != null && costEntries!.isNotEmpty) ...[
            Text('Travel Costs:'),
            ...costEntries!.map((cost) => Row(
              children: [
                Text(cost.description),
                Text('৳${cost.amount.toStringAsFixed(2)}'),
              ],
            )),
            const Divider(),
          ],
          
          // Show rows
          ...rows.map((row) => ...),
          
          // Total
          Text('Total Reimbursement: ৳${totalAmount.toStringAsFixed(2)}'),
        ],
      ),
    );
  }
}
```

## Data Models

### PublicSegmentCost

| Field | Type | Description | Constraints |
|-------|------|-------------|-------------|
| id | String | Unique identifier | Required, timestamp-based |
| amount | double | Cost amount in BDT | Required, > 0 |
| description | String | Cost description | Required, non-empty |
| timestamp | DateTime | When cost was added | Required, auto-generated |

### VisitSegment (Updated)

| Field | Type | Description | Constraints |
|-------|------|-------------|-------------|
| publicCosts | List<PublicSegmentCost> | Cost entries for public segment | Empty list by default |
| totalPublicCost | double | Computed sum of all costs | Read-only, computed |

### Visit (Updated)

| Field | Type | Description | Constraints |
|-------|------|-------------|-------------|
| totalPublicTransportCost | double | Total public transport cost | Computed from segments or single value |

## Error Handling

### Validation Errors

**Amount Validation:**
- **Error**: Amount is null, zero, or negative
- **Handling**: Show error notification "Please enter a valid amount greater than 0"
- **Recovery**: User corrects amount and retries

**Description Validation:**
- **Error**: Description is empty or whitespace-only
- **Handling**: Show error notification "Please enter a description"
- **Recovery**: User enters description and retries

### Persistence Errors

**Local Storage Failure:**
- **Error**: Failed to save costs to local storage
- **Handling**: Show error notification "Failed to save costs. Please try again."
- **Recovery**: Prevent mode switch/visit end until costs are saved

**Backend Submission Failure:**
- **Error**: Failed to submit costs to backend
- **Handling**: Costs remain in local storage for retry
- **Recovery**: Automatic retry on next submission attempt

### Edge Cases

**Zero Costs Submitted:**
- **Scenario**: User submits dialog without adding any costs
- **Handling**: Allow submission, set reimbursement to ৳0.00
- **Display**: Show "No costs entered" in summary

**Large Number of Costs:**
- **Scenario**: User adds many cost entries (>10)
- **Handling**: Scrollable list in dialog
- **Display**: All costs shown in summary with scroll

**Decimal Precision:**
- **Scenario**: User enters amount with many decimal places
- **Handling**: Round to 2 decimal places on display
- **Storage**: Store full precision, round on display

## Testing Strategy

### Unit Tests

**PublicSegmentCost Model:**
- Test JSON serialization/deserialization
- Test copyWith functionality
- Test field validation

**VisitSegment Model:**
- Test totalPublicCost computation
- Test publicCosts serialization
- Test empty costs list handling

**PublicCostEntryWidget:**
- Test cost addition with valid inputs
- Test cost removal
- Test total calculation
- Test validation error handling
- Test empty state

### Integration Tests

**Public Mode Cost Entry:**
- Start public visit → End visit → Add multiple costs → Submit
- Verify costs stored in Visit model
- Verify reimbursement calculated correctly
- Verify costs displayed in summary

**Mixed Mode Cost Entry (PUBLIC→PRIVATE):**
- Start mixed visit → Switch to PUBLIC → Switch to PRIVATE → Add costs
- Verify costs stored in VisitSegment
- Verify segment summary displays costs
- Verify reimbursement calculated per segment

**Mixed Mode Cost Entry (End in PUBLIC):**
- Start mixed visit → Switch to PUBLIC → End visit → Add costs
- Verify costs stored in final segment
- Verify segment summary displays costs

### UI Tests

**Cost Entry Widget:**
- Test add button shows form
- Test cancel button hides form
- Test add button validates and adds cost
- Test remove button deletes cost
- Test total updates on add/remove

**Dialog Integration:**
- Test cost widget appears in Public Mode end dialog
- Test cost widget appears in Mixed Mode switch dialog
- Test cost widget appears in Mixed Mode end dialog
- Test dialog submission includes costs

### Edge Case Tests

**Zero Costs:**
- Submit without adding costs
- Verify ৳0.00 reimbursement
- Verify "No costs" message in summary

**Large Amounts:**
- Add cost with amount 999999.99
- Verify display formatting
- Verify calculation accuracy

**Special Characters in Description:**
- Add cost with description containing emojis, unicode
- Verify storage and display
- Verify backend submission

**Rapid Add/Remove:**
- Quickly add and remove multiple costs
- Verify state consistency
- Verify total calculation accuracy

## Implementation Notes

### Reusability

The `PublicCostEntryWidget` is designed to be reusable across:
- Public Mode end visit dialog
- Mixed Mode PUBLIC→PRIVATE switch dialog
- Mixed Mode end visit in PUBLIC mode dialog

This ensures consistent UX and reduces code duplication.

### State Management

Cost entries are managed in local state within dialogs until submission. This approach:
- Simplifies cancellation (just close dialog)
- Avoids premature persistence
- Allows validation before storage

### Performance Considerations

- Cost list rendering uses `ListView` for large lists
- Total calculation is O(n) but cached in widget state
- JSON serialization is lazy (only on submission)

### Accessibility

- All input fields have proper labels
- Error messages are announced to screen readers
- Touch targets meet minimum size requirements (44x44 dp)
- Color is not the only indicator of state

### Localization

- All user-facing strings should be externalized for future localization
- Currency symbol (৳) should be configurable
- Number formatting should respect locale

## Dependencies

**New Dependencies:**
- None (uses existing Flutter and app dependencies)

**Updated Dependencies:**
- `uuid` package (if not already present) for generating cost IDs
  - Alternative: Use timestamp-based IDs as shown in design

## Migration Strategy

### Data Migration

**Existing Visits:**
- No migration needed (new field defaults to empty list)
- Existing visits without costs show ৳0.00 for public segments

**Backward Compatibility:**
- Old backend versions ignore `publicCosts` field
- New backend versions handle both old (single cost) and new (cost entries) formats

### Rollout Plan

1. **Phase 1**: Deploy backend changes to accept cost entries
2. **Phase 2**: Deploy app update with cost entry UI
3. **Phase 3**: Monitor adoption and gather feedback
4. **Phase 4**: Deprecate single cost field (future)

## Future Enhancements

1. **Cost Categories**: Predefined categories (Bus, Rickshaw, CNG, Train, etc.)
2. **Receipt Per Cost**: Attach photo to each cost entry
3. **Cost Templates**: Save frequently used costs for quick entry
4. **Cost Analytics**: Dashboard showing cost breakdown by category
5. **Bulk Import**: Import costs from CSV or photo OCR
6. **Cost Editing**: Edit costs after submission (with audit trail)
7. **Multi-Currency**: Support for costs in different currencies

---

**Design Document Version**: 1.0  
**Last Updated**: 2025-01-XX  
**Status**: Ready for Implementation
