# Implementation Plan: Responsive Typography System

## Overview

This implementation plan converts the responsive typography system design into actionable coding tasks. The system will centralize all text styles, implement responsive font scaling, integrate the Poppins font family, and migrate all hardcoded TextStyle instances across the codebase to use the new centralized system.

## Tasks

- [x] 1. Set up Poppins font assets and configuration
  - Download Poppins font files (Light 300, Regular 400, Medium 500, SemiBold 600, Bold 700)
  - Create `assets/fonts/` directory structure
  - Add font files: Poppins-Light.ttf, Poppins-Regular.ttf, Poppins-Medium.ttf, Poppins-SemiBold.ttf, Poppins-Bold.ttf
  - Update `pubspec.yaml` with font declarations and weight mappings
  - _Requirements: 2.1, 2.2, 2.3_

- [x] 2. Implement ResponsiveScaler class
  - [x] 2.1 Create `lib/config/responsive_scaler.dart` file
    - Implement `ScreenBreakpoint` enum (mobile, tablet, desktop)
    - Implement `fontSize()` method with breakpoint detection and aspect ratio scaling
    - Implement `getBreakpoint()` method for screen width analysis
    - Implement `getScaleFactor()` method returning 1.0/1.1/1.2 based on breakpoint
    - Implement `constrainSize()` method with min/max constraints
    - Add error handling for invalid context
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5, 3.6, 3.7, 3.8_

  - [ ]* 2.2 Write unit tests for ResponsiveScaler
    - Test breakpoint detection for widths: 400px (mobile), 700px (tablet), 1000px (desktop)
    - Test scale factor calculation returns correct multipliers
    - Test fontSize() with various base sizes and screen widths
    - Test constrainSize() applies min/max limits correctly
    - Test aspect ratio adjustments for wide screens (ratio > 1.5)
    - Test error handling when MediaQuery is unavailable
    - _Requirements: 10.2_

- [x] 3. Implement AppTypography class with all text style methods
  - [x] 3.1 Create `lib/config/typography.dart` file with base structure
    - Define `BaseFontSizes` class with all size constants (display: 40/36/32, headline: 28/26/24, title: 22/18/16, body: 16/14/12, label: 14/12/11, caption: 10)
    - Define `DefaultWeights` class with category-appropriate weights
    - Define `FontWeights` class with Poppins weight mappings
    - Create `AppTypography` class skeleton
    - _Requirements: 1.1, 1.2, 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 4.8_

  - [x] 3.2 Implement display text style methods
    - Implement `displayLarge()` with 40px base, bold weight, color/weight parameters
    - Implement `displayMedium()` with 36px base, bold weight, color/weight parameters
    - Implement `displaySmall()` with 32px base, bold weight, color/weight parameters
    - Integrate ResponsiveScaler.fontSize() for all display methods
    - Use GoogleFonts.poppins() for font family
    - Add error handling with fallback to system font
    - _Requirements: 1.3, 1.4, 1.5, 1.6, 4.1, 4.8_

  - [x] 3.3 Implement headline text style methods
    - Implement `headlineLarge()` with 28px base, bold weight
    - Implement `headlineMedium()` with 26px base, bold weight
    - Implement `headlineSmall()` with 24px base, bold weight
    - Add color and weight customization parameters
    - _Requirements: 1.3, 1.4, 1.5, 4.2, 4.8_

  - [x] 3.4 Implement title text style methods
    - Implement `titleLarge()` with 22px base, semibold weight
    - Implement `titleMedium()` with 18px base, semibold weight
    - Implement `titleSmall()` with 16px base, semibold weight
    - Add color and weight customization parameters
    - _Requirements: 1.3, 1.4, 1.5, 4.3, 4.8_

  - [x] 3.5 Implement body text style methods
    - Implement `bodyLarge()` with 16px base, regular weight
    - Implement `bodyMedium()` with 14px base, regular weight
    - Implement `bodySmall()` with 12px base, regular weight
    - Add color and weight customization parameters
    - _Requirements: 1.3, 1.4, 1.5, 4.4, 4.8_

  - [x] 3.6 Implement label and caption text style methods
    - Implement `labelLarge()` with 14px base, medium weight
    - Implement `labelMedium()` with 12px base, medium weight
    - Implement `labelSmall()` with 11px base, medium weight
    - Implement `caption()` with 10px base, regular weight
    - Add color and weight customization parameters
    - _Requirements: 1.3, 1.4, 1.5, 4.5, 4.6, 4.8_

  - [x] 3.7 Implement custom text style method and caching
    - Implement `custom()` method with baseFontSize, color, weight, letterSpacing, height parameters
    - Add caching mechanism with Map<String, TextStyle> for computed styles
    - Implement cache key generation based on screen width and style parameters
    - Add cache size limit (100 entries) with LRU eviction
    - _Requirements: 1.6, 9.1, 9.2_

  - [ ]* 3.8 Write unit tests for AppTypography
    - Test all text style methods return non-null TextStyle
    - Test font family is always Poppins (or fallback on error)
    - Test color customization applies correctly
    - Test weight customization applies correctly
    - Test default colors match AppTheme.textPrimary
    - Test caching mechanism stores and retrieves styles correctly
    - Test custom() method with all parameter combinations
    - _Requirements: 10.1, 10.3, 10.4, 10.6_

