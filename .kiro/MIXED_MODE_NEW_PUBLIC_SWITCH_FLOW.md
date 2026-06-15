# MIXED MODE - NEW PUBLIC MODE SWITCH FLOW

## CHANGES MADE

### ❌ REMOVED
- Simple mode switching with just odometer input
- Travel cost dialog
- Simple segment counting on mode switch

### ✅ ADDED
- Comprehensive PUBLIC mode entry flow
- 3-field form for PUBLIC mode:
  1. Last Odometer Number (user input)
  2. Current Location Name (user input + auto-fetch lat/lng)
  3. Destination Location Name (user input + auto-fetch lat/lng)
- Location validation with coordinates display
- Enhanced logging for PUBLIC mode entry

---

## NEW PUBLIC MODE SWITCH FLOW

### STEP 1: USER CLICKS "PUBLIC" BUTTON
- Only available when in PRIVATE mode
- Opens comprehensive PUBLIC mode setup dialog

### STEP 2: PUBLIC MODE SETUP DIALOG
Shows 3 required fields:

#### Field 1: Last Odometer Number
```
Input: User enters last odometer reading (e.g., 1010 km)
Validation:
├─ Must not be empty
├─ Must be valid number
├─ Must be > start odometer
└─ Error shown if invalid
```

#### Field 2: Current Location Name
```
Input: User enters current location name (e.g., "Downtown Market")
Auto-fetch:
├─ On input change, system fetches lat/lng from backend
├─ Shows coordinates below field (e.g., "28.6139, 77.2090")
├─ Green checkmark appears when location found
└─ Error shown if location not found
```

#### Field 3: Destination Location Name
```
Input: User enters destination location name (e.g., "Airport Terminal")
Auto-fetch:
├─ On input change, system fetches lat/lng from backend
├─ Shows coordinates below field (e.g., "28.5721, 77.1884")
├─ Green checkmark appears when location found
└─ Error shown if location not found
```

### STEP 3: VALIDATION
All fields must be valid:
- ✓ Last odometer > start odometer
- ✓ Current location name not empty
- ✓ Current location found (lat/lng fetched)
- ✓ Destination location name not empty
- ✓ Destination location found (lat/lng fetched)

### STEP 4: SUBMIT
On "Start PUBLIC Mode" button:
1. Increment PRIVATE segment counter: `_privateSegments++`
2. Switch mode: `_currentMode = 'public'`
3. Show success notification with location details
4. Print comprehensive logging
5. Dialog closes

---

## SWITCHING BACK TO PRIVATE MODE

### STEP 1: USER CLICKS "PRIVATE" BUTTON
- Only available when in PUBLIC mode
- Immediately switches back to PRIVATE (no dialog)

### STEP 2: SWITCH LOGIC
1. Increment PUBLIC segment counter: `_publicSegments++`
2. Switch mode: `_currentMode = 'private'`
3. Show success notification
4. Print logging

---

## COMPLETE EXAMPLE FLOW

```
Start: PRIVATE mode
├─ _privateSegments = 0
├─ _publicSegments = 0

User clicks "Public" button
├─ Dialog opens with 3 fields
├─ User enters:
│  ├─ Last Odometer: 1010 km
│  ├─ Current Location: "Downtown Market"
│  │  └─ Auto-fetches: 28.6139, 77.2090
│  └─ Destination: "Airport Terminal"
│     └─ Auto-fetches: 28.5721, 77.1884
├─ User clicks "Start PUBLIC Mode"
├─ Increment PRIVATE: _privateSegments = 1
├─ Switch mode: _currentMode = 'public'
└─ Success notification

User drives in PUBLIC mode...

User clicks "Private" button
├─ Increment PUBLIC: _publicSegments = 1
├─ Switch mode: _currentMode = 'private'
└─ Success notification

User drives in PRIVATE mode...

User clicks "Public" button again
├─ Dialog opens with 3 fields
├─ User enters new details
├─ Increment PRIVATE: _privateSegments = 2
├─ Switch mode: _currentMode = 'public'
└─ Success notification

Final result:
├─ _privateSegments = 2
├─ _publicSegments = 1
└─ Total segments = 3
```

---

## DATA COLLECTED FOR PUBLIC MODE

When user switches to PUBLIC mode, the following data is captured:

```
{
  "lastOdometer": 1010.0,
  "currentLocationName": "Downtown Market",
  "currentLocationLat": "28.6139",
  "currentLocationLng": "77.2090",
  "destinationLocationName": "Airport Terminal",
  "destinationLocationLat": "28.5721",
  "destinationLocationLng": "77.1884",
  "switchTime": DateTime.now(),
  "segmentNumber": 1
}
```

---

## LOCATION AUTO-FETCH LOGIC

### Current Implementation (Placeholder)
```dart
onChanged: (value) {
  if (value.isNotEmpty) {
    setDialogState(() {
      currentLocationLat = '28.6139';
      currentLocationLng = '77.2090';
    });
  }
}
```

### Backend Integration Needed
```dart
onChanged: (value) async {
  if (value.isNotEmpty) {
    try {
      final result = await LocationService.fetchLocationCoordinates(value);
      if (result != null) {
        setDialogState(() {
          currentLocationLat = result.latitude;
          currentLocationLng = result.longitude;
        });
      } else {
        // Location not found
        setDialogState(() {
          currentLocationLat = null;
          currentLocationLng = null;
        });
      }
    } catch (e) {
      // Error fetching location
    }
  }
}
```

---

## VALIDATION RULES

