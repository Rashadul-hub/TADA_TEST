# Mixed Mode - Complete User Flow & Feature Documentation

**Date**: May 4, 2026  
**Feature**: Mixed Mode Visit Tracking  
**Status**: Implemented & Fixed

---

## Overview

Mixed Mode allows field officers to seamlessly switch between **Public Mode** (GPS-based tracking) and **Private Mode** (odometer-based tracking) during a single visit. This is useful for scenarios where:

- Officer uses public transport (GPS tracking)
- Officer uses personal vehicle (odometer tracking)
- Officer switches between both during the same visit

---

## Complete User Flow

### Phase 1: Visit Mode Selection

```
Dashboard Screen
    ↓
User clicks "Out for Visit" button
    ↓
Visit Mode Selection Screen
    ├─ Public Mode
    ├─ Private Mode
    └─ Mixed Mode ← User selects this
```

**What Happens**:
- User sees three visit mode options
- Each option has description and icon
- User clicks "Mixed Mode"

---

### Phase 2: Mixed Mode Setup (NEW - FIXED)

```
Mixed Mode Start Screen
    ├─ Header: "Mixed Mode Visit"
    ├─ Info Box: "How Mixed Mode Works"
    │   ├─ Step 1: Start in PUBLIC mode - GPS tracking begins
    │   ├─ Step 2: Switch to PRIVATE mode - Enter odometer & photo
    │   ├─ Step 3: Switch back to PUBLIC mode - Continue GPS
    │   └─ Step 4: End visit - All segments combined
    ├─ Features List:
    │   ├─ 📍 GPS Tracking
    │   ├─ 🏍️  Odometer Tracking
    │   ├─ 📸 Photo Verification
    │   └─ 🔄 Mode Switching
    └─ START MIXED MODE Button
```

**What Happens**:
- User sees clear explanation of how mixed mode works
- NO odometer input required (FIXED)
- NO photo capture required (FIXED)
- User clicks "START MIXED MODE" button
- App starts visit in app state
- User is taken to mixed mode active screen

**Key Change**: Previously required odometer input like private mode. Now starts immediately in public mode.

---

### Phase 3: Mixed Mode Active - Public Mode (Initial)

```
Mixed Mode Active Screen
    ├─ Timer: Shows elapsed time (00:00:00)
    ├─ Map: Shows GPS route with location points
    ├─ Distance Card: Shows GPS distance (0.00 km initially)
    ├─ Stats Card:
    │   ├─ Distance: 0.00 km
    │   ├─ Speed: 0.0 km/h
    │   ├─ Points: 0
    │   └─ Address: Current location
    ├─ Mode Indicator: "PUBLIC" (highlighted in blue)
    ├─ Segment Counts:
    │   ├─ Public Segments: 0
    │   └─ Private Segments: 0
    ├─ Mode Switch Buttons:
    │   ├─ Public Button: DISABLED (already in public)
    │   └─ Private Button: ENABLED
    └─ End Mixed Mode Button
```

**What Happens**:
- GPS tracking starts automatically
- Location points are collected every few seconds
- Distance is calculated from GPS trail
- Timer counts up
- User can see real-time stats
- User can switch to private mode anytime

**Current Mode**: PUBLIC

---

### Phase 4: User Switches to Private Mode

```
User clicks "Private" button
    ↓
Navigation to Private Mode Setup
    ├─ Odometer Input Field (REQUIRED)
    │   └─ User enters current odometer reading (e.g., 4523.5 km)
    ├─ Photo Capture Button (REQUIRED)
    │   ├─ User clicks to capture odometer photo
    │   ├─ Camera opens
    │   ├─ User captures photo of odometer
    │   ├─ OCR extracts reading from photo
    │   └─ Reading is validated
    └─ Confirm Button
```

**What Happens**:
- User must enter odometer reading
- User must capture odometer photo
- OCR validates the reading
- If reading differs from manual entry by >5%, user is warned
- User confirms to proceed

**Why This Matters**:
- Establishes baseline for private segment
- Photo provides verification
- OCR ensures accuracy

---

### Phase 5: Mixed Mode Active - Private Mode

```
Back to Mixed Mode Active Screen
    ├─ Timer: Continues counting
    ├─ Map: Still shows GPS route (background tracking)
    ├─ Distance Card: Shows GPS distance (continues updating)
    ├─ Stats Card: Updated with new data
    ├─ Mode Indicator: "PRIVATE" (highlighted in red)
    ├─ Segment Counts:
    │   ├─ Public Segments: 1 (incremented)
    │   └─ Private Segments: 0 (will increment when switching back)
    ├─ Mode Switch Buttons:
    │   ├─ Public Button: ENABLED
    │   └─ Private Button: DISABLED (already in private)
    └─ End Mixed Mode Button
```

**What Happens**:
- Mode switches to PRIVATE
- Odometer tracking begins
- GPS still runs in background (for verification)
- User can manually enter odometer readings
- Private segment count increments
- User can switch back to public anytime

**Current Mode**: PRIVATE

**Key Point**: GPS tracking continues in background even in private mode for verification purposes.

---

