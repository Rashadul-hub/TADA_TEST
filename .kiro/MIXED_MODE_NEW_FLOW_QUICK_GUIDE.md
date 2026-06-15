# MIXED MODE - NEW PUBLIC SWITCH FLOW (QUICK GUIDE)

## THE NEW FLOW

### PRIVATE MODE (Default Start)
```
User in PRIVATE mode
    ↓ Click "Public" button
    
PUBLIC MODE SETUP DIALOG appears
├─ Field 1: Last Odometer Number (e.g., 1010 km)
├─ Field 2: Current Location Name (e.g., "Downtown Market")
│           → Auto-shows coordinates: 28.6139, 77.2090
├─ Field 3: Destination Location Name (e.g., "Airport Terminal")
│           → Auto-shows coordinates: 28.5721, 77.1884
└─ [Cancel] [Start PUBLIC Mode]
    ↓ Click "Start PUBLIC Mode"
    
VALIDATION
├─ Last odometer > start odometer? ✓
├─ Current location found? ✓
└─ Destination location found? ✓
    ↓ All valid
    
SWITCH TO PUBLIC MODE
├─ Increment _privateSegments++
├─ Set _currentMode = 'public'
└─ Show success notification
    ↓
User in PUBLIC mode
```

### PUBLIC MODE (After Switch)
```
User in PUBLIC mode
    ↓ Click "Private" button
    
SWITCH TO PRIVATE MODE (Immediate)
├─ Increment _publicSegments++
├─ Set _currentMode = 'private'
└─ Show success notification
    ↓
User in PRIVATE mode
```

---

## WHAT'S DIFFERENT

| Aspect | Before | After |
|--------|--------|-------|
| **Dialog Fields** | 1 (odometer) | 3 (odometer, current location, destination) |
| **Travel Cost** | Required | Removed |
| **Location Data** | None | Current + Destination with coordinates |
| **Dialogs** | 2 (mode switch + travel cost) | 1 (comprehensive setup) |
| **Validation** | Odometer only | Odometer + 2 locations |
| **Data Collected** | Odometer, cost | Odometer, 2 locations with coordinates |

---

## SEGMENT COUNTING

```
Start: PRIVATE
├─ _privateSegments = 0
├─ _publicSegments = 0

Switch to PUBLIC:
├─ _privateSegments = 1 (exiting PRIVATE)
├─ _currentMode = 'public'

Switch to PRIVATE:
├─ _publicSegments = 1 (exiting PUBLIC)
├─ _currentMode = 'private'

Switch to PUBLIC again:
├─ _privateSegments = 2 (exiting PRIVATE again)
├─ _currentMode = 'public'

Final:
├─ _privateSegments = 2
├─ _publicSegments = 1
└─ Total segments = 3
```

---

## VALIDATION RULES

### Last Odometer
```
✓ Required
✓ Must be number
✓ Must be > start odometer
✗ Error: "Odometer must be greater than start reading"
```

### Current Location Name
```
✓ Required
✓ Must not be empty
✓ Must be found in backend
✗ Error: "Current location not found. Please check the name."
```

### Destination Location Name
```
✓ Required
✓ Must not be empty
✓ Must be found in backend
✗ Error: "Destination location not found. Please check the name."
```

---

## EXAMPLE SCENARIO

```
1. User starts mixed mode at 1000 km (PRIVATE mode)

2. User drives to Downtown Market (1010 km)
   Clicks "Public" button
   ├─ Last Odometer: 1010 km ✓
   ├─ Current Location: "Downtown Market" ✓
   │  Coordinates: 28.6139, 77.2090 ✓
   ├─ Destination: "Airport Terminal" ✓
   │  Coordinates: 28.5721, 77.1884 ✓
   └─ Clicks "Start PUBLIC Mode"
   
   Result:
   ├─ _privateSegments = 1
   ├─ _currentMode = 'public'
   └─ Notification: "PUBLIC mode started
                     From: Downtown Market
                     To: Airport Terminal"

3. User drives in PUBLIC mode (1010 → 1030 km)

4. User reaches Airport, clicks "Private" button
   Result:
   ├─ _publicSegments = 1
   ├─ _currentMode = 'private'
   └─ Notification: "Switched to PRIVATE mode"

5. User drives in PRIVATE mode (1030 → 1050 km)

Final segments:
├─ Private: 2 segments
├─ Public: 1 segment
└─ Total: 3 segments
```

