# Mixed Mode Odometer Validation Bug Fix

## Bug Description

When switching modes in mixed mode, the odometer validation was incorrectly rejecting valid odometer readings.

### Symptoms

**Error Message:**
```
Current odometer reading (4524.45 km) seems incorrect.
Start: 4523.12 km
GPS Distance: 1.99 km
Expected: 4525.11 km
Please verify your odometer reading.
```

**User's Actual Journey:**
1. Started in PRIVATE mode at 4523.12 km
2. Traveled 1.33 km in PRIVATE mode → odometer: 4524.45 km
3. Switched to PUBLIC mode (odometer stays at 4524.45 km)
4. Traveled 0.66 km in PUBLIC mode (odometer still 4524.45 km - no change)
5. Tried to switch back to PRIVATE mode with odometer 4524.45 km
6. **System rejected it as incorrect** ❌

## Root Cause

The validation logic was comparing the odometer reading against **TOTAL GPS distance** (private + public) instead of only **PRIVATE GPS distance**.

### Wrong Calculation
```dart
final currentGpsDistance = route.totalKm; // 1.99 km (1.33 private + 0.66 public)
final expectedOdometer = _startOdometer + currentGpsDistance; // 4523.12 + 1.99 = 4525.11 km ❌
```

### Correct Calculation
```dart
final privateGpsDistance = _privateGpsDistance; // 1.33 km (private only)
final expectedOdometer = _startOdometer + privateGpsDistance; // 4523.12 + 1.33 = 4524.45 km ✅
```

## Why This is Wrong

In mixed mode:
- **Odometer** only tracks **private segments** (when using motorbike)
- **Public segments** use public transport (bus/taxi) - **no odometer tracking**
- Therefore, odometer validation should only compare against **private GPS distance**

## Fixes Applied

### File: `lib/screens/mixed_visits/mixed_mode_active_screen.dart`

**Fix 1: Switch to Public Validation (Line ~742)**
```dart
// BEFORE (WRONG):
final route = ref.read(visitRouteTrackerProvider);
final currentGpsDistance = route.totalKm; // Total GPS (private + public)
final expectedOdometer = _startOdometer + currentGpsDistance;

// AFTER (CORRECT):
final privateGpsDistance = _privateGpsDistance; // Private GPS only
final expectedOdometer = _startOdometer + privateGpsDistance;
```

**Fix 2: Switch to Private Validation (Line ~1117)**
```dart
// BEFORE (WRONG):
final route = ref.read(visitRouteTrackerProvider);
final currentGpsDistance = route.totalKm; // Total GPS (private + public)
final expectedOdometer = _startOdometer + currentGpsDistance;

// AFTER (CORRECT):
final privateGpsDistance = _privateGpsDistance; // Private GPS only
final expectedOdometer = _startOdometer + privateGpsDistance;
```

**Error Message Updated:**
```dart
// BEFORE:
'GPS Distance: ${currentGpsDistance.toStringAsFixed(2)} km\n'

// AFTER:
'Private GPS Distance: ${privateGpsDistance.toStringAsFixed(2)} km\n'
```

## Impact

### Before Fix
- ❌ Valid odometer readings were rejected
- ❌ Users couldn't switch modes even with correct odometer
- ❌ Confusion about what the "expected" value should be

### After Fix
- ✅ Valid odometer readings are accepted
- ✅ Users can switch modes smoothly
- ✅ Clear error messages showing "Private GPS Distance"
- ✅ Validation logic matches the actual odometer behavior

## Example Scenario

**Journey:**
1. Start: 4523.12 km (PRIVATE)
2. Travel 1.33 km in PRIVATE → Odometer: 4524.45 km
3. Switch to PUBLIC (odometer stays 4524.45 km)
4. Travel 0.66 km in PUBLIC (odometer still 4524.45 km)
5. Switch back to PRIVATE with odometer: 4524.45 km

**Validation:**
```
Start: 4523.12 km
Private GPS Distance: 1.33 km
Expected: 4524.45 km
User Input: 4524.45 km
Result: ✅ ACCEPTED (matches expected)
```

## Testing

To verify the fix:
1. Start a mixed mode visit in PRIVATE mode
2. Travel some distance (e.g., 1.33 km)
3. Switch to PUBLIC mode
4. Travel some distance in PUBLIC mode (e.g., 0.66 km)
5. Switch back to PRIVATE mode
6. Enter the odometer reading (should be start + private GPS distance)
7. Verify it's accepted without error

**Expected Result:**
- Odometer validation should pass
- No "seems incorrect" error
- Mode switch should complete successfully

## Related Bugs Fixed

This fix is related to the variance calculation bug fixed earlier:
- **Variance Bug**: Used total GPS instead of private GPS for variance calculation
- **Validation Bug**: Used total GPS instead of private GPS for odometer validation

Both bugs had the same root cause: comparing odometer (private only) against total GPS (private + public).

## Files Modified

- `lib/screens/mixed_visits/mixed_mode_active_screen.dart` - Fixed both switch validations