### Phase 6: User Switches Back to Public Mode

```
User clicks "Public" button
    ↓
Immediate Mode Switch
    ├─ Mode Indicator: Changes to "PUBLIC"
    ├─ Segment Counts:
    │   ├─ Public Segments: 1
    │   └─ Private Segments: 1 (incremented)
    └─ GPS Tracking: Resumes active tracking
```

**What Happens**:
- Mode switches back to PUBLIC
- Private segment count increments
- GPS tracking becomes active again
- User can continue tracking

**Current Mode**: PUBLIC

---

### Phase 7: Multiple Mode Switches

```
User can switch modes multiple times:

Timeline:
├─ 00:00 - Start in PUBLIC (Public Segments: 0)
├─ 02:00 - Switch to PRIVATE (Public Segments: 1)
├─ 05:00 - Switch to PUBLIC (Private Segments: 1)
├─ 08:00 - Switch to PRIVATE (Public Segments: 2)
├─ 12:00 - Switch to PUBLIC (Private Segments: 2)
└─ 15:00 - End Visit (Public Segments: 3, Private Segments: 2)
```

**What Happens**:
- Each mode switch increments the opposite segment count
- GPS tracking continues throughout
- Odometer readings are collected for private segments
- All data is accumulated

---

### Phase 8: End Mixed Mode Visit

```
User clicks "End Mixed Mode" button
    ↓
Mixed Mode End Screen
    ├─ Duration: 15 minutes 30 seconds
    ├─ Total GPS Distance: 12.5 km
    ├─ Public Segments: 3
    ├─ Private Segments: 2
    ├─ Segment Summary:
    │   ├─ Segment 1 (PUBLIC): 4.2 km
    │   ├─ Segment 2 (PRIVATE): 3.1 km (odometer-based)
    │   ├─ Segment 3 (PUBLIC): 3.8 km
    │   ├─ Segment 4 (PRIVATE): 2.4 km (odometer-based)
    │   └─ Segment 5 (PUBLIC): 1.0 km
    └─ Proceed to Verification Button
```

**What Happens**:
- Visit ends
- All segments are summarized
- GPS distance is calculated
- Odometer distances are retrieved
- Variance is calculated
- User proceeds to verification

---

### Phase 9: Mixed Mode Verification

```
Mixed Mode Verification Screen
    ├─ Variance Analysis:
    │   ├─ GPS Distance: 12.5 km
    │   ├─ Odometer Distance: 11.8 km (from private segments)
    │   ├─ Variance: 5.6%
    │   └─ Status: WITHIN TOLERANCE ✓
    ├─ Segment Details:
    │   ├─ Public Segments: 3 (GPS-tracked)
    │   └─ Private Segments: 2 (odometer-tracked)
    ├─ Photos:
    │   ├─ Start Odometer Photo
    │   ├─ End Odometer Photo
    │   └─ Segment Photos
    └─ Confirm Submission Button
```

**What Happens**:
- Variance between GPS and odometer is calculated
- If variance is within 15% threshold, auto-approved
- If variance exceeds threshold, flagged for BI review
- User can review all details
- User confirms submission

---

### Phase 10: Mixed Mode Summary

```
Mixed Mode Final Summary Screen
    ├─ Visit Status: COMPLETED ✓
    ├─ Total Distance: 12.5 km (GPS verified)
    ├─ Duration: 15 minutes 30 seconds
    ├─ Segments:
    │   ├─ Public: 3 segments
    │   └─ Private: 2 segments
    ├─ Variance: 5.6% (ACCEPTED)
    ├─ Reimbursement: $18.75
    │   └─ Based on: 12.5 km × $1.50/km
    ├─ Submission ID: UUID
    └─ Back to Dashboard Button
```

**What Happens**:
- Visit is submitted to backend
- BI verification is triggered
- Reimbursement is calculated
- User sees confirmation
- User returns to dashboard

---

## Data Flow Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                    MIXED MODE VISIT                         │
└─────────────────────────────────────────────────────────────┘
                            │
                ┌───────────┴───────────┐
                │                       │
        ┌───────▼────────┐      ┌──────▼────────┐
        │  PUBLIC MODE   │      │  PRIVATE MODE │
        │  (GPS-based)   │      │ (Odometer)    │
        └────────────────┘      └───────────────┘
                │                       │
        ┌───────▼────────┐      ┌──────▼────────┐
        │ Location Points│      │ Odometer Read │
        │ GPS Trail      │      │ Photo Capture │
        │ Distance Calc  │      │ OCR Extract   │
        └────────────────┘      └───────────────┘
                │                       │
                └───────────┬───────────┘
                            │
                ┌───────────▼───────────┐
                │  SEGMENT TRACKING     │
                │ - Public Segments: 3  │
                │ - Private Segments: 2 │
                │ - Total Distance: 12.5│
                └───────────────────────┘
                            │
                ┌───────────▼───────────┐
                │  VARIANCE ANALYSIS    │
                │ GPS: 12.5 km          │
                │ Odometer: 11.8 km     │
                │ Variance: 5.6%        │
                └───────────────────────┘
                            │
                ┌───────────▼───────────┐
                │  BI VERIFICATION      │
                │ - Auto-approve if <15%│
                │ - Manual review if >15│
                │ - Calculate reimburse │
                └───────────────────────┘
                            │
                ┌───────────▼───────────┐
                │  SUBMISSION COMPLETE  │
                │ - Visit Submitted     │
                │ - Reimbursement: $18.75
                │ - Status: Completed   │
                └───────────────────────┘
