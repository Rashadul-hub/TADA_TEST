# Reimbursement Rate Verification Report

## Summary
**CRITICAL FINDING**: There are **TWO DIFFERENT RATES** being used in the codebase:
- **₹5.0/km** - Used in Mixed Mode Segment Summary Screen
- **₹50.0/km** - Configured in RateConfigService and used in SubmissionReviewScreen

## Verification Results

### ❌ **SubmissionReviewScreen is NOT used in Private, Public, or Mixed Mode flows**

**Evidence:**
- SubmissionReviewScreen is only referenced in `lib/screens/visits/visit_summary_screen.dart`
- Private, Public, and Mixed mode screens do NOT navigate to SubmissionReviewScreen
- They submit directly to BI system from their own summary screens

### ❌ **RateConfigService is NOT used in Private, Public, or Mixed Mode screens**

**Evidence:**
- RateConfigService is only imported in `lib/screens/submissions/submission_review_screen.dart`
- No Private, Public, or Mixed mode screens import or use RateConfigService
- The ₹50.0/km rate in RateConfigService is **NOT ACTIVE** in the current flow

---

## Actual Rates Being Used

### 1. **Mixed Mode Segment Summary Screen**
**File:** `lib/screens/mixed_visits/mixed_mode_segment_summary_screen.dart`

**Lines 291-293:**
```dart
Text(
  'Public Reimbursement (৳1.0/km)',
  style: Theme.of(context).textTheme.bodySmall?.copyWith(
```

**Lines 297-299:**
```dart
Text(
  '৳ ${(widget.totalPublicDistance * 1.0).toStringAsFixed(2)}',
  style: Theme.of(context).textTheme.bodySmall?.copyWith(
```

**Lines 331-333:**
```dart
Text(
  'Private Reimbursement (৳5.0/km)',
  style: Theme.of(context).textTheme.bodySmall?.copyWith(
```

**Lines 337-339:**
```dart
Text(
  '৳ ${(widget.totalPrivateDistance * 5.0).toStringAsFixed(2)}',
  style: Theme.of(context).textTheme.bodySmall?.copyWith(
```

**ACTUAL CALCULATION:**
```dart
// Line 362-363
'৳ ${((widget.totalPublicDistance * 1.0) + (widget.totalPrivateDistance * 5.0)).toStringAsFixed(2)}'
```

### 2. **Private Mode Summary Screen**
**File:** `lib/screens/private_visits/private_visit_summary_screen.dart`

**NO REIMBURSEMENT CALCULATION DISPLAYED**
- Screen only shows distance, variance, and duration
- Does NOT calculate or display reimbursement amount
- Submits directly to BI system without showing bill amount

### 3. **Public Mode Summary Screen**
**File:** `lib/screens/public_visits/public_visit_summary_screen.dart`

**NO REIMBURSEMENT CALCULATION DISPLAYED**
- Screen only shows distance, duration, and travel cost
- Does NOT calculate reimbursement (uses actual cost from receipt)
- Submits directly to BI system

### 4. **Mixed Mode Final Summary Screen**
**File:** `lib/screens/mixed_visits/mixed_mode_final_summary_screen.dart`

**NO REIMBURSEMENT CALCULATION DISPLAYED**
- Screen only shows distances, variance, and segments
- Does NOT calculate or display reimbursement amount
- Submits directly to BI system

---

## Configuration vs. Implementation

### RateConfigService (NOT USED)
**File:** `lib/services/rate_config_service.dart`

```dart
'private': RateConfig(
  ratePerKm: 50.0, // ₹50 per km for private mode
),
'mixed': RateConfig(
  ratePerKm: 50.0, // ₹50 per km for private segments in mixed mode
),
```

**Status:** ❌ **NOT USED** - This service is only imported in SubmissionReviewScreen, which is not part of the active flow.

### SubmissionReviewScreen (NOT USED)
**File:** `lib/screens/submissions/submission_review_screen.dart`

```dart
// Line 75
final ratePerKm = await RateConfigService.getRate(widget.visit.visitType);

// Line 136
ratePerKm: 50.0,

// Line 325
amount: '৳(BDT)${(widget.visit.totalDistance * 50).toStringAsFixed(2)}',
```

**Status:** ❌ **NOT USED** - This screen is not navigated to from Private, Public, or Mixed mode flows.

---

## Navigation Flow Analysis

### Private Mode Flow
```
private_mode_start_screen.dart
    ↓
private_visit_active_screen.dart
    ↓
private_visit_end_screen.dart
    ↓
private_visit_verification_screen.dart
    ↓
private_visit_summary_screen.dart
    ↓
BISubmissionService.submitVisitToBI() ← DIRECT SUBMISSION
    ↓
Dashboard
```

**NO SubmissionReviewScreen in flow**
**NO RateConfigService used**
**NO reimbursement amount displayed**

### Public Mode Flow
```
public_visit_start_screen.dart
    ↓
public_visit_active_screen.dart
    ↓
public_visit_end_screen.dart
    ↓
public_visit_summary_screen.dart
    ↓
BISubmissionService.submitVisitToBI() ← DIRECT SUBMISSION
    ↓
Dashboard
```

**NO SubmissionReviewScreen in flow**
**NO RateConfigService used**
**NO reimbursement calculation (uses actual cost)**

### Mixed Mode Flow
```
mixed_mode_start_screen.dart
    ↓
mixed_mode_active_screen.dart
    ↓
mixed_mode_end_screen.dart
    ↓
mixed_mode_segment_summary_screen.dart ← SHOWS ₹5.0/km
    ↓
mixed_mode_verification_screen.dart
    ↓
mixed_mode_final_summary_screen.dart
    ↓
BISubmissionService.submitVisitToBI() ← DIRECT SUBMISSION
    ↓
Dashboard
```

**NO SubmissionReviewScreen in flow**
**NO RateConfigService used**
**USES ₹5.0/km for private segments** (hardcoded in segment summary screen)

---

## Conclusion

### ✅ **CONFIRMED ACTIVE RATES:**

1. **Private Mode**: **NO RATE DISPLAYED** (reimbursement calculated by backend/BI system)
2. **Public Mode**: **100% of actual cost** (from receipt)
3. **Mixed Mode**: 
   - **Private segments: ₹5.0/km** (displayed in segment summary screen)
   - **Public segments: ₹1.0/km** (displayed in segment summary screen)

### ❌ **INACTIVE/UNUSED:**

1. **RateConfigService (₹50.0/km)**: Not used in any active flow
2. **SubmissionReviewScreen (₹50.0/km)**: Not navigated to from any mode
3. **ReimbursementService (₹5.0/km)**: Only used for adjustments in SubmissionReviewScreen (which is not used)

---

## Recommendation

**For Bill Management Feature:**

Use the **ACTUAL RATES** that officers currently see:
- **Private Mode**: Calculate using backend rate (not displayed in app currently)
- **Public Mode**: 100% of actual cost
- **Mixed Mode**: 
  - Private: ₹5.0/km
  - Public: ₹1.0/km

**OR**

Clarify with stakeholders which rate should be used:
- ₹5.0/km (currently shown to officers in mixed mode)
- ₹50.0/km (configured but not used)

**The ₹50.0/km rate exists in the code but is NOT part of the active user flow.**
