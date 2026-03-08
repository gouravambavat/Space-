# 📦 Charav Space - Complete Setup Guide

This guide will walk you through setting up and running the Charav Space application.

## ⏱️ Quick Start (5 minutes)

### Step 1: Install Flutter

If you don't have Flutter installed:

1. Download Flutter from https://docs.flutter.dev/get-started/install
2. Extract to a location (e.g., `C:\src\flutter` on Windows)
3. Add Flutter to your PATH
4. Run `flutter doctor` to verify installation

### Step 2: Clone or Create Project

The project structure has already been created. Navigate to the project folder:

```bash
cd "Charav Space"
```

### Step 3: Install Dependencies

```bash
flutter pub get
```

### Step 4: Set Up Firebase (Most Important!)

#### A. Create Firebase Project

1. Go to https://console.firebase.google.com/
2. Click **"Add project"** or **"Create a project"**
3. Enter project name: **Charav Space**
4. Enable Google Analytics (optional)
5. Click **Create project**

#### B. Add Android App to Firebase

1. In Firebase Console, click the **Android** icon
2. Enter package name: `com.charavspace.charav_space`
3. App nickname: **Charav Space Android**
4. **Download** `google-services.json`
5. Place it in: `android/app/google-services.json`

#### C. Enable Phone Authentication

1. In Firebase Console, go to **Authentication**
2. Click **Get started**
3. Select **Phone** sign-in method
4. Toggle **Enable**
5. Click **Save**

#### D. Create Firestore Database

1. Go to **Firestore Database**
2. Click **Create database**
3. Select **Start in test mode** (for development)
4. Choose a location closest to you
5. Click **Enable**

#### E. Get Firebase Credentials

In Firebase Console:

1. Click the **Settings** gear ⚙️
2. Select **Project settings**
3. Scroll down to **Your apps**
4. Under **Firebase SDK snippet**, copy these values:
   - `apiKey`
   - `appId`
   - `projectId`
   - `messagingSenderId`
   - `storageBucket`

#### F. Update Configuration Files

**Update `lib/main.dart`:**

Find this section (lines 19-25):
```dart
await Firebase.initializeApp(
  options: const FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: '1:YOUR_APP_ID:android:YOUR_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
  ),
);
```

Replace with YOUR actual Firebase credentials:
```dart
await Firebase.initializeApp(
  options: const FirebaseOptions(
    apiKey: 'AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX',
    appId: '1:123456789:android:abcdef123456',
    messagingSenderId: '123456789',
    projectId: 'charav-space',
    storageBucket: 'charav-space.appspot.com',
  ),
);
```

**Update `lib/firebase/firebase_options.dart`:**

Replace all platform configurations with your credentials.

### Step 5: Configure Android

#### Update `android/app/build.gradle`

Open `android/app/build.gradle` and ensure:

```gradle
android {
    compileSdkVersion 33
    
    defaultConfig {
        applicationId "com.charavspace.charav_space"
        minSdkVersion 21
        targetSdkVersion 33
        versionCode 1
        versionName "1.0.0"
        multiDexEnabled true
    }
}

dependencies {
    implementation platform('com.google.firebase:firebase-bom:32.7.0')
    implementation 'com.google.firebase:firebase-analytics'
}

apply plugin: 'com.google.gms.google-services'
```

#### Add Permissions

Open `android/app/src/main/AndroidManifest.xml` and add before `<application>`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    
    <!-- Internet -->
    <uses-permission android:name="android.permission.INTERNET"/>
    
    <!-- Camera & Storage -->
    <uses-permission android:name="android.permission.CAMERA"/>
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
    
    <!-- Notifications -->
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    
    <application>
        <!-- ... existing code ... -->
    </application>
</manifest>
```

### Step 6: Run the App

Connect your Android device or start an emulator, then:

```bash
flutter run
```

🎉 **That's it!** The app should now launch on your device.

---

## 🔍 Detailed Configuration

### SHA-1 Fingerprint (Required for Phone Auth)

For phone authentication to work on Android, you need to add your SHA-1 fingerprint to Firebase.

#### For Debug Build:

```bash
keytool -list -v -keystore %USERPROFILE%\.android\debug.keystore -alias androiddebugkey -storepass android -keypass android
```

On Mac/Linux:
```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

#### Add to Firebase:

1. Go to Firebase Console → Project Settings
2. Your apps → Android app
3. Add fingerprint
4. Paste your SHA-1 hash
5. Click Save

### Testing Phone Authentication

#### Using Test Phone Numbers:

