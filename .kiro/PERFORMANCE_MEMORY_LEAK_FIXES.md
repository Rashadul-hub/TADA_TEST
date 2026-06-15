# Performance & Memory Leak Fixes - TADA Tracking System

## 🚨 Critical Issues Found

### Issue #1: OSRM Service Never Disposed (CRITICAL)
**Problem:** OSRM service initialized once and never cleaned up
**Impact:** HTTP connections leak, memory accumulates
**Symptom:** App freeze after long-running visits

### Issue #2: Map Widget Freezes (CRITICAL)
**Problem:** Map rebuilds on every GPS point (every 1-2 seconds)
**Impact:** UI thread blocked with 92+ points
**Symptom:** "App isn't responding" dialog

### Issue #3: GPS Points Unbounded (CRITICAL)
**Problem:** All GPS points stored in memory without limits
**Impact:** Memory grows linearly (1-2 points/second)
**Symptom:** 1-hour visit = 3,600-7,200 points in RAM

### Issue #4: Service Listeners Leak (HIGH)
**Problem:** Background service listeners recreated but not cleaned up
**Impact:** Multiple subscriptions accumulate
**Symptom:** Memory usage increases over time

### Issue #5: Polyline Algorithm O(n²) (HIGH)
**Problem:** Expensive trigonometric calculations on main thread
**Impact:** Frame drops with 92+ points
**Symptom:** Janky map rendering

---

## 🔧 Fixes Required

### FIX #1: Implement OSRM Disposal

**File:** `lib/services/location/location_service.dart`

```dart
// ADD THIS CLASS
class OSRMServiceManager {
  static OSRMService? _osrmService;
  static bool _useOSRM = false;

  static void initializeOSRM(String osrmBaseUrl) {
    // Dispose previous instance if exists
    _osrmService?.dispose();
    
    _osrmService = OSRMService(baseUrl: osrmBaseUrl);
    _useOSRM = true;
    print('✅ [LocationService] OSRM initialized: $osrmBaseUrl');
  }

  static void disableOSRM() {
    _osrmService?.dispose();
    _osrmService = null;
    _useOSRM = false;
    print('⚠️  [LocationService] OSRM disabled and disposed');
  }

  static void dispose() {
    _osrmService?.dispose();
    _osrmService = null;
    _useOSRM = false;
  }

  static OSRMService? get osrmService => _osrmService;
  static bool get useOSRM => _useOSRM;
}
```

**File:** `lib/services/routing/osrm_service.dart`

```dart
class OSRMService {
  final String baseUrl;
  final Dio _dio;  // Add this
  static const int requestTimeoutSeconds = 10;

  OSRMService({required this.baseUrl}) : _dio = Dio() {
    print('🗺️  [OSRMService] Initialized with base URL: $baseUrl');
  }

  // ADD THIS METHOD
  void dispose() {
    _dio.close();
    print('🗺️  [OSRMService] Disposed and closed HTTP client');
  }
}
```

**File:** `lib/main.dart`

```dart
void main() async {
  // ... existing code ...
  
  // Initialize OSRM
  LocationService.initializeOSRM('https://router.project-osrm.org');
  
  // ADD THIS: Cleanup on app exit
  runApp(const MyApp());
  
  // Cleanup when app terminates
  WidgetsBinding.instance.addObserver(
    AppLifecycleObserver(),
  );
}

// ADD THIS CLASS
class AppLifecycleObserver extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      // Cleanup when app is completely closed
      OSRMServiceManager.dispose();
      print('🛑 [AppLifecycleObserver] App terminated, OSRM disposed');
    }
  }
}
```

---

### FIX #2: Debounce Map Updates

**File:** `lib/widgets/visit_map_widget.dart`

