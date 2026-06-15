# Private Visit Active Screen - Detailed Code Changes

**File**: `lib/screens/private_visits/private_visit_active_screen.dart`  
**Date**: April 27, 2026  
**Status**: ✅ Complete

---

## CHANGE 1: Enhanced End Visit Handler

### BEFORE
```dart
Future<void> _handleEndVisit() async {
  final route = ref.read(visitRouteTrackerProvider);
  final locationTracking = ref.read(locationTrackingProvider);
  
  print('═══════════════════════════════════════════════════════════════');
  print('🛑 END VISIT SESSION INITIATED - PRIVATE VISIT MODE');
  // ... logging code ...
  print('═══════════════════════════════════════════════════════════════');
  
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('End Private Visit?'),
      content: Text(
        'GPS Distance: ${route.totalKm.toStringAsFixed(2)} km\n'
        'Duration: ${formatDuration(_elapsedSeconds)}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Continue'),
        ),
        TextButton(
          onPressed: () async {
            Navigator.pop(context);
            _timer.cancel();
            
            final verified = await PrototypeBackendService.instance
                .verifyVisitGeoTrail(route.points);
            
            if (!mounted) return;
            ref.read(visitRouteTrackerProvider.notifier).stopSession(clearSession: true);
            context.go('/private-visit-end', extra: {
              'startOdometer': widget.startOdometer,
              'geoDistance': verified.acceptedDistanceKm,
              'duration': _elapsedSeconds,
            });
          },
          child: const Text('End Visit'),
        ),
      ],
    ),
  );
}
```

### AFTER
```dart
Future<void> _handleEndVisit() async {
  final route = ref.read(visitRouteTrackerProvider);
  final locationTracking = ref.read(locationTrackingProvider);
  
  print('═══════════════════════════════════════════════════════════════');
  print('🛑 END VISIT SESSION INITIATED - PRIVATE VISIT MODE');
  // ... logging code ...
  print('═══════════════════════════════════════════════════════════════');
  
  _showEndVisitBottomSheet(route, locationTracking);
}
```

**Key Improvements**:
- Delegates to dedicated method for better code organization
- Cleaner separation of concerns
- Easier to maintain and test

---

## CHANGE 2: New Professional Bottom Sheet Method

### NEW METHOD
```dart
void _showEndVisitBottomSheet(VisitRouteState route, LocationTrackingState locationTracking) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setSheetState) {
        return Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            top: 24,
            left: 24,
            right: 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              
              // Title
              const Text(
                "End Private Visit",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                "Review your tracking data before ending",
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              const SizedBox(height: 24),

              // Summary Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.primary.withOpacity(0.2),
                  ),
                ),
                child: Column(
                  children: [
                    _buildSummaryRow(
                      "Starting Odometer",
                      "${widget.startOdometer.toStringAsFixed(1)} km",
                      Icons.speed,
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    _buildSummaryRow(
                      "GPS Distance",
                      "${route.totalKm.toStringAsFixed(2)} km",
                      Icons.location_on,
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    _buildSummaryRow(
                      "Duration",
                      formatDuration(_elapsedSeconds),
                      Icons.timer,
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    _buildSummaryRow(
                      "GPS Samples",
                      "${route.points.length} points",
                      Icons.pin_drop,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Info Box
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.blue.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.blue[700],
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Your odometer reading will be verified against this GPS distance.',
                        style: TextStyle(
                          color: Colors.blue[900],
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: Colors.grey[300]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Continue Tracking",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        _timer.cancel();
                        
                        // Show loading dialog
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (ctx) => Center(
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const CircularProgressIndicator(
                                    color: AppTheme.primary,
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    "Verifying GPS Trail...",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                        
                        try {
                          final verified = await PrototypeBackendService.instance
                              .verifyVisitGeoTrail(route.points);
                          
                          if (!mounted) return;
                          
                          // Close loading dialog
                          Navigator.pop(context);
                          
                          // Clear session and navigate
                          ref.read(visitRouteTrackerProvider.notifier).stopSession(clearSession: true);
                          context.go('/private-visit-end', extra: {
                            'startOdometer': widget.startOdometer,
                            'geoDistance': verified.acceptedDistanceKm,
                            'duration': _elapsedSeconds,
                          });
                        } catch (e) {
                          if (!mounted) return;
                          
                          // Close loading dialog
                          Navigator.pop(context);
                          
                          // Show error
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Verification failed: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "End Visit",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
}
```

**Key Features**:
- Professional bottom sheet design
- Handle bar for visual feedback
- Summary card with all metrics
- Icons for each metric
- Loading dialog during verification
- Error handling with try-catch
- Proper navigation on success

