# Complete Setup Guide

## Step-by-Step Firebase Setup

### 1. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name: "flutter-pos-app"
4. Disable Google Analytics (optional)
5. Click "Create project"

### 2. Add Android App

1. In Firebase Console, click "Add app" → Android icon
2. Enter Android package name: `com.example.flutter_pos_app`
3. Download `google-services.json`
4. Place it in `android/app/` directory
5. Follow the setup instructions to modify:
   - `android/build.gradle`
   - `android/app/build.gradle`

**android/build.gradle:**
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.3.15'
    }
}
```

**android/app/build.gradle:**
```gradle
apply plugin: 'com.google.gms.google-services'

android {
    defaultConfig {
        minSdkVersion 21
    }
}
```

### 3. Add iOS App (if targeting iOS)

1. In Firebase Console, click "Add app" → iOS icon
2. Enter iOS bundle ID: `com.example.flutterPosApp`
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/` directory
5. Open `ios/Runner.xcworkspace` in Xcode
6. Right-click on Runner → Add Files to "Runner"
7. Select `GoogleService-Info.plist`

### 4. Enable Authentication

1. In Firebase Console, go to "Authentication"
2. Click "Get started"
3. Go to "Sign-in method" tab
4. Enable "Email/Password"
5. Click "Save"

### 5. Create Firestore Database

1. In Firebase Console, go to "Firestore Database"
2. Click "Create database"
3. Start in "test mode" (we'll add rules later)
4. Choose a location (e.g., us-central)
5. Click "Enable"

### 6. Set Up Firestore Security Rules

1. Go to "Firestore Database" → "Rules" tab
2. Replace the rules with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function isSignedIn() {
      return request.auth != null;
    }
    
    function isAdmin() {
      return isSignedIn() && 
             get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    function isOwner(userId) {
      return isSignedIn() && request.auth.uid == userId;
    }
    
    // Users collection
    match /users/{userId} {
      allow read: if isSignedIn();
      allow create: if isSignedIn();
      allow update: if isOwner(userId) || isAdmin();
      allow delete: if isAdmin();
    }
    
    // Products collection
    match /products/{productId} {
      allow read: if isSignedIn();
      allow write: if isAdmin();
    }
    
    // Transactions collection
    match /transactions/{transactionId} {
      allow read: if isSignedIn();
      allow create: if isSignedIn();
      allow update, delete: if isAdmin();
    }
    
    // Transaction items collection
    match /transaction_items/{itemId} {
      allow read: if isSignedIn();
      allow create: if isSignedIn();
      allow update, delete: if isAdmin();
    }
  }
}
```

3. Click "Publish"

### 7. Enable Firebase Storage

1. In Firebase Console, go to "Storage"
2. Click "Get started"
3. Start in "test mode"
4. Click "Next" and "Done"

### 8. Set Up Storage Security Rules

1. Go to "Storage" → "Rules" tab
2. Replace the rules with:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /products/{imageId} {
      // Anyone authenticated can read product images
      allow read: if request.auth != null;
      
      // Only authenticated users can upload
      // Max file size: 5MB
      // Only image files allowed
      allow write: if request.auth != null && 
                     request.resource.size < 5 * 1024 * 1024 &&
                     request.resource.contentType.matches('image/.*');
    }
  }
}
```

3. Click "Publish"

### 9. Create Firestore Indexes

1. Go to "Firestore Database" → "Indexes" tab
2. Click "Add index"
3. Create these indexes:

**Index 1: Products by Category**
- Collection: `products`
- Fields:
  - category: Ascending
  - createdAt: Descending

**Index 2: Transactions by Cashier**
- Collection: `transactions`
- Fields:
  - cashierId: Ascending
  - createdAt: Descending

**Index 3: Transactions by Date**
- Collection: `transactions`
- Fields:
  - createdAt: Descending

**Index 4: Transaction Items**
- Collection: `transaction_items`
- Fields:
  - transactionId: Ascending

### 10. Configure FlutterFire

1. Install FlutterFire CLI:
```bash
dart pub global activate flutterfire_cli
```

2. Add to PATH (if needed)

3. Run configuration:
```bash
flutterfire configure
```

4. Select your Firebase project
5. Select platforms (Android, iOS, etc.)
6. The CLI will generate `firebase_options.dart` automatically

### 11. Update Dependencies

Run in your project directory:
```bash
flutter pub get
```

### 12. Test Firebase Connection

Create a simple test:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase initialized successfully!');
  } catch (e) {
    print('Firebase initialization failed: $e');
  }
}
```

## Running the App

### Debug Mode
```bash
flutter run
```

### Release Mode (Android)
```bash
flutter build apk --release
```

### Release Mode (iOS)
```bash
flutter build ios --release
```

## Creating First Admin User

1. Run the app
2. Go to Register screen
3. Fill in details:
   - Name: Admin User
   - Email: admin@yourcompany.com
   - Password: (secure password)
   - Role: Admin
4. Click Register
5. You'll be logged in automatically

## Adding Sample Data

Use Firebase Console to add sample products:

1. Go to Firestore Database
2. Click "Start collection"
3. Collection ID: `products`
4. Add documents with these fields:
   - name: "Product Name"
   - category: "Food" (or other category)
   - price: 9.99
   - stock: 100
   - description: "Product description"
   - createdAt: (timestamp)
   - updatedAt: (timestamp)

## Troubleshooting

### Firebase not initializing
- Check `google-services.json` is in correct location
- Verify package name matches in Firebase Console
- Run `flutter clean` and `flutter pub get`

### Authentication not working
- Verify Email/Password is enabled in Firebase Console
- Check security rules allow user creation
- Ensure app is connected to internet

### Firestore permission denied
- Check security rules are published
- Verify user is authenticated
- Check user document has correct role field

### Images not uploading
- Check Storage is enabled
- Verify storage security rules
- Check device/emulator has internet
- Verify image picker permissions in AndroidManifest.xml / Info.plist

### Build errors
```bash
flutter clean
flutter pub get
flutter pub upgrade
cd android && ./gradlew clean
cd ios && pod install (for iOS)
```

## Production Checklist

Before deploying to production:

- [ ] Update Firebase security rules (remove test mode)
- [ ] Enable App Check
- [ ] Set up Firebase Analytics
- [ ] Add Crashlytics
- [ ] Configure proper error handling
- [ ] Set up monitoring and alerts
- [ ] Review and tighten security rules
- [ ] Add rate limiting
- [ ] Set up automated backups
- [ ] Configure proper logging
- [ ] Add terms of service and privacy policy
- [ ] Test on real devices
- [ ] Perform security audit
- [ ] Set up CI/CD pipeline

## Support

For issues:
1. Check Firebase Console logs
2. Review Flutter logs: `flutter logs`
3. Check device logs
4. Consult Firebase documentation
5. Ask on Stack Overflow with tags: flutter, firebase, dart