1. Firebase Console → Authentication → Sign-in method → Phone
2. Add test phone numbers
3. Enter a test number (e.g., +1 123-456-7890)
4. Set a test OTP code (e.g., 123456)
5. Use this number and code during testing

**Note:** No actual SMS will be sent for test numbers.

---

## 🐛 Troubleshooting

### Issue: "No Firebase App" Error

**Solution:**
- Ensure `google-services.json` is in `android/app/` folder
- Check that package name matches in Firebase Console
- Verify Firebase credentials in `main.dart`

### Issue: Phone Auth Not Working

**Solutions:**
1. Add SHA-1 fingerprint to Firebase project
2. Enable Phone authentication in Firebase Console
3. Use test phone numbers for development
4. Try a real device (emulators may have issues)

### Issue: Build Failed - Duplicate Files

**Solution:**
- Delete `build/` folder
- Run `flutter clean`
- Run `flutter pub get`
- Rebuild

### Issue: Messages Not Appearing

**Solution:**
- Check Firestore security rules
- Verify internet connection
- Check Firebase Console for error logs

---

## 📱 Running on Different Devices

### List Connected Devices

```bash
flutter devices
```

### Run on Specific Device

```bash
flutter run -d <device_id>
```

### Run on Emulator

1. Start Android emulator
2. Run: `flutter run`

---

## 🔨 Building Release APK

### Create Signed APK

1. Generate keystore:
```bash
keytool -genkey -v -keystore charav_space_key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias charav_space
```

2. Update `android/key.properties`:
```properties
storePassword=<your_password>
keyPassword=<your_password>
keyAlias=charav_space
storeFile=<path_to_keystore>
```

3. Update `android/app/build.gradle`:
```gradle
android {
    signingConfigs {
        release {
            keyAlias 'charav_space'
            keyPassword '<password>'
            storeFile file('<path_to_keystore>')
            storePassword '<password>'
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

4. Build:
```bash
flutter build apk --release
```

APK location: `build/app/outputs/flutter-apk/app-release.apk`

---

## 📊 Firebase Security Rules (Production)

### Firestore Rules

Go to Firestore Database → Rules and replace with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
    
    // Messages collection
    match /messages/{chatRoomId}/messages/{messageId} {
      allow read: if request.auth != null && 
                  (request.auth.uid == resource.data.senderId || 
                   request.auth.uid == resource.data.receiverId);
      allow create: if request.auth != null && 
                    request.auth.uid == request.resource.data.senderId;
      allow update, delete: if request.auth != null && 
                            request.auth.uid == resource.data.senderId;
    }
    
    // Chat rooms collection
    match /chat_rooms/{chatRoomId} {
      allow read: if request.auth != null && 
                  request.auth.uid in resource.data.participants;
      allow write: if request.auth != null && 
                   request.auth.uid in request.resource.data.participants;
    }
  }
}
```

---

## ✅ Verification Checklist

Before testing, ensure:

- [ ] Flutter is installed and working
- [ ] Firebase project is created
- [ ] Android app is registered in Firebase
- [ ] `google-services.json` is in correct location
- [ ] Phone authentication is enabled
- [ ] Firestore database is created
- [ ] Firebase credentials are updated in code
- [ ] SHA-1 fingerprint is added to Firebase
- [ ] Required permissions are in AndroidManifest.xml
- [ ] Dependencies are installed (`flutter pub get`)
- [ ] Device/emulator is connected

---

## 🎯 Next Steps

After successful setup:

1. **Test Login**: Try logging in with a test phone number
2. **Test Chat**: Open two devices/emulators and chat between them
3. **Customize**: Change colors, add features, etc.
4. **Deploy**: Build release APK and distribute

---

## 📚 Additional Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Firebase Phone Auth](https://firebase.google.com/docs/auth/android/phone-auth)
- [Cloud Firestore](https://firebase.google.com/docs/firestore)
- [Flutter Fire Plugins](https://pub.dev/packages?q=firebase)

---

## 💡 Tips

1. **Use Test Phone Numbers** during development to avoid SMS charges
2. **Enable Debug Logging** to see Firebase logs:
   ```dart
   await Firebase.initializeApp(options: ...);
   FirebaseApp.instance.setAutomaticDataCollectionEnabled(true);
   ```
3. **Hot Reload**: Use `r` in terminal to hot reload during development
4. **Debug Banner**: Disable with `debugShowCheckedModeBanner: false` in main.dart

---

**Need Help?**

- Check the troubleshooting section
- Review Firebase Console logs
- Open an issue on GitHub
- Join Flutter/Dart Discord communities

Happy Coding! 🚀
