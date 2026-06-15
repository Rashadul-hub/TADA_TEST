# OpenStreetMap Geocoding - Testing Guide

## Quick Test Instructions

### **Test 1: Basic Location Search**

1. Start Mixed Mode visit
2. Click "Public" button to switch modes
3. Fill in last odometer: `4525.5`
4. **Current Location field:**
   - Type: `Sher E Bangla`
   - Wait 1 second
   - ✅ Should show: Loading spinner → Green checkmark ✓
   - ✅ Should display: `Location: 23.7723, 90.3822` (or similar)

5. **Destination Location field:**
   - Type: `Uttara`
   - Wait 1 second
   - ✅ Should show: Loading spinner → Green checkmark ✓
   - ✅ Should display: `Location: 23.8759, 90.3795` (or similar)

6. Click "Start PUBLIC Mode"
7. ✅ Should succeed and switch to public mode

---

### **Test 2: Invalid Location**

1. Open the dialog again
2. **Destination Location field:**
   - Type: `asdfghjklzxcvbnm`
   - Wait 1 second
   - ✅ Should show: Loading spinner → No checkmark
   - ✅ Should NOT display coordinates
   - ✅ Validation should fail when clicking "Start PUBLIC Mode"

---

### **Test 3: Empty Field**

1. Open the dialog
2. **Destination Location field:**
   - Type: `Dhaka`
   - Wait for checkmark ✓
   - Clear the field (delete all text)
   - ✅ Checkmark should disappear
   - ✅ Coordinates should disappear

---

### **Test 4: Debouncing**

1. Open the dialog
2. **Destination Location field:**
   - Type: `D` (wait 0.5s)
   - Type: `h` (wait 0.5s)
   - Type: `a` (wait 0.5s)
   - Type: `k` (wait 0.5s)
   - Type: `a` (wait 1s)
   - ✅ Should only make ONE API call (after you stop typing)
   - ✅ Check logs for: `🔍 [Nominatim] Searching for: "Dhaka"`

---

### **Test 5: Network Error**

1. Disable internet/WiFi on device
2. Open the dialog
3. **Destination Location field:**
   - Type: `Dhaka`
   - Wait 1 second
   - ✅ Should show: Loading spinner → No checkmark
   - ✅ Check logs for: `❌ [Nominatim] Error: ...`
   - ✅ App should NOT crash

---

## Expected Log Output

### **Successful Search:**
```
🔍 [Nominatim] Searching for: "Uttara"
✅ [Nominatim] Found 5 results
```

### **No Results:**
```
🔍 [Nominatim] Searching for: "asdfghjkl"
⚠️  [Nominatim] No results found for: "asdfghjkl"
```

### **Network Error:**
```
🔍 [Nominatim] Searching for: "Dhaka"
❌ [Nominatim] Error: SocketException: Failed host lookup...
❌ [LocationService] Error getting coordinates: ...
```

---

## Real-World Test Locations (Bangladesh)

| Location Name | Expected Coordinates (approx) |
|--------------|-------------------------------|
| Uttara, Dhaka | 23.8759, 90.3795 |
| Sher E Bangla | 23.7723, 90.3822 |
| Gulshan | 23.7808, 90.4161 |
| Dhanmondi | 23.7461, 90.3742 |
| Mirpur | 23.8223, 90.3654 |
| Banani | 23.7937, 90.4066 |
| Motijheel | 23.7330, 90.4172 |
| Shahjalal Airport | 23.8433, 90.3978 |

---

## Troubleshooting

### **Issue: No checkmark appears**

**Possible causes:**
1. Network is down
2. Location name is invalid
3. API rate limit exceeded (1 req/sec)

**Solution:**
- Check internet connection
- Try a well-known location name
- Wait 2 seconds between searches

---

### **Issue: Wrong coordinates**

**Possible causes:**
1. Multiple locations with same name
2. Country code mismatch

**Solution:**
- Be more specific: "Uttara, Dhaka" instead of just "Uttara"
- Check country code in code: `countryCode: 'bd'`

---

### **Issue: Slow response**

**Possible causes:**
1. Slow internet connection
2. OpenStreetMap server is slow

**Solution:**
- Wait up to 10 seconds (timeout is set)
- Check logs for timeout errors

---

## Performance Metrics

**Expected timings:**
- Debounce delay: 800ms
- API response: 500-2000ms (depends on network)
- Total time: 1.3-2.8 seconds from last keystroke to checkmark

**API calls:**
- Should make 1 call per completed input
- Should NOT make calls while user is typing
- Should NOT make calls for empty input

---

## Success Criteria

✅ Real coordinates appear for valid locations
✅ No checkmark for invalid locations
✅ Loading indicator shows during search
✅ Debouncing prevents excessive API calls
✅ App doesn't crash on network errors
✅ Validation works correctly
✅ Can successfully switch to PUBLIC mode with real coordinates

---

## Next Steps After Testing

If all tests pass:
1. ✅ OpenStreetMap geocoding is working
2. ✅ No placeholders remain
3. ✅ Ready for production use

If tests fail:
1. Check logs for error messages
2. Verify internet connection
3. Check country code setting
4. Review API rate limits