```dart
class _VisitMapWidgetContentState extends State<_VisitMapWidgetContent> {
  late MapController mapController;
  double? _lastZoom;
  DateTime? _lastRenderTime;
  int _renderCount = 0;
  
  // ADD THESE
  Timer? _mapUpdateDebounceTimer;
  static const Duration mapUpdateDebounce = Duration(milliseconds: 500);
  int _pendingPointCount = 0;

  @override
  void didUpdateWidget(_VisitMapWidgetContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    final oldLength = oldWidget.points.length;
    final newLength = widget.points.length;
    
    if (oldLength != newLength && widget.points.isNotEmpty) {
      _pendingPointCount = newLength - oldLength;
      
      // DEBOUNCE: Cancel previous timer and start new one
      _mapUpdateDebounceTimer?.cancel();
      _mapUpdateDebounceTimer = Timer(mapUpdateDebounce, () {
        if (mounted) {
          _updateMapWithBatchedPoints();
        }
      });
    }
  }

  // ADD THIS METHOD
  void _updateMapWithBatchedPoints() {
    if (!mounted || widget.points.isEmpty) return;
    
    final now = DateTime.now();
    final timeSinceLastRender = _lastRenderTime != null 
      ? now.difference(_lastRenderTime!).inMilliseconds 
      : 0;
    _renderCount++;
    
    print('🗺️  [VisitMapWidget] Batched update: +$_pendingPointCount points (Render #$_renderCount, ${timeSinceLastRender}ms since last)');
    
    // Move camera to current location
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.points.isNotEmpty) {
        final currentLocation = LatLng(
          widget.points.last.latitude,
          widget.points.last.longitude,
        );
        try {
          final headingRadians = widget.points.last.heading * 3.14159 / 180;
          mapController.moveAndRotate(
            currentLocation,
            _lastZoom ?? 19,
            headingRadians,
          );
        } catch (e) {
          print('⚠️  [VisitMapWidget] Error moving camera: $e');
        }
      }
    });
    
    _lastRenderTime = now;
    _pendingPointCount = 0;
  }

  @override
  void dispose() {
    _mapUpdateDebounceTimer?.cancel();  // ADD THIS
    super.dispose();
  }
}
```

---

### FIX #3: Implement GPS Point Limits

**File:** `lib/providers/visit_route_tracker_provider.dart`

```dart
class VisitRouteState {
  final List<LocationData> points;
  static const int maxPointsInMemory = 500;  // ADD THIS
  
  VisitRouteState({required this.points});

  VisitRouteState copyWith({List<LocationData>? points}) {
    return VisitRouteState(
      points: points ?? this.points,
    );
  }
}

// In the notifier, when adding points:
void _addPoint(LocationData newLoc) {
  var updatedPoints = [...state.points, newLoc];
  
  // LIMIT: Keep only last 500 points in memory
  if (updatedPoints.length > VisitRouteState.maxPointsInMemory) {
    final removed = updatedPoints.length - VisitRouteState.maxPointsInMemory;
    updatedPoints = updatedPoints.sublist(removed);
    print('🗑️  [VisitRouteTracker] Pruned $removed old points (keeping last ${VisitRouteState.maxPointsInMemory})');
  }
  
  state = VisitRouteState(points: updatedPoints);
}
```

---

### FIX #4: Cache SharedPreferences

**File:** `lib/services/location/background_location_service.dart`

```dart
class BackgroundLocationService {
  static SharedPreferences? _cachedPrefs;  // ADD THIS
  
  static Future<void> _collectLocationWithRetry(...) async {
    // Cache SharedPreferences instead of creating new instance
    _cachedPrefs ??= await SharedPreferences.getInstance();
    final prefs = _cachedPrefs!;
    
    // ... rest of code ...
  }
  
  // ADD THIS: Cleanup method
  static void dispose() {
    _cachedPrefs = null;
    print('🛑 [BackgroundLocationService] Disposed cached preferences');
  }
}
```

---

### FIX #5: Optimize Polyline Algorithm

**File:** `lib/widgets/visit_map_widget.dart`

