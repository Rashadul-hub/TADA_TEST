# Login to Dashboard - Sample Terminal Output

## Expected Output When User Logs In

When a user enters credentials and taps "Login", you should see the following print statements in the terminal:

```
═══════════════════════════════════════════════════════════════
📤 LOGIN REQUEST - PROTOTYPE BACKEND SERVICE
═══════════════════════════════════════════════════════════════
🔐 Officer ID: officer001
🔐 Device ID: device-12345
🕐 Request Time: 2026-04-29T14:30:45.123456
═══════════════════════════════════════════════════════════════

✅ LOGIN SUCCESSFUL
═══════════════════════════════════════════════════════════════
📋 LOGIN RESPONSE DATA:
  🔑 Session Token: a1b2c3d4-e5f6-47g8-h9i0-j1k2l3m4n5o6
  👤 User Name: Officer OFFICER001
  👔 User Role: Field Officer
  🆔 User ID: officer001
  📧 User Email: officer001@kfl.local
  🏢 User Branch: KFL Operations
  🕐 Server Time: 2026-04-29T14:30:45.123456
  ⏰ Expires At: 2026-04-29T22:30:45.123456
  📱 Device ID: device-12345
═══════════════════════════════════════════════════════════════

✓ [AppStateNotifier] Login state persisted to SharedPreferences

✓ [Router] Splash complete, routing to: /dashboard
```

---

## What Each Section Shows

### 1. LOGIN REQUEST
```
═══════════════════════════════════════════════════════════════
📤 LOGIN REQUEST - PROTOTYPE BACKEND SERVICE
═══════════════════════════════════════════════════════════════
🔐 Officer ID: officer001
🔐 Device ID: device-12345
🕐 Request Time: 2026-04-29T14:30:45.123456
═══════════════════════════════════════════════════════════════
```

**Shows**:
- Officer ID entered by user
- Device ID from the device
- Timestamp when request was made

### 2. LOGIN RESPONSE
```
✅ LOGIN SUCCESSFUL
═══════════════════════════════════════════════════════════════
📋 LOGIN RESPONSE DATA:
  🔑 Session Token: a1b2c3d4-e5f6-47g8-h9i0-j1k2l3m4n5o6
  👤 User Name: Officer OFFICER001
  👔 User Role: Field Officer
  🆔 User ID: officer001
  📧 User Email: officer001@kfl.local
  🏢 User Branch: KFL Operations
  🕐 Server Time: 2026-04-29T14:30:45.123456
  ⏰ Expires At: 2026-04-29T22:30:45.123456
  📱 Device ID: device-12345
═══════════════════════════════════════════════════════════════
```

**Shows**:
- ✅ Login successful status
- 🔑 Session token for authentication
- 👤 User name (Officer + ID)
- 👔 User role (Field Officer)
- 🆔 User ID
- 📧 Email address
- 🏢 Branch/Organization
- 🕐 Server time (authoritative clock)
- ⏰ Session expiration time (8 hours from login)
- 📱 Device ID

### 3. STATE PERSISTENCE
```
✓ [AppStateNotifier] Login state persisted to SharedPreferences
```

**Shows**:
- Login state saved to local storage for app restart recovery

### 4. ROUTING
```
✓ [Router] Splash complete, routing to: /dashboard
```

**Shows**:
- Router navigating to dashboard after successful login

---

## Troubleshooting

### If you don't see the LOGIN REQUEST section:
1. Check that `PrototypeBackendService.login()` is being called
2. Verify the officer ID and password are not empty
3. Check that the password is at least 4 characters

### If you don't see the LOGIN RESPONSE section:
1. Check that login validation passed (officer ID and password valid)
2. Verify the backend service is returning a successful outcome
3. Check for any exceptions in the try-catch block

### If you don't see the STATE PERSISTENCE section:
1. Check that SharedPreferences is initialized
2. Verify the user object is not null
3. Check for any exceptions during SharedPreferences write

### If you don't see the ROUTING section:
1. Check that the router is configured correctly
2. Verify the app state was updated successfully
3. Check for any navigation errors

---

## Sample Test Credentials

Use these credentials to test the login flow:

```
Officer ID: officer001
Password: password123

Officer ID: officer002
Password: password456

Officer ID: test
Password: test1234
```

**Note**: Any officer ID with a password of at least 4 characters will work in prototype mode.

---

## Next Steps After Login

After successful login, you should see:

1. **Dashboard Screen** loads with:
   - User name displayed in header
   - "Out for Visit" button
   - Recent submissions list (if any)
   - Attendance status

2. **Background Services** start:
   - Location tracking initialized
   - Background service listener active
   - Session state saved

3. **Print Statements** for dashboard initialization:
   ```
   ✓ [Dashboard] Initialized
   📍 [LocationTrackingProvider] Initialized
   🚀 [BackgroundLocationService] Started
   ```

---

## Complete User Flow with Print Statements

### 1. App Launch
```
✓ [AppInitializer] Initializing app...
✓ [SharedPreferences] Loaded
✓ [LocalDatabase] Initialized
✓ [Router] Configured
```

### 2. Splash Screen
```
✓ [SplashScreen] Checking login state...
✓ [AppStateNotifier] Restoring login state from SharedPreferences
```

### 3. Login Screen
```
✓ [LoginScreen] Displayed
```

### 4. User Enters Credentials and Taps Login
```
═══════════════════════════════════════════════════════════════
📤 LOGIN REQUEST - PROTOTYPE BACKEND SERVICE
═══════════════════════════════════════════════════════════════
🔐 Officer ID: officer001
🔐 Device ID: device-12345
🕐 Request Time: 2026-04-29T14:30:45.123456
═══════════════════════════════════════════════════════════════

✅ LOGIN SUCCESSFUL
═══════════════════════════════════════════════════════════════
📋 LOGIN RESPONSE DATA:
  🔑 Session Token: a1b2c3d4-e5f6-47g8-h9i0-j1k2l3m4n5o6
  👤 User Name: Officer OFFICER001
  👔 User Role: Field Officer
  🆔 User ID: officer001
  📧 User Email: officer001@kfl.local
  🏢 User Branch: KFL Operations
  🕐 Server Time: 2026-04-29T14:30:45.123456
  ⏰ Expires At: 2026-04-29T22:30:45.123456
  📱 Device ID: device-12345
═══════════════════════════════════════════════════════════════

✓ [AppStateNotifier] Login state persisted to SharedPreferences
✓ [Router] Splash complete, routing to: /dashboard
```

### 5. Dashboard Screen Loads
```
✓ [Dashboard] Initialized
✓ [Dashboard] User: Officer OFFICER001
✓ [Dashboard] Role: Field Officer
📍 [LocationTrackingProvider] Initialized
🚀 [BackgroundLocationService] Started
```

---

## Verification Checklist

- [ ] Login request prints with officer ID and device ID
- [ ] Login response prints with session token and user details
- [ ] Session token is a valid UUID
- [ ] User name shows "Officer OFFICER001" format
- [ ] User role shows "Field Officer"
- [ ] Server time is current timestamp
- [ ] Expiration time is 8 hours from server time
- [ ] State persistence message appears
- [ ] Router navigates to dashboard
- [ ] Dashboard screen loads successfully

---

## Notes

- All timestamps are in ISO 8601 format (YYYY-MM-DDTHH:MM:SS.SSSSSS)
- Session token is a UUID v4 (random)
- User email is formatted as `{officerId}@kfl.local`
- User branch is always "KFL Operations" in prototype mode
- Session expires 8 hours after login
- All print statements use emoji icons for easy scanning
- Print statements are separated by divider lines for clarity
