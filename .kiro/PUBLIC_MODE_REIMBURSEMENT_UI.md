# Public Mode Reimbursement UI - Bottom Sheet Design

## Visual Layout

```
┌─────────────────────────────────────────┐
│     Finalize Public Visit               │
│  Enter travel cost and capture receipt  │
├─────────────────────────────────────────┤
│                                         │
│  ┌───────────────────────────────────┐ │
│  │  Distance      │    Duration      │ │
│  │   0.73 km      │   00:01:05       │ │
│  └───────────────────────────────────┘ │
│                                         │
│  ┌───────────────────────────────────┐ │
│  │ 💰 Travel Fare (BDT)              │ │
│  │    1230                           │ │
│  └───────────────────────────────────┘ │
│                                         │
│  ┌───────────────────────────────────┐ │ ← NEW!
│  │ 💳 Reimbursement Breakdown        │ │
│  │                                   │ │
│  │  Travel Cost          ৳1230.00   │ │
│  │  Reimbursement Rate   100%       │ │
│  │  ─────────────────────────────   │ │
│  │  Total Reimbursement  ৳ 1230.00  │ │
│  └───────────────────────────────────┘ │
│                                         │
│  ┌───────────────────────────────────┐ │
│  │                                   │ │
│  │     📷 Receipt Photo              │ │
│  │                                   │ │
│  └───────────────────────────────────┘ │
│                                         │
│  ┌───────────────────────────────────┐ │
│  │       SUBMIT VISIT                │ │
│  └───────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

## Behavior

### Initial State (No Cost Entered)
- Distance and Duration displayed
- Travel Fare input field (empty)
- **Reimbursement Breakdown: HIDDEN** ❌
- Receipt photo placeholder
- Submit button disabled

### After Entering Cost
- Distance and Duration displayed
- Travel Fare input field (e.g., "1230")
- **Reimbursement Breakdown: VISIBLE** ✅
  - Shows entered cost
  - Shows 100% rate
  - Shows total (same as cost)
- Receipt photo placeholder
- Submit button still disabled (needs receipt)

### After Capturing Receipt
- Distance and Duration displayed
- Travel Fare input field (e.g., "1230")
- **Reimbursement Breakdown: VISIBLE** ✅
- Receipt photo displayed
- **Submit button ENABLED** ✅

## Real-Time Updates

As user types in the Travel Fare field:
```
User types: "1"
→ Breakdown shows: ৳1.00

User types: "12"
→ Breakdown shows: ৳12.00

User types: "123"
→ Breakdown shows: ৳123.00

User types: "1230"
→ Breakdown shows: ৳1230.00
```

## Styling

### Reimbursement Breakdown Card
- **Background:** Light green (`Colors.green[50]`)
- **Border:** Green (`Colors.green[200]`)
- **Border Radius:** 16px
- **Padding:** 16px
- **Icon:** Wallet icon (`Icons.account_balance_wallet`)
- **Icon Color:** Dark green (`Colors.green[700]`)

### Text Styles
- **Title:** Bold, default size
- **Labels:** Small, gray (`Colors.grey[600]`)
- **Values:** Bold, primary color
- **Total Label:** Bold, primary color
- **Total Value:** Bold, dark green (`Colors.green[700]`)

## User Experience Flow

1. **User opens bottom sheet** → Sees distance/duration summary
2. **User enters cost** → Breakdown appears immediately ✨
3. **User sees reimbursement** → Knows exactly what they'll get
4. **User captures receipt** → Submit button enables
5. **User clicks submit** → Goes to dashboard

## Advantages

✅ **Immediate Feedback:** User sees reimbursement as they type
✅ **No Surprises:** User knows the amount before submitting
✅ **Single Screen:** All information in one place
✅ **Visual Hierarchy:** Green card draws attention to financial info
✅ **Consistent:** Matches app's design patterns
✅ **Efficient:** No extra navigation steps

## Comparison with Private Mode

| Feature | Private Mode | Public Mode |
|---------|-------------|-------------|
| Reimbursement Display | Separate summary screen | In bottom sheet |
| When Shown | After ending visit | While entering cost |
| Navigation Steps | 2 screens | 1 screen |
| Real-time Updates | No | Yes ✅ |
| User Feedback | Delayed | Immediate ✅ |

## Technical Implementation

### Key Components
1. **TextField with onChanged:** Triggers rebuild when cost changes
2. **Conditional Rendering:** Shows breakdown only when cost is valid
3. **StatefulBuilder:** Allows bottom sheet to rebuild
4. **Helper Method:** `_buildReimbursementRow` for consistent styling

### Validation
- Only shows breakdown if `costController.text.isNotEmpty`
- Only shows breakdown if `double.tryParse(costController.text) != null`
- Prevents errors from invalid input

### Performance
- Minimal rebuilds (only bottom sheet content)
- No network calls during typing
- Instant visual feedback