---

## CHANGE 3: New Summary Row Helper Method

### NEW METHOD
```dart
Widget _buildSummaryRow(String label, String value, IconData icon) {
  return Row(
    children: [
      Icon(icon, size: 20, color: AppTheme.primary),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
```

**Benefits**:
- Reusable component
- Consistent styling
- Easy to maintain
- Reduces code duplication

---

## CHANGE 4: Redesigned Build Method

### BEFORE (Partial)
```dart
@override
Widget build(BuildContext context) {
  final route = ref.watch(visitRouteTrackerProvider);
  final locationTracking = ref.watch(locationTrackingProvider);
  final totalKm = route.totalKm;

  return Scaffold(
    appBar: AppBar(
      title: const Text('Private Visit Active'),
      elevation: 0,
      backgroundColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
        onPressed: () => context.go('/dashboard'),
      ),
    ),
    backgroundColor: AppTheme.bgLight,
    body: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.red.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Private Visit Mode - Odometer Tracking',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // ... more cards ...
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _handleEndVisit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'End Visit',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
```

### AFTER (Partial)
```dart
@override
Widget build(BuildContext context) {
  final route = ref.watch(visitRouteTrackerProvider);
  final locationTracking = ref.watch(locationTrackingProvider);
  final totalKm = route.totalKm;

  return Scaffold(
    appBar: AppBar(
      title: const Text('Private Visit Tracking'),
      elevation: 0,
      backgroundColor: Colors.white,
      foregroundColor: AppTheme.textPrimary,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.close),
        onPressed: () => context.go('/dashboard'),
      ),
    ),
    backgroundColor: AppTheme.bgLight,
    body: Stack(
      children: [
        SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status Banner - Modern Design
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.red.withOpacity(0.1),
                        Colors.red.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.red.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Odometer Tracking Active',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                
                // Map with rounded corners
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: VisitMapWidget(
                        locationPoints: route.points,
                        title: 'GPS Route Map',
                        height: 280,
                      ),
                    ),
                    // Full-screen button
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        elevation: 4,
                        child: InkWell(
                          onTap: () => _showFullScreenMap(route.points),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            child: const Icon(
                              Icons.fullscreen,
                              color: AppTheme.primary,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Two Column Layout
                Row(
                  children: [
                    Expanded(
                      child: Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.grey[200]!),
                        ),
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.speed, size: 18, color: AppTheme.primary),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Start Odometer',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${widget.startOdometer.toStringAsFixed(1)} km',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.grey[200]!),
                        ),
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.location_on, size: 18, color: Colors.green),
                                  const SizedBox(width: 8),
                                  Text(
                                    'GPS Distance',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${totalKm.toStringAsFixed(2)} km',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${route.points.length} samples',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 100), // Space for bottom button
              ],
            ),
          ),
        ),

        // Floating End Visit Button
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _handleEndVisit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.stop_circle_outlined, size: 20),
                    SizedBox(width: 10),
                    Text(
                      'END VISIT SESSION',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
```

**Key Improvements**:
- Gradient status banner
- Rounded corners on map
- Two-column layout for metrics
- Floating action button
- Better spacing and hierarchy
- Stack layout for floating button
- Professional appearance

---

## SUMMARY OF CHANGES

| Component | Change | Benefit |
|-----------|--------|---------|
| End Visit Handler | Delegates to bottom sheet | Better code organization |
| Bottom Sheet | New professional design | Better UX, loading state, error handling |
| Summary Row | New helper method | Reusable, consistent styling |
| Status Banner | Added gradient | Modern appearance |
| Layout | Two-column for metrics | Better use of space |
| Button | Floating at bottom | Always visible, won't be hidden |
| Map | Rounded corners | Professional appearance |
| Icons | Added throughout | Visual clarity |
| Error Handling | Try-catch added | Graceful failure handling |
| Loading State | Loading dialog added | User feedback during verification |

---

## FILES MODIFIED

- `lib/screens/private_visits/private_visit_active_screen.dart`
  - Enhanced `_handleEndVisit()` method
  - New `_showEndVisitBottomSheet()` method
  - New `_buildSummaryRow()` helper method
  - Redesigned `build()` method
  - Updated imports

---

## TESTING RECOMMENDATIONS

1. Test End Visit button opens bottom sheet
2. Verify all metrics display correctly
3. Test Continue button closes bottom sheet
4. Test End Visit button shows loading dialog
5. Verify loading dialog closes after verification
6. Test error handling if verification fails
7. Verify navigation to next screen
8. Test on different screen sizes
9. Verify all icons display correctly
10. Check spacing and alignment

