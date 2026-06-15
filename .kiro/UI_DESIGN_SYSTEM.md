# Private Mode UI Design System

## Premium Design Language

### Core Design Principles
1. **Clarity**: Clear visual hierarchy and information architecture
2. **Consistency**: Unified design across all screens
3. **Feedback**: Immediate visual feedback for user actions
4. **Accessibility**: Proper contrast and readable typography
5. **Performance**: Smooth animations without lag
6. **Beauty**: Premium, modern aesthetic

## Color Palette

### Primary Colors
```
Primary Blue: AppTheme.primary (used for main actions and highlights)
Success Green: Colors.green (for positive states)
Warning Orange: Colors.orange (for caution states)
Error Red: Colors.red (for errors and required fields)
```

### Background Colors
```
Light Background: AppTheme.bgLight (main background)
White: Colors.white (cards and surfaces)
Grey 50: Colors.grey[50] (input backgrounds)
Grey 200: Colors.grey[200] (borders)
Grey 600: Colors.grey[600] (secondary text)
```

### Gradient Combinations
```
Primary Gradient: primary.withOpacity(0.15) → primary.withOpacity(0.05)
Orange Gradient: orange.withOpacity(0.12) → orange.withOpacity(0.05)
Blue Gradient: blue.withOpacity(0.08) → blue.withOpacity(0.03)
```

## Typography System

### Font Weights
- **Bold**: FontWeight.w700 (headers, labels, values)
- **Semi-Bold**: FontWeight.w600 (secondary labels)
- **Medium**: FontWeight.w500 (body text, descriptions)

### Font Sizes & Usage
```
Header: 16-17px, w700, letterSpacing 0.3
  → Screen titles, section headers

Label: 13-14px, w700, letterSpacing 0.2
  → Card titles, field labels

Value: 16-20px, w700, letterSpacing 0.3-0.5
  → Important data, amounts, readings

Body: 12-13px, w500-w600
  → Descriptions, helper text

Small: 11-12px, w500
  → Secondary information, hints
```

## Spacing System

### Vertical Spacing
```
Section Gap: 24px (between major sections)
Card Gap: 20px (between cards)
Element Gap: 14px (between elements within card)
Small Gap: 12px (between small elements)
Tiny Gap: 4-6px (between text lines)
```

### Horizontal Spacing
```
Card Padding: 18-20px (inside cards)
Button Padding: 16px (around buttons)
Icon Gap: 8-12px (between icon and text)
```

## Border Radius System

### Radius Values
```
Large: 20px (header cards, premium containers)
Medium: 18px (standard cards)
Small: 14px (buttons, input fields, icon containers)
Tiny: 8-10px (small icon backgrounds)
```

## Shadow System

### Shadow Styles
```
Subtle Shadow:
  - Color: black.withOpacity(0.06-0.08)
  - Blur: 16-20px
  - Offset: (0, 6-8)
  - Use: Cards, containers

Enhanced Shadow:
  - Color: black.withOpacity(0.12)
  - Blur: 20px
  - Offset: (0, -8)
  - Use: Floating buttons, important elements

Minimal Shadow:
  - Color: black.withOpacity(0.06)
  - Blur: 16px
  - Offset: (0, 6)
  - Use: Status banners, info boxes
```

## Animation System

### Animation Timings
```
Fast: 300-400ms (quick feedback)
Normal: 500ms (standard animations)
Slow: 600-700ms (emphasis animations)
```

### Animation Types
```
Fade In: 400-500ms
  → Used for element appearance

Slide Y: 0.1-0.2 offset
  → Used for entrance animations

Scale: 0.5-1.0
  → Used for emphasis animations

Stagger Delay: 100-500ms
  → Used for sequential animations
```

### Animation Patterns
```
Header Card:
  - Fade In (400ms) + Slide Y (-0.2)
  
Summary Card:
  - Fade In (500ms, delay 200ms) + Slide Y (0.1)
  
Input Card:
  - Fade In (500ms, delay 300ms) + Slide Y (0.1)
  
Photo Card:
  - Fade In (500ms, delay 400ms) + Slide Y (0.1)
  
Info Box:
  - Fade In (500ms, delay 500ms) + Slide Y (0.1)
```

## Component Styles

### Cards
```
Elevation: 0 (flat design)
Border Radius: 18px
Border: 1.5px, Colors.grey[200]
Background: Colors.white
Padding: 18-20px
Shadow: Subtle (optional)
```

### Input Fields
```
Border Radius: 14px
Background: Colors.grey[50]
Border: None (enabled)
Focused Border: 2.5px primary color
Padding: 16px horizontal, 16px vertical
Font Size: 20px, w700
```

### Buttons
```
Border Radius: 14px
Elevation: 0 (flat)
Padding: 56px height
Font Size: 16px, w700
Letter Spacing: 0.8px
Shadow: Enhanced (bottom buttons)
```

### Status Banners
```
Border Radius: 14px
Border: 1.5px
Padding: 14px horizontal, 12px vertical
Gradient: Color-specific
Icon: 12px circle
Font: 14px, w700
```

### Info Boxes
```
Border Radius: 14px
Border: 1.5px
Padding: 16px
Gradient: Color-specific
Icon: 20px in container
Font: 12-13px, w500-w600
```

## Icon System

### Icon Sizes
```
Large: 32px (status icons, emphasis)
Medium: 26px (header icons)
Standard: 20px (labels, buttons)
Small: 18px (inline icons)
Tiny: 12px (status indicators)
```

### Icon Containers
```
Size: 8-14px padding
Border Radius: 8-12px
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

### Padding
- Mobile: 20px (standard)
- Tablet: 24px (increased)

### Font Scaling
- Mobile: Base sizes as defined
- Tablet: +2px for readability

### Spacing Scaling
- Mobile: Base spacing as defined
- Tablet: +4px for breathing room

## Accessibility

### Color Contrast
- Text on white: Minimum 4.5:1 ratio
- Text on colored: Minimum 3:1 ratio
- Icons: Minimum 3:1 ratio

### Touch Targets
- Minimum: 48x48px
- Buttons: 56px height
- Icons: 20-32px

### Typography
- Minimum font size: 11px (secondary info)
- Standard font size: 12-14px (body)
- Header font size: 16-17px

## Implementation Guidelines

### When Creating New Screens
1. Use defined color palette
2. Apply consistent spacing
3. Use standard border radius
4. Add appropriate shadows
5. Include smooth animations
6. Maintain typography hierarchy
7. Ensure accessibility standards
8. Test on multiple devices

### When Updating Existing Screens
1. Maintain design consistency
2. Update to use new system
3. Add animations where appropriate
4. Improve visual hierarchy
5. Enhance user feedback
6. Test thoroughly

## Design Tokens Summary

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

This design system ensures all Private Mode screens maintain a cohesive, professional, and beautiful appearance while providing excellent user experience.
