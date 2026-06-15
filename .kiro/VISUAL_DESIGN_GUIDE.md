# Visual Design Guide - Private Mode UI

## Design Philosophy

**Premium. Modern. Professional.**

Every screen in the Private Mode workflow has been designed with a focus on:
- **Clarity**: Clear visual hierarchy and information architecture
- **Consistency**: Unified design language across all screens
- **Feedback**: Immediate visual feedback for user actions
- **Beauty**: Premium, modern aesthetic
- **Performance**: Smooth animations without lag

## Color Palette

### Primary Colors
```
🔵 Primary Blue: AppTheme.primary
   Used for: Main actions, highlights, headers
   Opacity Variants: 0.05, 0.1, 0.15, 0.2

✅ Success Green: Colors.green
   Used for: Positive states, confirmations
   Opacity Variants: 0.05, 0.1, 0.15

⚠️ Warning Orange: Colors.orange
   Used for: Caution states, warnings
   Opacity Variants: 0.05, 0.1, 0.12

❌ Error Red: Colors.red
   Used for: Errors, required fields
   Opacity Variants: 0.05, 0.1, 0.3
```

### Background Colors
```
🌫️ Light Background: AppTheme.bgLight
   Used for: Main background

⚪ White: Colors.white
   Used for: Cards, surfaces

🩶 Grey 50: Colors.grey[50]
   Used for: Input backgrounds

🩶 Grey 200: Colors.grey[200]
   Used for: Borders

🩶 Grey 600: Colors.grey[600]
   Used for: Secondary text
```

## Typography Hierarchy

### Level 1: Headers
```
Font Size: 16-17px
Weight: FontWeight.w700
Letter Spacing: 0.3px
Color: AppTheme.textPrimary
Usage: Screen titles, section headers
```

### Level 2: Labels
```
Font Size: 13-14px
Weight: FontWeight.w700
Letter Spacing: 0.2px
Color: Colors.grey[800]
Usage: Card titles, field labels
```

### Level 3: Values
```
Font Size: 16-20px
Weight: FontWeight.w700
Letter Spacing: 0.3-0.5px
Color: AppTheme.textPrimary
Usage: Important data, amounts, readings
```

### Level 4: Body
```
Font Size: 12-13px
Weight: FontWeight.w500-w600
Color: Colors.grey[600]
Usage: Descriptions, helper text
```

### Level 5: Small
```
Font Size: 11-12px
Weight: FontWeight.w500
Color: Colors.grey[500]
Usage: Secondary information, hints
```

## Spacing System

### Vertical Spacing
```
🔲 Section Gap: 24px
   Between major sections

🔲 Card Gap: 20px
   Between cards

🔲 Element Gap: 14px
   Between elements within card

🔲 Small Gap: 12px
   Between small elements

🔲 Tiny Gap: 4-6px
   Between text lines
```

### Horizontal Spacing
```
🔲 Card Padding: 18-20px
   Inside cards

🔲 Button Padding: 16px
   Around buttons

🔲 Icon Gap: 8-12px
   Between icon and text
```

## Border Radius System

### Radius Values
```
🔘 Large: 20px
   Header cards, premium containers

🔘 Medium: 18px
   Standard cards, image containers

🔘 Small: 14px
   Buttons, input fields, icon containers

🔘 Tiny: 8-10px
   Small icon backgrounds
```

## Shadow System

### Subtle Shadow
```
Color: black.withOpacity(0.06-0.08)
Blur: 16-20px
Offset: (0, 6-8)
Usage: Cards, containers
```

### Enhanced Shadow
```
Color: black.withOpacity(0.12)
Blur: 20px
Offset: (0, -8)
Usage: Floating buttons, important elements
```

### Minimal Shadow
```
Color: black.withOpacity(0.04-0.06)
Blur: 12-16px
Offset: (0, 4-6)
Usage: Status banners, info boxes
```

## Animation System

### Animation Timings
```
⚡ Fast: 300-400ms
   Quick feedback animations

⚡ Normal: 500ms
   Standard animations

⚡ Slow: 600-700ms
   Emphasis animations
```

### Animation Types
```
🎬 Fade In: 400-500ms
   Element appearance

🎬 Slide Y: 0.1-0.2 offset
   Entrance animations

🎬 Scale: 0.5-1.0
   Emphasis animations

🎬 Stagger: 100-500ms delay
   Sequential animations
```

### Animation Patterns

**Header Card**
```
Fade In (400ms) + Slide Y (-0.2)
Smooth entrance from top
```

**Summary Card**
```
Fade In (500ms, delay 200ms) + Slide Y (0.1)
Staggered entrance from bottom
```

**Input Card**
```
Fade In (500ms, delay 300ms) + Slide Y (0.1)
Staggered entrance from bottom
```

**Photo Card**
```
Fade In (500ms, delay 400ms) + Slide Y (0.1)
Staggered entrance from bottom
```

**Info Box**
```
Fade In (500ms, delay 500ms) + Slide Y (0.1)
Staggered entrance from bottom
```

