# Navigation Fix - Null Check Error

## Issue
```
❌ VERIFICATION FAILED: Null check operator used on a null value
E/flutter: #2 Navigator.canPop (package:flutter/src/widgets/navigator.dart:2687:49)
E/flutter: #3 _PrivateVisitActiveScreenState._showEndVisitBottomSheet (line 315)
```

## Root Cause
The error occurred when trying to close a loading dialog after GPS verification completed. The issue was:

1. **Async Operation**: GPS verification is async (500ms mock delay)
2. **Widget Disposal**: Widget might be disposed during async operation
3. **Unsafe Navigation**: `Navigator.canPop(context)` was called without checking if context is still valid
4. **Null Check**: The navigator was null, causing the null check operator error

## The Problem Code
```dart
// ❌ UNSAFE - Can fail if widget is disposed
if (Navigator.canPop(context)) {
  Navigator.pop(context);
}
```

## The Fix
```dart
// ✅ SAFE - Checks both mounted state and context validity
if (mounted && context.mounted) {
  Navigator.of(context, rootNavigator: true).pop();
}
```

## What Changed

### Before (Unsafe):
```dart
try {
  // GPS verification...
  if (!mounted) return;
  
  if (Navigator.canPop(context)) {  // ❌ Can throw null error
    Navigator.pop(context);
  }
  
  context.go('/private-visit-end', extra: {...});
} catch (e) {
  if (!mounted) return;
  
  if (Navigator.canPop(context)) {  // ❌ Can throw null error
    Navigator.pop(context);
  }
}
```

### After (Safe):
```dart
try {
  // GPS verification...
  if (!mounted) return;
  
  if (mounted && context.mounted) {  // ✅ Safe check
    Navigator.of(context, rootNavigator: true).pop();
  }
  
  if (!mounted) return;  // ✅ Extra safety check
  context.go('/private-visit-end', extra: {...});
} catch (e) {
  if (!mounted) return;
  
  if (mounted && context.mounted) {  // ✅ Safe check
    Navigator.of(context, rootNavigator: true).pop();
  }
}
```

## Key Improvements

1. **Double Mounted Check**: `mounted && context.mounted`
   - `mounted`: Widget is still in tree
   - `context.mounted`: BuildContext is still valid

2. **Root Navigator**: `Navigator.of(context, rootNavigator: true)`
   - Ensures we close the correct dialog
   - Works even with nested navigators

3. **Extra Safety**: Added `if (!mounted) return;` before navigation
   - Prevents navigation if widget was disposed during async operation

## Why This Happened

The GPS verification flow:
1. User taps "End Visit"
2. Loading dialog shows
3. GPS verification starts (async, 500ms delay)
4. **During this time, user might:**
   - Press back button
   - App goes to background
   - Widget gets disposed
5. Verification completes
6. Code tries to close dialog → **CRASH** (context is null)

## Testing

### Scenario 1: Normal Flow ✅
- User taps "End Visit"
- Waits for verification
- Dialog closes
- Navigates to end screen
- **Result**: Works perfectly

### Scenario 2: Quick Back Press ✅
- User taps "End Visit"
- Immediately presses back
- Widget disposes
- Verification completes
- **Result**: No crash (mounted check prevents navigation)

### Scenario 3: App Background ✅
- User taps "End Visit"
- Switches to another app
- Verification completes in background
- **Result**: No crash (context.mounted check prevents navigation)

## Files Modified
- `lib/screens/private_visits/private_visit_active_screen.dart` (line 299, 315)

## Status
✅ **FIXED** - Navigation is now safe and crash-free