- [x] 4. Update AppTheme with typography integration
  - [x] 4.1 Modify `lib/config/theme.dart` to integrate typography system
    - Convert `lightTheme` from static getter to method accepting BuildContext
    - Create `_buildTextTheme(BuildContext context)` private method
    - Map all TextTheme properties to AppTypography methods (displayLarge, displayMedium, displaySmall, headlineLarge, headlineMedium, headlineSmall, titleLarge, titleMedium, titleSmall, bodyLarge, bodyMedium, bodySmall, labelLarge, labelMedium, labelSmall)
    - Update MaterialApp in main.dart to use `AppTheme.lightTheme(context)`
    - Preserve existing color scheme and other theme properties
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 6.6, 6.7, 6.8_

  - [ ]* 4.2 Write widget tests for theme integration
    - Test Theme.of(context).textTheme provides correct Poppins-based styles
    - Test all TextTheme properties are non-null
    - Test theme integration preserves existing color scheme
    - _Requirements: 10.8_

- [x] 5. Checkpoint - Verify foundation is working
  - Ensure all tests pass, ask the user if questions arise.

- [x] 6. Scan lib/ directory and identify all hardcoded TextStyle instances
  - [x] 6.1 Create migration analysis script
    - Create `tool/find_hardcoded_styles.dart` to scan all .dart files in lib/
    - Identify files with `TextStyle(` constructor calls
    - Identify files with `GoogleFonts.poppins(` calls that should use AppTypography
    - Generate report listing all files with hardcoded styles and line numbers
    - _Requirements: 5.1, 5.2_

  - [x] 6.2 Run migration analysis and document findings
    - Execute migration script on lib/ directory
    - Create migration checklist with all affected files
    - Prioritize files: mixed_mode_active_screen.dart, dashboard_screen.dart, private_visit_summary_screen.dart, visit_stats_card.dart, location_search_field.dart
    - Document current text style usage patterns for each file
    - _Requirements: 5.1, 5.2, 5.8_

- [x] 7. Migrate high-priority screen files
  - [x] 7.1 Migrate lib/screens/mixed_visits/mixed_mode_active_screen.dart
    - Replace all hardcoded TextStyle instances with AppTypography methods
    - Map font sizes to appropriate style categories (24px → headlineSmall, 14px → bodyMedium, etc.)
    - Preserve all color customizations using color parameter
    - Preserve all weight customizations using weight parameter
    - Verify visual appearance matches original
    - _Requirements: 5.3, 5.4, 5.5, 5.7, 5.8, 7.1, 7.2, 7.3_

  - [x] 7.2 Migrate lib/screens/dashboard/dashboard_screen.dart
    - Replace all hardcoded TextStyle instances with AppTypography methods
    - Update card titles, stat values, and labels to use appropriate styles
    - Preserve existing color scheme and visual hierarchy
    - _Requirements: 5.3, 5.4, 5.5, 5.7, 5.8, 7.1, 7.2, 7.3_

  - [x] 7.3 Migrate lib/screens/private_visits/private_visit_summary_screen.dart
    - Replace all hardcoded TextStyle instances with AppTypography methods
    - Update summary headers, detail text, and metadata labels
    - Preserve existing layout and spacing
    - _Requirements: 5.3, 5.4, 5.5, 5.7, 5.8, 7.1, 7.2, 7.3_

  - [x] 7.4 Migrate lib/widgets/visit_stats_card.dart
    - Replace all hardcoded TextStyle instances with AppTypography methods
    - Update stat labels and values to use appropriate hierarchy
    - Ensure responsive scaling works correctly for card content
    - _Requirements: 5.3, 5.4, 5.5, 5.7, 5.8, 7.1, 7.2, 7.3_

  - [x] 7.5 Migrate lib/widgets/location_search_field.dart
    - Replace all hardcoded TextStyle instances with AppTypography methods
    - Update input text, hint text, and label styles
    - Preserve input field appearance and behavior
    - _Requirements: 5.3, 5.4, 5.5, 5.7, 5.8, 7.1, 7.2, 7.3_

  - [ ]* 7.6 Write widget tests for migrated high-priority files
    - Test each migrated screen renders without errors
    - Test text widgets use AppTypography styles correctly
    - Test color overrides are applied in rendered widgets
    - Test responsive scaling updates on screen size changes
    - _Requirements: 10.5_

- [x] 8. Checkpoint - Verify high-priority migrations
  - Ensure all tests pass, ask the user if questions arise.