## Component Styles

### Premium Header Card
```
Gradient: primary.withOpacity(0.15) → primary.withOpacity(0.05)
Border: 1.5px, primary.withOpacity(0.2)
Radius: 18px
Padding: 20px
Shadow: Subtle (0.06 opacity, 16px blur)
Icon Container: 12px padding, 0.15 opacity background
```

### Standard Card
```
Border: 1.5px, Colors.grey[200]
Radius: 18px
Padding: 18-20px
Background: Colors.white
Elevation: 0 (flat design)
```

### Input Field
```
Radius: 14px
Background: Colors.grey[50]
Border: None (enabled)
Focused Border: 2.5px primary color
Padding: 16px horizontal, 16px vertical
Font Size: 20px, w700
```

### Floating Button
```
Height: 56px
Radius: 14px
Elevation: 0 (flat)
Shadow: Enhanced (0.12 opacity, 20px blur)
Padding: 16px
Font Size: 16px, w700
Letter Spacing: 0.8px
```

### Status Banner
```
Gradient: Color-specific (0.12 → 0.05 opacity)
Border: 1.5px, Color.withOpacity(0.3)
Radius: 14px
Padding: 14px horizontal, 12px vertical
Icon: 12px circle
Font: 14px, w700
```

### Info Box
```
Gradient: Color-specific (0.08 → 0.03 opacity)
Border: 1.5px, Color.withOpacity(0.2)
Radius: 14px
Padding: 16px
Icon: 20px in container
Font: 12-13px, w500-w600
```

## Icon System

### Icon Sizes
```
🎯 Large: 32px
   Status icons, emphasis

🎯 Medium: 26px
   Header icons

🎯 Standard: 20px
   Labels, buttons

🎯 Small: 18px
   Inline icons

🎯 Tiny: 12px
   Status indicators
```

### Icon Containers
```
Padding: 8-14px
Radius: 8-12px
Background: Color.withOpacity(0.1-0.15)
Icon Color: Matching color
```

## State Indicators

### Success State
```
Icon: Icons.check_circle
Color: Colors.green
Background: Colors.green[100]
Border: Colors.green.withOpacity(0.5)
```

### Warning State
```
Icon: Icons.warning_amber
Color: Colors.orange
Background: Colors.orange[100]
Border: Colors.orange.withOpacity(0.5)
```

### Error State
```
Icon: Icons.error_outline
Color: Colors.red
Background: Colors.red[100]
Border: Colors.red.withOpacity(0.3)
```

### Loading State
```
Icon: CircularProgressIndicator
Color: AppTheme.primary
Size: 24px
Stroke Width: 2.5
```

## Responsive Design

### Mobile (Default)
```
Padding: 20px
Font Sizes: As defined
Spacing: As defined
Button Height: 56px
```

### Tablet
```
Padding: 24px
Font Sizes: +2px
Spacing: +4px
Button Height: 56px
```

## Accessibility Standards

### Color Contrast
```
Text on white: Minimum 4.5:1 ratio
Text on colored: Minimum 3:1 ratio
Icons: Minimum 3:1 ratio
```

### Touch Targets
```
Minimum: 48x48px
Buttons: 56px height
Icons: 20-32px
```

### Typography
```
Minimum font size: 11px (secondary info)
Standard font size: 12-14px (body)
Header font size: 16-17px
```

## Design Tokens

```dart
// Colors
const primaryBlue = AppTheme.primary;
const successGreen = Colors.green;
const warningOrange = Colors.orange;
const errorRed = Colors.red;

// Spacing
const sectionGap = 24.0;
const cardGap = 20.0;
const elementGap = 14.0;
const smallGap = 12.0;

// Border Radius
const largeRadius = 20.0;
const mediumRadius = 18.0;
const smallRadius = 14.0;
const tinyRadius = 8.0;

// Typography
const headerStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w700,
  letterSpacing: 0.3,
);

// Animations
const fastDuration = Duration(milliseconds: 400);
const normalDuration = Duration(milliseconds: 500);
const slowDuration = Duration(milliseconds: 600);
```

## Implementation Checklist

When creating new screens or components:

- ✅ Use defined color palette
- ✅ Apply consistent spacing
- ✅ Use standard border radius
- ✅ Add appropriate shadows
- ✅ Include smooth animations
- ✅ Maintain typography hierarchy
- ✅ Ensure accessibility standards
- ✅ Test on multiple devices
- ✅ Follow design tokens
- ✅ Maintain consistency

## Quality Checklist

- ✅ Consistent color usage
- ✅ Proper spacing throughout
- ✅ Smooth animations
- ✅ Clear visual hierarchy
- ✅ Accessible contrast ratios
- ✅ Responsive design
- ✅ Professional appearance
- ✅ Intuitive interactions
- ✅ Fast performance
- ✅ Error handling feedback

---

This design guide ensures all Private Mode screens maintain a cohesive, professional, and beautiful appearance while providing excellent user experience.
