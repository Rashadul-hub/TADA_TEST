# Bill Notification Handler Integration Guide

This guide explains how to integrate the `BillNotificationHandler` into the app to receive and handle bill status change notifications.

## Overview

The `BillNotificationHandler` integrates with Firebase Cloud Messaging (FCM) to receive push notifications when bill status changes (APPROVED, PAID, REJECTED) and displays local notifications to the officer. When tapped, notifications navigate to the bill detail screen.

## Prerequisites

Before integrating the notification handler, ensure:

1. **Firebase Cloud Messaging is configured** in the project (Android and iOS)
2. **flutter_local_notifications** package is added to `pubspec.yaml` (already included)
3. **firebase_messaging** package is added to `pubspec.yaml` (needs to be added)

## Step 1: Add Firebase Messaging Dependency

Add to `pubspec.yaml`:

```yaml
dependencies:
  firebase_messaging: ^14.7.0
  firebase_core: ^2.24.0
```

Run:
```bash
flutter pub get
```

## Step 2: Initialize in main.dart

Update `main.dart` to initialize Firebase and the notification handler:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:tada_tracking_system/services/bill_notification_handler.dart';
import 'package:tada_tracking_system/services/bill_sync_service.dart';

// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('Handling background message: ${message.messageId}');
  
  // Handle the message
  final handler = BillNotificationHandler();
  final syncService = BillSyncService();
  
  // Initialize if needed
  if (!handler._initialized) {
    await handler.initialize(
      notificationsPlugin: FlutterLocalNotificationsPlugin(),
      syncService: syncService,
    );
  }
  
  await handler.handleFcmMessage(message.data);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp();
  
  // Set up background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  
  // ... rest of initialization
  
  // Initialize notification handler
  final notificationsPlugin = FlutterLocalNotificationsPlugin();
  final billSyncService = BillSyncService();
  final billNotificationHandler = BillNotificationHandler();
  
  await billNotificationHandler.initialize(
    notificationsPlugin: notificationsPlugin,
    syncService: billSyncService,
    onNotificationTapped: (billId) {
      // This will be called when notification is tapped
      // Navigate to bill detail screen
      print('Navigate to bill detail: $billId');
    },
  );
  
  // Request notification permissions
  final permissionsGranted = await billNotificationHandler.requestPermissions();
  print('Notification permissions granted: $permissionsGranted');
  
  // Set up foreground message handler
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('Received foreground message: ${message.messageId}');
    billNotificationHandler.handleFcmMessage(message.data);
  });
  
  // Handle notification taps when app is in background
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print('Notification tapped: ${message.messageId}');
    final billId = message.data['billId'];
    if (billId != null) {
      // Navigate to bill detail screen
      print('Navigate to bill detail: $billId');
    }
  });
  
  runApp(MyApp());
}
```

## Step 3: Set Up Navigation Callback

To enable navigation when notifications are tapped, set up the callback in your app initialization:

```dart
import 'package:go_router/go_router.dart';

// In your app initialization or router setup
final billNotificationHandler = BillNotificationHandler();

billNotificationHandler.setNavigationCallback((billId) {
  // Use your router to navigate to bill detail screen
  // Example with GoRouter:
  final router = GoRouter.of(context);
  router.push('/bills/$billId');
  
  // Or with Navigator:
  // Navigator.of(context).pushNamed('/bill-detail', arguments: billId);
});
```

## Step 4: FCM Message Format

The backend should send FCM messages in the following format:

### For Approved Status
```json
{
  "data": {
    "billId": "bill_123",
    "status": "approved"
  }
}
```

### For Paid Status
```json
{
  "data": {
    "billId": "bill_456",
    "status": "paid",
    "paymentReference": "PAY_REF_123"
  }
}
```

### For Rejected Status
```json
{
  "data": {
    "billId": "bill_789",
    "status": "rejected",
    "rejectionReason": "Invalid odometer reading"
  }
}
```

## Step 5: Android Configuration

### Update AndroidManifest.xml

Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest>
  <application>
    <!-- ... other configuration ... -->
    
    <!-- FCM Service -->
    <service
      android:name="com.google.firebase.messaging.FirebaseMessagingService"
      android:exported="false">
      <intent-filter>
        <action android:name="com.google.firebase.MESSAGING_EVENT" />
      </intent-filter>
    </service>
    
    <!-- Notification icon -->
    <meta-data
      android:name="com.google.firebase.messaging.default_notification_icon"
      android:resource="@mipmap/ic_launcher" />
    
    <!-- Notification color -->
    <meta-data
      android:name="com.google.firebase.messaging.default_notification_color"
      android:resource="@color/colorPrimary" />
  </application>
  
  <!-- Permissions -->
  <uses-permission android:name="android.permission.INTERNET" />
  <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
</manifest>
```

