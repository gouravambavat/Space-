# 🚀 Charav Space - Quick Start Guide

## ⚡ Get Running in 15 Minutes!

### Step 1: Install Flutter (5 minutes)

#### For Windows:

1. **Download Flutter SDK:**
   - Go to: https://docs.flutter.dev/get-started/install/windows
   - Click "Download Flutter SDK"
   - Download the latest stable version

2. **Extract Flutter:**
   - Extract the downloaded ZIP file
   - Move to: `C:\src\flutter` (or any location WITHOUT spaces)
   - **Important:** Don't extract to Program Files or locations requiring admin rights

3. **Add Flutter to PATH:**
   - Press `Win + X` → Select "System"
   - Click "Advanced system settings"
   - Click "Environment Variables"
   - Under "User variables", find and select `Path`
   - Click "Edit" → "New"
   - Add: `C:\src\flutter\bin`
   - Click "OK" on all windows

4. **Verify Installation:**
   Open a NEW PowerShell/Command Prompt and run:
   ```bash
   flutter --version
   ```

### Step 2: Install Android Studio (if needed) (5 minutes)

1. **Download Android Studio:**
   - Go to: https://developer.android.com/studio
   - Download and install

2. **Install Android SDK:**
   - Open Android Studio
   - Go to: Tools → SDK Manager
   - Install: Android SDK Platform (API 34)
   - Install: Android SDK Build-Tools

3. **Accept Licenses:**
   ```bash
   flutter doctor --android-licenses
   ```
   Press `y` to accept all

### Step 3: Set Up Your Device (2 minutes)

#### Option A: Physical Android Device
1. Enable Developer Options on your phone:
   - Settings → About Phone → Tap "Build Number" 7 times
2. Enable USB Debugging:
   - Settings → Developer Options → USB Debugging → ON
3. Connect phone via USB
4. Verify connection:
   ```bash
   flutter devices
   ```

#### Option B: Android Emulator
1. In Android Studio: Tools → Device Manager
2. Create Virtual Device
3. Download system image (API 34 recommended)
4. Start emulator
5. Verify:
   ```bash
   flutter devices
   ```

### Step 4: Run the App (3 minutes)

1. **Navigate to project:**
   ```bash
   cd "C:\Users\admin\Desktop\Charav Space"
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Check setup:**
   ```bash
   flutter doctor
   ```
   Fix any issues shown

4. **Run the app!**
   ```bash
   flutter run
   ```

---

## 🔥 Firebase Setup (Required for Full Functionality)

### Quick Firebase Config (10 minutes):

1. **Create Firebase Project:**
   - Visit: https://console.firebase.google.com/
   - Click "Add project"
   - Name: "Charav Space"
   - Follow the wizard

2. **Enable Phone Auth:**
   - Authentication → Sign-in method → Phone → Enable

3. **Create Firestore Database:**
   - Firestore Database → Create database → Start in test mode

4. **Download Config:**
   - Project Settings → Your apps → Android
   - Package name: `com.charavspace.charav_space`
   - Download `google-services.json`
   - Place in: `android/app/google-services.json`

5. **Update Code:**
   
   Edit `lib/main.dart` (lines 19-25):
   ```dart
   await Firebase.initializeApp(
     options: const FirebaseOptions(
       apiKey: 'YOUR_ACTUAL_KEY',
       appId: '1:YOUR_APP_ID:android:YOUR_ID',
       messagingSenderId: 'YOUR_SENDER_ID',
       projectId: 'YOUR_PROJECT_ID',
       storageBucket: 'YOUR_PROJECT_ID.appspot.com',
     ),
   );
   ```

6. **Add SHA-1 Fingerprint:**
   ```bash
   keytool -list -v -keystore %USERPROFILE%\.android\debug.keystore -alias androiddebugkey -storepass android -keypass android
   ```
   Copy the SHA-1 and add to Firebase Console

---

## 🎯 Testing Without Firebase (UI Demo Mode)

Want to see the UI first? You can run the app in demo mode!

The app will show:
- ✅ Splash screen animation
- ✅ Login screen UI
- ✅ OTP screen UI
- ❌ Won't connect to Firebase (until configured)

---

## 🐛 Common Issues & Fixes

### Issue: "No devices found"
**Solution:**
```bash
# For physical device
- Enable USB debugging
- Reconnect USB cable
- Check phone for "Allow USB debugging" prompt

# For emulator
- Start emulator from Android Studio
- Wait for full boot
- Run: flutter devices
```

### Issue: "Build failed - Gradle"
**Solution:**
```bash
flutter clean
flutter pub get
flutter run
```

### Issue: "Firebase not initialized"
**Solution:**
- Ensure `google-services.json` is in `android/app/` folder
- Check package name matches in Firebase Console
- Update Firebase credentials in main.dart

### Issue: "Phone auth not working"
**Solution:**
- Add SHA-1 fingerprint to Firebase project
- Use test phone numbers in Firebase Console
- Try a real device (emulators may have issues)

---

## ✅ Verification Checklist

Before running, ensure:
- [ ] Flutter installed (`flutter --version` works)
- [ ] Android SDK installed
- [ ] Device connected/emulator running
- [ ] `flutter doctor` shows no critical issues
- [ ] Dependencies installed (`flutter pub get`)

---

## 🎉 Success!

When the app launches successfully, you'll see:
1. **Splash Screen** - Animated logo (2 seconds)
2. **Login Screen** - Enter phone number
3. **OTP Screen** - Verification code input
4. **Home Screen** - Chat list (after authentication)

---

## 📞 Need Help?

### Check These Files:
- `SETUP_GUIDE.md` - Detailed Firebase setup
- `README.md` - Complete documentation
- `QUICK_REFERENCE.md` - Common commands and tasks

### Useful Commands:
```bash
# Check Flutter installation
flutter doctor

# List connected devices
flutter devices

# Install dependencies
flutter pub get

# Clean build files
flutter clean

# Run in debug mode
flutter run

# Build release APK
flutter build apk --release
```

---

## 🚀 What's Next?

Once running:
1. Test the beautiful UI animations
2. Try dark mode (follows system theme)
3. Configure Firebase for full functionality
4. Test with two devices to see real-time chat!

---

**Happy Coding! 🎊**

*Your secure chat app is just minutes away!*
