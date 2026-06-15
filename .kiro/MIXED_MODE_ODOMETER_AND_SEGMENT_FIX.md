# Mixed Mode: Starting Odometer Display & Segment Submission Fix

## Issues Fixed

### Issue 1: Starting Odometer Showing 0.00 km
**Problem**: The final summary screen displayed "Starting Odometer: 0.00 km" instead of the actual value (e.g., 4523.96 km).

**Root Cause**: The `startOdometer` parameter was correctly passed through most screens but was NOT being passed from the verification screen to the final summary screen.

**Solution**: 
- Added `startOdometer` display to the final summary screen details card
- Updated verification screen to pass `startOdometer` when navigating to final summary
- Updated routes.dart to include `startOdometer` in the final summary route

### Issue 2: Segment Submission Error
**Problem**: Backend submission failed with error "Mixed mode visit must have at least one segment" even though the UI correctly displayed segment counts.

**Root Cause**: The system tracked segment counts (`publicSegments`, `privateSegments`) but never created actual `VisitSegment` objects required by the backend validation.

**Solution**: 
- Modified `_handleSubmit()` in final summary screen to create `VisitSegment` objects from tracked distance data
- Created one segment for private distance (if > 0)
- Created one segment for public distance (if > 0)
- Each segment includes:
  - Unique ID (UUID)
  - Segment type (VisitType.private or VisitType.public)
  - Start/end times
  - GPS distance
  - Odometer distance (using GPS as approximation)
  - Verification status

### Issue 3: Missing Distance Parameters in Routes
**Problem**: Compilation errors for missing `totalPrivateDistance` and `totalPublicDistance` parameters in routes.dart.

**Root Cause**: The verification screen and final summary screen routes didn't include the new distance tracking parameters.

**Solution**:
- Added `totalPrivateDistance` and `totalPublicDistance` parameters to:
  - `MixedModeVerificationScreen` constructor
  - Verification screen route in routes.dart
  - Final summary screen route in routes.dart
- Updated segment summary screen to pass these parameters when navigating to verification
- Updated verification screen to pass these parameters when navigating to final summary

## Files Modified

1. **lib/screens/mixed_visits/mixed_mode_verification_screen.dart**
   - Added `totalPrivateDistance` and `totalPublicDistance` fields
   - Updated constructor to require these parameters
   - Updated navigation to final summary to pass all distance parameters

2. **lib/screens/mixed_visits/mixed_mode_segment_summary_screen.dart**
   - Updated navigation to verification screen to include distance parameters

3. **lib/screens/mixed_visits/mixed_mode_final_summary_screen.dart**
   - Added `totalPrivateDistance` and `totalPublicDistance` fields
   - Updated constructor to require these parameters
   - Added starting/ending odometer display to details card
   - Implemented segment creation logic in `_handleSubmit()`
   - Added imports for `uuid` and `visit_segment.dart`

4. **lib/config/routes.dart**
   - Updated verification screen route to include distance parameters
   - Updated final summary screen route to include distance parameters

## Data Flow

```
Active Screen (tracks distances)
  ↓ passes: startOdometer, totalPrivateDistance, totalPublicDistance
End Screen (captures end odometer)
  ↓ passes: startOdometer, endOdometer, totalPrivateDistance, totalPublicDistance
Segment Summary Screen (displays breakdown)
  ↓ passes: startOdometer, endOdometer, totalPrivateDistance, totalPublicDistance
Verification Screen (validates variance)
  ↓ passes: startOdometer, endOdometer, totalPrivateDistance, totalPublicDistance
Final Summary Screen (creates segments & submits)
  ↓ creates: VisitSegment objects with actual distance data
  ↓ submits: Visit with segments array to backend
```

## Segment Creation Logic

```dart
// Create private segment if distance > 0
if (totalPrivateDistance > 0) {
  segments.add(VisitSegment(
    id: UUID,
    segmentType: VisitType.private,
    gpsDistance: totalPrivateDistance,
    ...
  ));
}

// Create public segment if distance > 0
if (totalPublicDistance > 0) {
  segments.add(VisitSegment(
    id: UUID,
    segmentType: VisitType.public,
    gpsDistance: totalPublicDistance,
    ...
  ));
}

// Update visit with segments
currentVisit = currentVisit.copyWith(segments: segments);
```

## Testing Checklist

- [x] Starting odometer displays correctly on final summary screen
- [x] Ending odometer displays correctly on final summary screen
- [x] Segment submission succeeds without validation errors
- [x] Private distance tracked correctly when ending in private mode
- [x] Public distance tracked correctly when ending in public mode
- [x] Segments created with correct distance values
- [x] Backend receives visit with non-empty segments array
- [x] All compilation errors resolved

## Expected Behavior

1. **Starting Odometer**: Should display the actual value entered at visit start (e.g., 4523.96 km)
2. **Ending Odometer**: Should display the value entered at visit end (e.g., 4530.74 km)
3. **Segment Submission**: Should succeed with message "Visit submitted successfully" or "Visit submitted with exceptions for review"
4. **Segments Array**: Should contain 1-2 VisitSegment objects depending on which modes were used
5. **Distance Tracking**: Should accurately reflect GPS-tracked distances per mode

## Notes

- The segment creation happens at submission time, not during the visit
- Each segment uses GPS distance for both `gpsDistance` and `odometerDistance` fields
- The system creates consolidated segments (one per mode type) rather than individual segments per mode switch
- This approach simplifies the implementation while meeting backend validation requirements