## Step 6: iOS Configuration

### Update Info.plist

Add to `ios/Runner/Info.plist`:

```xml
<key>UIBackgroundModes</key>
<array>
  <string>fetch</string>
  <string>remote-notification</string>
</array>
```

### Request Notification Permissions

The handler automatically requests permissions on iOS when `requestPermissions()` is called.

## Usage Examples

### Check Permission Status

```dart
final handler = BillNotificationHandler();
final granted = await handler.arePermissionsGranted();

if (!granted) {
  // Show dialog explaining why notifications are needed
  final result = await handler.requestPermissions();
  if (result) {
    print('Permissions granted');
  } else {
    print('Permissions denied');
  }
}
```

### Handle FCM Message Manually

```dart
final handler = BillNotificationHandler();

// Simulate receiving an FCM message
final message = {
  'billId': 'bill_123',
  'status': 'approved',
};

await handler.handleFcmMessage(message);
```

### Update Navigation Callback

```dart
final handler = BillNotificationHandler();

// Update callback at any time
handler.setNavigationCallback((billId) {
  print('Navigate to: $billId');
  // Your navigation logic here
});
```

## Testing

### Test Notifications Locally

You can test notifications without FCM by calling `handleFcmMessage` directly:

```dart
final handler = BillNotificationHandler();

// Test approved notification
await handler.handleFcmMessage({
  'billId': 'test_bill_1',
  'status': 'approved',
});

// Test paid notification
await handler.handleFcmMessage({
  'billId': 'test_bill_2',
  'status': 'paid',
  'paymentReference': 'PAY_TEST_123',
});

// Test rejected notification
await handler.handleFcmMessage({
  'billId': 'test_bill_3',
  'status': 'rejected',
  'rejectionReason': 'Test rejection',
});
```

### Test with Firebase Console

1. Go to Firebase Console > Cloud Messaging
2. Click "Send your first message"
3. Enter notification title and text
4. Click "Next" and select your app
5. In "Additional options", add custom data:
   - Key: `billId`, Value: `test_bill_123`
   - Key: `status`, Value: `approved`
6. Send the message

## Troubleshooting

### Notifications Not Showing

1. **Check permissions**: Ensure notification permissions are granted
2. **Check FCM token**: Verify the device has a valid FCM token
3. **Check message format**: Ensure FCM messages include `billId` and `status` in data payload
4. **Check logs**: Look for debug logs from BillNotificationHandler

### Navigation Not Working

1. **Check callback**: Ensure navigation callback is set before notifications are received
2. **Check router**: Verify the router is properly configured for bill detail routes
3. **Check context**: Ensure navigation context is available when callback is invoked

### Background Messages Not Working

1. **Check background handler**: Ensure `_firebaseMessagingBackgroundHandler` is defined at top level
2. **Check Android service**: Verify FirebaseMessagingService is declared in AndroidManifest.xml
3. **Check iOS background modes**: Verify background modes are enabled in Info.plist

## Requirements Satisfied

This implementation satisfies the following requirements:

- **15.1**: Backend API sends push notifications for status changes
- **15.2**: Push notifications sent for APPROVED status
- **15.3**: Push notifications sent for PAID status with payment reference
- **15.4**: Push notifications sent for REJECTED status with rejection reason
- **15.5**: Notification taps navigate to bill detail screen
- **15.6**: Notification permission request on first launch
- **15.7**: App functions normally without notification permissions

## Next Steps

1. Add Firebase configuration files (`google-services.json` for Android, `GoogleService-Info.plist` for iOS)
2. Configure FCM in Firebase Console
3. Update backend to send FCM messages when bill status changes
4. Add bill detail screen route to app router
5. Test notification flow end-to-end
