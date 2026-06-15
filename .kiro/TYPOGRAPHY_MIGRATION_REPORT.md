# Typography Migration Report

**Generated**: 2026-05-11  
**Status**: Analysis Complete - Ready for Migration

## Summary

The migration analysis identified **42 files** requiring updates to use the centralized AppTypography system:

- **227** TextStyle( constructors
- **2** GoogleFonts.poppins( calls  
- **95** Theme.of(context).textTheme usages

## High Priority Files (Migrate First)

These files were specifically requested by the user for migration:

### 1. ✅ mixed_mode_active_screen.dart
- **Location**: `lib/screens/mixed_visits/mixed_mode_active_screen.dart`
- **Issues**: 17 TextStyle constructors, 13 Theme.of(context).textTheme usages
- **Complexity**: HIGH (most complex screen with many text styles)

### 2. ✅ dashboard_screen.dart
- **Location**: `lib/screens/dashboard/dashboard_screen.dart`
- **Issues**: 2 TextStyle constructors, 16 Theme.of(context).textTheme usages
- **Complexity**: MEDIUM

### 3. ✅ private_visit_summary_screen.dart
- **Location**: `lib/screens/private_visits/private_visit_summary_screen.dart`
- **Issues**: 7 TextStyle constructors
- **Complexity**: MEDIUM

### 4. ✅ visit_stats_card.dart
- **Location**: `lib/widgets/visit_stats_card.dart`
- **Issues**: 3 TextStyle constructors
- **Complexity**: LOW (widget component)

### 5. ✅ location_search_field.dart
- **Location**: `lib/widgets/location_search_field.dart`
- **Issues**: 5 TextStyle constructors, 1 Theme.of(context).textTheme usage
- **Complexity**: LOW (widget component)

## Other Files Requiring Migration (37 files)

### Screens (28 files)

#### Private Visits (6 files)
- `private_visit_end_screen.dart` - 17 TextStyle constructors
- `private_visit_active_screen.dart` - 15 TextStyle constructors
- `private_mode_start_screen.dart` - 13 TextStyle constructors
- `private_visit_verification_screen.dart` - 7 TextStyle constructors
- `switch_to_private_screen.dart` - 1 TextStyle constructor

#### Mixed Visits (6 files)
- `mixed_mode_segment_summary_screen.dart` - 1 TextStyle, 14 Theme.of(context).textTheme
- `mixed_mode_start_screen.dart` - 12 TextStyle constructors
- `mixed_mode_final_summary_screen.dart` - 1 TextStyle, 10 Theme.of(context).textTheme
- `mixed_mode_verification_screen.dart` - 1 TextStyle, 3 Theme.of(context).textTheme
- `mixed_mode_end_screen.dart` - 1 TextStyle constructor

#### Public Visits (4 files)
- `public_visit_active_screen.dart` - 13 TextStyle constructors
- `public_visit_summary_screen.dart` - 1 TextStyle, 4 Theme.of(context).textTheme
- `public_visit_end_screen.dart` - 2 TextStyle constructors
- `switch_to_public_screen.dart` - 1 TextStyle constructor

#### Submissions (3 files)
- `submission_history_screen.dart` - 13 TextStyle constructors
- `submission_status_screen.dart` - 2 TextStyle, 6 Theme.of(context).textTheme
- `submission_review_screen.dart` - 1 TextStyle, 4 Theme.of(context).textTheme

#### Attendance (2 files)
- `attendance_screen.dart` - 9 TextStyle constructors
- `odometer_image_capture_screen.dart` - 9 TextStyle constructors

#### Auth (5 files)
- `forgot_password_screen.dart` - 3 TextStyle, 2 Theme.of(context).textTheme
- `change_password_screen.dart` - 4 TextStyle constructors
- `splash_screen.dart` - 3 TextStyle constructors
- `login_screen.dart` - 3 Theme.of(context).textTheme
- `reset_password_screen.dart` - 2 TextStyle constructors

#### Confirmations (2 files)
- `punch_out_confirmation_screen.dart` - 2 TextStyle, 5 Theme.of(context).textTheme
- `punch_in_confirmation_screen.dart` - 1 TextStyle, 5 Theme.of(context).textTheme

#### Other Screens (5 files)
- `visit_mode_selection_screen.dart` - 3 TextStyle, 8 Theme.of(context).textTheme
- `location_picker_screen.dart` - 5 TextStyle, 1 Theme.of(context).textTheme
- `profile_screen.dart` - 2 TextStyle constructors
- `analytics_dashboard_screen.dart` - 1 TextStyle constructor

### Widgets (4 files)
- `visit_map_widget.dart` - 7 TextStyle constructors
- `visit_timer_display.dart` - 4 TextStyle constructors
- `app_button.dart` - 1 TextStyle constructor
- `visit_error_display.dart` - 1 TextStyle constructor

### Utilities (1 file)
- `utils/app_utils.dart` - 15 TextStyle constructors (DEPRECATED - should be removed after migration)

### Config (2 files)
- `config/typography.dart` - 19 TextStyle constructors (INTERNAL - part of typography system)
- `config/theme.dart` - 1 GoogleFonts.poppins call (INTERNAL - already integrated)

## Migration Strategy

### Phase 1: High Priority Files (Tasks 7.1-7.5)
Migrate the 5 high-priority files first:
1. mixed_mode_active_screen.dart
2. dashboard_screen.dart
3. private_visit_summary_screen.dart
4. visit_stats_card.dart
5. location_search_field.dart

### Phase 2: Remaining Screens (Tasks 9.1-9.5)
Migrate all other screen files by category:
- Private visits screens
- Mixed visits screens
- Public visits screens
- Submissions screens
- Attendance screens
- Auth screens
- Other screens

### Phase 3: Widgets and Utilities
- Migrate widget components
- Remove deprecated app_utils.dart after all migrations complete

## Replacement Patterns

### TextStyle Constructor → AppTypography

```dart
// OLD
Text(
  'Hello',
  style: TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: Colors.black,
  ),
)

// NEW
Text(
  'Hello',
  style: AppTypography.headlineSmall(context),
)
```

### GoogleFonts.poppins → AppTypography

```dart
// OLD
Text(
  'Hello',
  style: GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w500,
  ),
)

// NEW
Text(
  'Hello',
  style: AppTypography.bodyLarge(context, weight: FontWeight.w500),
)
```

### Theme.of(context).textTheme → AppTypography

```dart
// OLD
Text(
  'Hello',
  style: Theme.of(context).textTheme.titleMedium,
)

// NEW (Option 1 - Direct AppTypography)
Text(
  'Hello',
  style: AppTypography.titleMedium(context),
)

// NEW (Option 2 - Keep Theme.of if preferred)
Text(
  'Hello',
  style: Theme.of(context).textTheme.titleMedium,
)
// Note: Theme.of(context).textTheme already uses AppTypography internally
```

## Font Size Mapping Guide

| Old Size | Category | AppTypography Method |
|----------|----------|---------------------|
| 40px | Display | displayLarge |
| 36px | Display | displayMedium |
| 32px | Display | displaySmall |
| 28px | Headline | headlineLarge |
| 26px | Headline | headlineMedium |
| 24px | Headline | headlineSmall |
| 22px | Title | titleLarge |
| 18px | Title | titleMedium |
| 16px | Title/Body | titleSmall / bodyLarge |
| 14px | Body/Label | bodyMedium / labelLarge |
| 12px | Body/Label | bodySmall / labelMedium |
| 11px | Label | labelSmall |
| 10px | Caption | caption |

## Testing Checklist

After each file migration:
- [ ] Visual appearance matches original
- [ ] No compilation errors
- [ ] Run `flutter analyze`
- [ ] Test on mobile device (< 600px)
- [ ] Test responsive scaling if possible
- [ ] Commit changes with descriptive message

## Notes

- **config/typography.dart** and **config/theme.dart** contain internal TextStyle usage - these are part of the typography system itself and should NOT be migrated
- **utils/app_utils.dart** contains deprecated text style methods - this file should be removed after all other files are migrated
- Theme.of(context).textTheme usages can optionally be kept as-is since they now use AppTypography internally
- Focus on TextStyle constructors first, as these are the primary migration targets

## Progress Tracking

- [ ] Phase 1: High Priority Files (0/5 complete)
- [ ] Phase 2: Remaining Screens (0/28 complete)
- [ ] Phase 3: Widgets and Utilities (0/5 complete)
- [ ] Phase 4: Remove deprecated app_utils.dart
- [ ] Phase 5: Final validation and testing

**Total Progress**: 0/42 files migrated (0%)