---

## BUTTON BEHAVIOR

### "Public" Button
```
When in PRIVATE mode:
├─ Enabled (blue)
└─ Click → Opens PUBLIC mode setup dialog

When in PUBLIC mode:
├─ Disabled (grayed out)
└─ Click → Shows error "Already in PUBLIC mode"
```

### "Private" Button
```
When in PUBLIC mode:
├─ Enabled (red)
└─ Click → Immediately switches to PRIVATE mode

When in PRIVATE mode:
├─ Disabled (grayed out)
└─ Click → Shows error "Already in PRIVATE mode"
```

---

## NOTIFICATIONS

### When Switching to PUBLIC
```
"PUBLIC mode started
From: Downtown Market
To: Airport Terminal"
```

### When Switching to PRIVATE
```
"Switched to PRIVATE mode"
```

### When Validation Fails
```
"Odometer must be greater than start reading"
"Current location not found. Please check the name."
"Destination location not found. Please check the name."
```

---

## LOGGING OUTPUT

### PUBLIC Mode Switch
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

### PRIVATE Mode Switch
```
═══════════════════════════════════════════════════════════════
🔄 SWITCHED TO PRIVATE MODE
═══════════════════════════════════════════════════════════════
🔄 Public Segments: 1
═══════════════════════════════════════════════════════════════
```

---

## DATA CAPTURED

### For Each PUBLIC Mode Entry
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

## BACKEND INTEGRATION

### Location Fetching (Needed)
```
GET /api/locations/search?name=Downtown%20Market
Response: {
  "latitude": "28.6139",
  "longitude": "77.2090",
  "found": true
}
```

### Public Segment Creation (Needed)
```
POST /api/visits/{visitId}/segments
Body: {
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
```

---

## TESTING CHECKLIST

- [ ] Click "Public" from PRIVATE mode
- [ ] Dialog opens with 3 fields
- [ ] Enter last odometer > start odometer
- [ ] Enter current location name
- [ ] Verify coordinates appear
- [ ] Enter destination location name
- [ ] Verify coordinates appear
- [ ] Click "Start PUBLIC Mode"
- [ ] Verify _privateSegments increments
- [ ] Verify mode changes to PUBLIC
- [ ] Verify success notification
- [ ] Click "Private" from PUBLIC mode
- [ ] Verify _publicSegments increments
- [ ] Verify mode changes to PRIVATE
- [ ] Test validation errors
- [ ] Test location not found error

---

## CURRENT STATUS

✅ **Ready**: All code implemented and compiling
⚠️ **Needs**: Backend integration for location fetching
🚀 **Next**: Connect to location API

---

## FILES CHANGED

- `lib/screens/mixed_visits/mixed_mode_active_screen.dart`
  - Removed: `_switchMode()`, `_showModeSwitchDialog()`, `_showPublicModeDialog()`
  - Added: `_switchToPublicMode()`, `_showPublicModeSetupDialog()`, `_switchToPrivateMode()`
  - Updated: Button click handlers

---

## QUICK REFERENCE

| Action | Result |
|--------|--------|
| Click "Public" in PRIVATE | Opens 3-field dialog |
| Fill all 3 fields correctly | "Start PUBLIC Mode" button enabled |
| Click "Start PUBLIC Mode" | _privateSegments++, switch to PUBLIC |
| Click "Private" in PUBLIC | _publicSegments++, switch to PRIVATE |
| Invalid odometer | Error shown, stay in dialog |
| Location not found | Error shown, stay in dialog |