### Last Odometer
- ✓ Required
- ✓ Must be number
- ✓ Must be > start odometer
- ✓ Error: "Odometer must be greater than start reading"

### Current Location Name
- ✓ Required
- ✓ Must not be empty
- ✓ Must be found in backend
- ✓ Error: "Current location not found. Please check the name."

### Destination Location Name
- ✓ Required
- ✓ Must not be empty
- ✓ Must be found in backend
- ✓ Error: "Destination location not found. Please check the name."

---

## UI ELEMENTS

### Dialog Title
```
"Switch to PUBLIC Mode"
```

### Dialog Content
```
"Enter details to start PUBLIC mode segment"

[Last Odometer Number field]
[Current Location Name field] → Shows coordinates when found
[Destination Location Name field] → Shows coordinates when found
```

### Dialog Actions
```
[Cancel] [Start PUBLIC Mode]
```

### Success Notification
```
"PUBLIC mode started
From: Downtown Market
To: Airport Terminal"
```

---

## LOGGING OUTPUT

### When Switching to PUBLIC Mode
```
═══════════════════════════════════════════════════════════════
🚀 SWITCHED TO PUBLIC MODE
═══════════════════════════════════════════════════════════════
📍 Last Odometer: 1010.00 km
📍 Current Location: Downtown Market
   Coordinates: 28.6139, 77.2090
📍 Destination Location: Airport Terminal
   Coordinates: 28.5721, 77.1884
🔄 Private Segments: 1
═══════════════════════════════════════════════════════════════
```

### When Switching to PRIVATE Mode
```
═══════════════════════════════════════════════════════════════
🔄 SWITCHED TO PRIVATE MODE
═══════════════════════════════════════════════════════════════
🔄 Public Segments: 1
═══════════════════════════════════════════════════════════════
```

---

## SEGMENT COUNTING

### PRIVATE to PUBLIC Switch
- Increment: `_privateSegments++`
- Reason: Exiting PRIVATE mode, entering PUBLIC mode

### PUBLIC to PRIVATE Switch
- Increment: `_publicSegments++`
- Reason: Exiting PUBLIC mode, entering PRIVATE mode

### Example
```
Start: PRIVATE
├─ Switch to PUBLIC: _privateSegments = 1
├─ Switch to PRIVATE: _publicSegments = 1
├─ Switch to PUBLIC: _privateSegments = 2
└─ Final: Private=2, Public=1
```

---

## BACKEND INTEGRATION NEEDED

### 1. Location Coordinate Fetching
```
Endpoint: GET /api/locations/search
Input: locationName (string)
Output: {
  "latitude": "28.6139",
  "longitude": "77.2090",
  "found": true
}
```

### 2. Public Mode Segment Creation
```
Endpoint: POST /api/visits/{visitId}/segments
Input: {
  "type": "PUBLIC",
  "lastOdometer": 1010.0,
  "currentLocation": {
    "name": "Downtown Market",
    "latitude": "28.6139",
    "longitude": "77.2090"
  },
  "destinationLocation": {
    "name": "Airport Terminal",
    "latitude": "28.5721",
    "longitude": "77.1884"
  }
}
Output: {
  "segmentId": "uuid",
  "created": true
}
```

---

## CODE CHANGES SUMMARY

### File: `lib/screens/mixed_visits/mixed_mode_active_screen.dart`

**Removed Methods:**
- `_switchMode(String newMode)` - Old generic mode switch
- `_showModeSwitchDialog(String newMode)` - Old dialog
- `_showPublicModeDialog(double currentOdometer)` - Old travel cost dialog

**Added Methods:**
- `_switchToPublicMode()` - New PUBLIC mode entry
- `_showPublicModeSetupDialog()` - New 3-field dialog
- `_switchToPrivateMode()` - Simple PRIVATE mode switch

**Updated Button Calls:**
- "Public" button: `_switchToPublicMode()` (was `_switchMode('public')`)
- "Private" button: `_switchToPrivateMode()` (was `_switchMode('private')`)

---

## CURRENT STATUS

✅ **Implemented:**
- 3-field PUBLIC mode entry dialog
- Last odometer validation
- Current location name input with placeholder lat/lng
- Destination location name input with placeholder lat/lng
- Proper segment counting
- Comprehensive logging
- Success notifications

⚠️ **Needs Backend Integration:**
- Location coordinate fetching API
- Public mode segment creation API
- Real lat/lng fetching (currently using placeholders)

---

## TESTING CHECKLIST

- [ ] Click "Public" button from PRIVATE mode
- [ ] Dialog opens with 3 fields
- [ ] Enter last odometer > start odometer
- [ ] Enter current location name
- [ ] Verify coordinates appear below field
- [ ] Enter destination location name
- [ ] Verify coordinates appear below field
- [ ] Click "Start PUBLIC Mode"
- [ ] Verify _privateSegments increments
- [ ] Verify mode changes to PUBLIC
- [ ] Verify success notification shows location details
- [ ] Click "Private" button from PUBLIC mode
- [ ] Verify _publicSegments increments
- [ ] Verify mode changes to PRIVATE
- [ ] Verify success notification shown
- [ ] Test validation errors (empty fields, invalid odometer)
- [ ] Test location not found error

---

## NEXT STEPS

1. **Backend Integration**
   - Implement location coordinate fetching API
   - Implement public mode segment creation API
   - Replace placeholder coordinates with real API calls

2. **Enhanced Features**
   - Add map picker for destination location
   - Add location history/suggestions
   - Add real-time distance calculation between locations

3. **Testing**
   - Test with real location data
   - Test with various location names
   - Test error scenarios