```

---

## Key Features

### 1. Seamless Mode Switching
- Switch between public and private modes anytime
- No data loss
- Segment counts track switches
- GPS continues in background

### 2. Dual Tracking
- GPS tracking for public segments
- Odometer tracking for private segments
- Both tracked simultaneously
- Variance calculated automatically

### 3. Photo Verification
- Capture odometer photos for private segments
- OCR extracts readings
- Photos stored for audit trail
- Verification for accuracy

### 4. Variance Analysis
- Automatic variance calculation
- Compares GPS distance vs odometer distance
- Auto-approval if within 15%
- Manual review if exceeds threshold

### 5. Segment Tracking
- Counts public and private segments
- Tracks segment details
- Maintains segment order
- Includes segment metadata

---

## Technical Implementation

### State Management
```dart
// Mixed Mode State
_currentMode = 'public' or 'private'
_publicSegments = count of public segments
_privateSegments = count of private segments
_stopwatch = elapsed time
```

### Data Collection
```dart
// Public Mode
- GPS location points collected every 5 seconds
- Distance calculated from GPS trail
- Speed calculated from points

// Private Mode
- Odometer readings entered manually
- Photos captured for verification
- OCR extracts readings from photos
```

### Submission Process
```dart
// Visit Submission
1. Collect all segments
2. Calculate GPS distance
3. Calculate odometer distance
4. Calculate variance
5. Determine auto-approval or manual review
6. Calculate reimbursement
7. Submit to backend
```

---

## Error Handling

### Mode Switch Errors
- If odometer input fails, stay in current mode
- If photo capture fails, allow manual entry
- If OCR fails, allow manual entry

### Tracking Errors
- If GPS fails, continue in private mode
- If odometer entry fails, use GPS distance
- If both fail, show error and allow retry

### Submission Errors
- If submission fails, queue for retry
- If variance calculation fails, manual review
- If reimbursement calculation fails, use default rate

---

## User Experience Improvements

### Visual Feedback
- Mode indicator shows current mode (PUBLIC/PRIVATE)
- Segment counts show progress
- Color coding: Blue for public, Red for private
- Real-time stats update

### Guidance
- Info box explains workflow
- Features list shows capabilities
- Error messages are clear and actionable
- Confirmation dialogs prevent mistakes

### Efficiency
- No odometer input required at start
- Quick mode switching
- Automatic variance calculation
- One-click submission

---

## Comparison with Other Modes

### Public Mode
- GPS-only tracking
- No odometer input
- Automatic distance calculation
- No photo verification

### Private Mode
- Odometer-only tracking
- Manual distance entry
- Photo verification required
- No GPS tracking

### Mixed Mode (NEW)
- Both GPS and odometer tracking
- Flexible mode switching
- Photo verification for private segments
- Variance analysis
- Best of both worlds

---

## Use Cases

### Use Case 1: Multi-Transport Visit
```
Officer starts in public transport (bus)
├─ GPS tracking active
├─ Distance: 5 km
└─ Switches to personal vehicle

Officer continues in private vehicle
├─ Enters odometer readings
├─ Captures photos
├─ Distance: 3 km
└─ Switches back to public transport

Officer ends visit
├─ Total: 8 km
├─ Variance: 2%
└─ Auto-approved
```

### Use Case 2: Mixed Urban/Rural
```
Officer in urban area (public transport)
├─ GPS tracking active
├─ Distance: 4 km

Officer in rural area (personal vehicle)
├─ GPS signal weak
├─ Switches to odometer
├─ Distance: 6 km

Officer returns to urban area
├─ Switches back to GPS
├─ Distance: 2 km

Total: 12 km (verified)
```

### Use Case 3: Verification Scenario
```
Officer completes visit
├─ GPS Distance: 10 km
├─ Odometer Distance: 9.5 km
├─ Variance: 4.8%
└─ Auto-approved ✓

Reimbursement: 10 km × $1.50 = $15.00
```

---

## Summary

Mixed Mode provides a flexible, user-friendly way to track visits using both GPS and odometer data. It combines the accuracy of GPS tracking with the flexibility of manual odometer entry, allowing field officers to work in any environment and switch modes seamlessly.

The feature is now fully implemented and fixed to:
1. Start in public mode (no odometer input required)
2. Allow seamless mode switching
3. Track segments accurately
4. Calculate variance automatically
5. Support flexible reimbursement calculation

---

## Next Steps

1. **Testing**: Run through all test cases in TESTING_INSTRUCTIONS.md
2. **Deployment**: Deploy to production
3. **Monitoring**: Monitor variance calculations and auto-approvals
4. **Feedback**: Collect user feedback on mode switching experience
5. **Optimization**: Optimize GPS tracking for battery life