- [x] 9. Migrate remaining screen files
  - [x] 9.1 Scan and migrate all files in lib/screens/public_visits/
    - Replace hardcoded TextStyle in public_visit_active_screen.dart and related files
    - Apply same migration patterns as high-priority screens
    - _Requirements: 5.3, 5.4, 5.5, 5.6, 7.1, 7.2_

  - [x] 9.2 Scan and migrate all files in lib/screens/mixed_visits/ (remaining files)
    - Migrate mixed_mode_verification_screen.dart and any other files not yet migrated
    - Ensure consistent typography across all mixed visit screens
    - _Requirements: 5.3, 5.4, 5.5, 5.6, 7.1, 7.2_

  - [x] 9.3 Scan and migrate all files in lib/screens/private_visits/ (remaining files)
    - Migrate any remaining private visit screens not covered in task 7.3
    - Ensure consistent typography across all private visit screens
    - _Requirements: 5.3, 5.4, 5.5, 5.6, 7.1, 7.2_

  - [x] 9.4 Scan and migrate all widget files in lib/widgets/
    - Migrate visit_map_widget.dart and all other widget files
    - Update all reusable components to use AppTypography
    - Ensure widgets work correctly across different screen sizes
    - _Requirements: 5.3, 5.4, 5.5, 5.6, 7.1, 7.2_

  - [x] 9.5 Scan and migrate all remaining files in lib/
    - Migrate any files in lib/models/, lib/services/, lib/providers/ with text rendering
    - Migrate any dialog, bottom sheet, or modal implementations
    - Ensure complete coverage of all .dart files in lib/ directory
    - _Requirements: 5.3, 5.4, 5.5, 5.6, 7.1, 7.2_

  - [ ]* 9.6 Write integration tests for complete migration
    - Test all migrated screens render without errors
    - Test no hardcoded TextStyle instances remain (using migration script)
    - Test typography system works across different screen sizes
    - _Requirements: 10.7_

- [x] 10. Checkpoint - Verify all migrations complete
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 11. Performance validation and optimization
  - [ ] 11.1 Conduct performance profiling
    - Profile app startup time with typography system
    - Profile frame rendering times on screens with heavy text content
    - Measure memory usage of typography cache
    - Verify no performance degradation compared to hardcoded styles
    - _Requirements: 9.4, 9.6_

  - [ ] 11.2 Optimize caching and memory management
    - Implement cache size limit enforcement (100 entries max)
    - Add cache clearing on app lifecycle changes
    - Optimize cache key generation for better performance
    - Verify font loading happens once at startup without blocking UI
    - _Requirements: 9.1, 9.2, 9.3, 9.5, 9.6_

  - [ ]* 11.3 Write performance tests
    - Test typography system doesn't cause unnecessary widget rebuilds
    - Test cache hit rate is above 80% for typical usage
    - Test app bundle size increase is under 500KB
    - _Requirements: 9.4, 9.5_

- [ ] 12. Visual regression validation
  - [ ]* 12.1 Create golden file tests for key screens
    - Generate golden files for dashboard_screen.dart
    - Generate golden files for mixed_mode_active_screen.dart
    - Generate golden files for private_visit_summary_screen.dart
    - Compare rendered output before and after migration
    - _Requirements: 7.6, 10.7_

  - [ ] 12.2 Manual visual validation
    - Test app on mobile device (< 600px width)
    - Test app on tablet device (600-900px width)
    - Test app on desktop/large screen (> 900px width)
    - Verify text is readable and properly scaled on all devices
    - Verify no layout breaks or visual regressions
    - Compare screenshots before and after migration
    - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 7.6_

- [ ] 13. Documentation and developer experience
  - [ ] 13.1 Add documentation comments to all public APIs
    - Document all AppTypography methods with usage examples
    - Document ResponsiveScaler methods with parameter descriptions
    - Add style selection guide comments (when to use each style)
    - Add common pattern examples in code comments
    - _Requirements: 8.3, 8.5_

  - [ ] 13.2 Create developer guide document
    - Write quick start guide with import and usage examples
    - Create style selection reference table
    - Document common patterns (colored text, bold variants, custom modifications)
    - Add migration guide for future developers
    - _Requirements: 8.1, 8.2, 8.4, 8.6, 8.7_

- [x] 14. Final validation and cleanup
  - [x] 14.1 Run complete test suite
    - Execute all unit tests (typography, responsive_scaler)
    - Execute all widget tests (theme integration, migrated screens)
    - Execute all integration tests (migration validation)
    - Verify test coverage is at least 90% for typography system
    - _Requirements: 10.1, 10.2, 10.3, 10.4, 10.5, 10.6, 10.7, 10.8_

  - [x] 14.2 Code review and final adjustments
    - Review all migrated files for consistency
    - Verify no hardcoded TextStyle instances remain
    - Check for any deprecated code that can be removed
    - Ensure all files follow Flutter naming conventions
    - _Requirements: 5.6, 8.6_

  - [x] 14.3 Build and deploy validation
    - Build app for Android and iOS
    - Verify fonts are properly bundled in release builds
    - Test app on physical devices
    - Verify no runtime errors or font loading issues
    - _Requirements: 2.6, 7.4, 7.5_

- [x] 15. Final checkpoint - Implementation complete
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- Tasks marked with `*` are optional and can be skipped for faster MVP
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation throughout implementation
- Migration tasks preserve existing visual appearance (no regressions)
- All text styles will use Poppins font with responsive scaling
- The typography system is designed for easy maintenance and future extensions