```dart
// REPLACE the expensive _getPolylinePoints method with this:
List<LatLng> _getPolylinePoints(List<LocationData> points) {
  if (points.length <= 2) {
    return points.map((p) => LatLng(p.latitude, p.longitude)).toList();
  }

  // Use Ramer-Douglas-Peucker algorithm (O(n log n) instead of O(n²))
  final simplified = _rdpSimplify(
    points.map((p) => LatLng(p.latitude, p.longitude)).toList(),
    epsilon: 0.00005,  // ~5 meters at zoom 17
  );

  print('🗺️  [VisitMapWidget] Polyline optimized: ${points.length} → ${simplified.length} points (preserved ${((simplified.length / points.length) * 100).toStringAsFixed(1)}%)');
  return simplified;
}

// ADD THIS: Ramer-Douglas-Peucker algorithm
List<LatLng> _rdpSimplify(List<LatLng> points, {required double epsilon}) {
  if (points.length < 3) return points;

  double _perpendicularDistance(LatLng point, LatLng lineStart, LatLng lineEnd) {
    final dx = lineEnd.longitude - lineStart.longitude;
    final dy = lineEnd.latitude - lineStart.latitude;
    final num = (dy * point.longitude - dx * point.latitude + lineEnd.longitude * lineStart.latitude - lineEnd.latitude * lineStart.longitude).abs();
    final den = sqrt(dx * dx + dy * dy);
    return den == 0 ? 0 : num / den;
  }

  double maxDist = 0;
  int maxIndex = 0;

  for (int i = 1; i < points.length - 1; i++) {
    final dist = _perpendicularDistance(points[i], points.first, points.last);
    if (dist > maxDist) {
      maxDist = dist;
      maxIndex = i;
    }
  }

  if (maxDist > epsilon) {
    final left = _rdpSimplify(points.sublist(0, maxIndex + 1), epsilon: epsilon);
    final right = _rdpSimplify(points.sublist(maxIndex), epsilon: epsilon);
    return [...left.sublist(0, left.length - 1), ...right];
  } else {
    return [points.first, points.last];
  }
}
```

---

## 📋 Implementation Checklist

- [ ] **FIX #1**: Add OSRM disposal method
- [ ] **FIX #1**: Add OSRMServiceManager class
- [ ] **FIX #1**: Add AppLifecycleObserver to main.dart
- [ ] **FIX #2**: Add debounce timer to map widget
- [ ] **FIX #2**: Implement _updateMapWithBatchedPoints()
- [ ] **FIX #3**: Add maxPointsInMemory constant
- [ ] **FIX #3**: Implement point pruning logic
- [ ] **FIX #4**: Cache SharedPreferences instance
- [ ] **FIX #4**: Add dispose() method to BackgroundLocationService
- [ ] **FIX #5**: Replace polyline algorithm with RDP
- [ ] **FIX #5**: Add _rdpSimplify() method

---

## 🧪 Testing

### Test 1: Long-Running Visit (30+ minutes)
- Start visit
- Let it run for 30+ minutes
- Check memory usage (should stabilize, not grow)
- Check for "App isn't responding" dialog (should not appear)

### Test 2: Map Responsiveness
- Start visit
- Move around for 5+ minutes (collect 300+ points)
- Check map rendering (should be smooth, no jank)
- Check frame rate (should stay 60 FPS)

### Test 3: App Lifecycle
- Start visit
- Background app
- Foreground app
- End visit
- Check logs for proper cleanup

### Test 4: Memory Cleanup
- Start and end 5 visits
- Check memory usage (should not accumulate)
- Check for leaked listeners

---

## 📊 Expected Improvements

| Metric | Before | After |
|--------|--------|-------|
| Memory (1-hour visit) | 50-100 MB | 10-20 MB |
| Map render time (92 points) | 200-500ms | 50-100ms |
| Frame drops | Frequent | Rare |
| App freeze risk | High | Low |
| OSRM resource leak | Yes | No |

---

## 🎯 Priority

1. **Immediate (Today)**: FIX #1 (OSRM disposal) + FIX #3 (GPS limits)
2. **High (This week)**: FIX #2 (Map debounce) + FIX #5 (Polyline algorithm)
3. **Medium (Next week)**: FIX #4 (SharedPreferences caching)

---

## ⚠️ Important Notes

- Test each fix individually before combining
- Monitor memory usage with Android Studio Profiler
- Use `flutter run --profile` for accurate performance metrics
- Check logs for "Pruned X old points" messages
- Verify OSRM disposal in logs on app exit
