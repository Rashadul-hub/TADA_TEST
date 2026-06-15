# Map Zoom Level Configuration Guide

## 📍 Where to Change Zoom Levels

All map zoom configurations are in: **`lib/widgets/visit_map_widget.dart`**

---

## 🎯 Current Zoom Levels

### **1. Initial Zoom (Default)**
**Location**: Line 360
```dart
initialZoom: _lastZoom ?? 17,
```

**What it does**: Sets the zoom level when map first loads
**Current value**: `17` (street level)
**Range**: `1` (world view) to `19` (building level)

---

### **2. Camera Movement Zoom**
**Location**: Line 275
```dart
mapController.moveAndRotate(
  currentLocation,
  _lastZoom ?? 17,  // ← Zoom level here
  headingRadians,
);
```

**What it does**: Sets zoom when following user's location
**Current value**: `17` (street level)

---

### **3. Maximum Zoom**
**Location**: Line 373
```dart
TileLayer(
  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  userAgentPackageName: 'com.example.tada_tracking_system',
  maxZoom: 19,  // ← Maximum zoom limit
),
```

**What it does**: Prevents zooming in beyond this level
**Current value**: `19` (maximum detail)

---

## 🔧 How to Change Zoom Levels

### **Option 1: Change Default Zoom (Recommended)**

Create a constant at the top of the file:

```dart
class _VisitMapWidgetContentState extends State<_VisitMapWidgetContent> {
  late MapController mapController;
  double? _lastZoom;
  
  // ADD THIS CONSTANT
  static const double defaultZoom = 17.0;  // ← Change this value
  
  // ... rest of code
}
```

Then replace all `17` with `defaultZoom`:

```dart
// Line 275
mapController.moveAndRotate(
  currentLocation,
  _lastZoom ?? defaultZoom,  // ← Use constant
  headingRadians,
);

// Line 360
initialZoom: _lastZoom ?? defaultZoom,  // ← Use constant
```

---

### **Option 2: Quick Change (Simple)**

Just change the numbers directly:

**For closer zoom (more detail):**
```dart
initialZoom: _lastZoom ?? 18,  // Closer view
```

**For farther zoom (wider view):**
```dart
initialZoom: _lastZoom ?? 15,  // Wider view
```

---

## 📊 Zoom Level Reference

| Zoom Level | View Type | Use Case |
|------------|-----------|----------|
| **1-3** | World | Continents |
| **4-6** | Country | Large regions |
| **7-10** | State/Province | Cities |
| **11-13** | City | Neighborhoods |
| **14-16** | District | Streets |
| **17** ⭐ | Street (Current) | **Default - Good for driving** |
| **18** | Building | Very detailed |
| **19** | Maximum | Extreme detail |

---

## 🎨 Recommended Zoom Levels by Use Case

### **For Driving/Private Visits:**
```dart
static const double defaultZoom = 17.0;  // ✅ Current (Good)
```
- Shows streets clearly
- Good for navigation
- Not too close, not too far

### **For Walking/Detailed Tracking:**
```dart
static const double defaultZoom = 18.0;  // Closer view
```
- More building detail
- Better for pedestrian navigation

### **For Overview/Long Distance:**
```dart
static const double defaultZoom = 15.0;  // Wider view
```
- See more area at once
- Good for long routes
- Less detail

### **For City-Wide View:**
```dart
static const double defaultZoom = 13.0;  // Very wide
```
- See entire city
- Good for route planning

---

## 🔄 Dynamic Zoom (Advanced)

If you want zoom to change based on speed:

```dart
double _calculateZoom(double speed) {
  // speed in m/s
  if (speed > 20) return 15.0;  // Fast (highway)
  if (speed > 10) return 16.0;  // Medium (city)
  if (speed > 5) return 17.0;   // Slow (street)
  return 18.0;                   // Stopped (detailed)
}

// Then use it:
mapController.moveAndRotate(
  currentLocation,
  _calculateZoom(widget.points.last.speed),
  headingRadians,
);
```

---

## 🎯 Quick Changes Summary

### **Want Closer View (More Detail)?**
Change `17` to `18` or `19`

### **Want Wider View (See More Area)?**
Change `17` to `15` or `16`

### **Want to Lock Zoom (Prevent User Zoom)?**
Add to MapOptions:
```dart
MapOptions(
  initialZoom: 17,
  minZoom: 17,  // ← Add this
  maxZoom: 17,  // ← Add this
  // ... other options
)
```

---

## 📝 Example: Change to Zoom 18

**Step 1**: Open `lib/widgets/visit_map_widget.dart`

**Step 2**: Find line 275 and change:
```dart
// FROM:
_lastZoom ?? 17,

// TO:
_lastZoom ?? 18,
```

**Step 3**: Find line 360 and change:
```dart
// FROM:
initialZoom: _lastZoom ?? 17,

// TO:
initialZoom: _lastZoom ?? 18,
```

**Step 4**: Save and hot reload!

---

## ⚠️ Important Notes

1. **User Can Still Zoom**: Users can pinch to zoom in/out unless you lock it
2. **_lastZoom Preserves**: The `_lastZoom` variable remembers user's zoom preference
3. **Performance**: Higher zoom = more tiles to load = slightly slower
4. **Tile Availability**: OpenStreetMap provides tiles up to zoom 19

---

## 🧪 Testing Different Zoom Levels

Try these values and see what works best:
- **15**: Wide view (see whole route)
- **16**: Balanced (good overview)
- **17**: Current (street level) ⭐
- **18**: Detailed (building level)
- **19**: Maximum (extreme detail)

---

## 📍 Files to Modify

**Only one file needs changes:**
- `lib/widgets/visit_map_widget.dart`
  - Line 275: Camera movement zoom
  - Line 360: Initial zoom
  - Line 373: Maximum zoom (optional)

---

## 🎉 Quick Answer

**To change zoom level, edit these two lines in `lib/widgets/visit_map_widget.dart`:**

1. **Line 275**: `_lastZoom ?? 17,` → Change `17` to your desired zoom
2. **Line 360**: `initialZoom: _lastZoom ?? 17,` → Change `17` to your desired zoom

**Recommended values:**
- **15** = Wide view
- **17** = Current (good for driving) ⭐
- **18** = Closer view
