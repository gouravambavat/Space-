# 📱 Run Charav Space - Step by Step

## 🎯 Your Path to Running the App

### Choose Your Path:

#### Path A: I Have Flutter Installed
**Time: 5 minutes**

1. Open PowerShell in this folder
2. Run: `.\setup.ps1`
3. Connect Android device or start emulator
4. Run: `flutter run`
5. **Done!** App will launch ✨

---

#### Path B: I Need to Install Flutter First
**Time: 15 minutes**

Follow these steps in order:

### Step 1: Download Flutter (3 min)

1. Visit: https://docs.flutter.dev/get-started/install/windows
2. Click **"Download Flutter SDK"** (stable version)
3. Wait for download to complete (~500 MB)

### Step 2: Extract Flutter (2 min)

1. Extract the ZIP file
2. Move folder to: `C:\src\flutter`
   - **Important:** Use a path without spaces
   - Don't use Program Files

### Step 3: Add to PATH (3 min)

1. Press `Win + X` → Click "System"
2. Click "Advanced system settings"
3. Click "Environment Variables"
4. Under "User variables", select `Path` → Click "Edit"
5. Click "New"
6. Add: `C:\src\flutter\bin`
7. Click "OK" on all windows

### Step 4: Verify Installation (2 min)

Open a **NEW** PowerShell window and run:
```powershell
flutter --version
```

You should see Flutter version info!

### Step 5: Accept Android Licenses (3 min)

```powershell
flutter doctor --android-licenses
```
Press `y` for each license

### Step 6: Install Project Dependencies (2 min)

Navigate to project folder:
```powershell
cd "C:\Users\admin\Desktop\Charav Space"
flutter pub get
```

### Step 7: Connect Device (1 min)

**Option A - Physical Device:**
1. Enable USB debugging on phone
2. Connect via USB
3. Run: `flutter devices`

**Option B - Emulator:**
1. Open Android Studio
2. Tools → Device Manager
3. Start an emulator
4. Run: `flutter devices`

### Step 8: Launch the App! (1 min)

```powershell
flutter run
```

🎉 **The app will launch on your device!**

---

## 🔥 What You'll See

### Screen 1: Splash Screen (2 seconds)
- Green gradient background
- Animated app logo
- "Charav Space - Secure Messaging"

### Screen 2: Login Screen
- Phone number input
- Country code picker
- "Continue" button

### Screen 3: OTP Screen
- 6-digit code input boxes
- Resend timer (30 seconds)
- "Verify" button

### Screen 4: Home Screen (After Auth)
- Chat list
- Search bar
- Profile icon
- "New Chat" button

---

## ⚠️ Without Firebase Configuration

The app will launch but authentication won't work until you configure Firebase.

**To enable full functionality:**

See `INSTALL_AND_RUN.md` for Firebase setup (10 minutes)

**Quick Firebase Steps:**
1. Create project at https://console.firebase.google.com/
2. Enable Phone Authentication
3. Create Firestore Database
4. Download google-services.json
5. Place in: `android/app/google-services.json`
6. Update credentials in `lib/main.dart`

---

## 🛠️ Quick Commands Reference

| Command | What it does |
|---------|--------------|
| `flutter doctor` | Check installation |
| `flutter devices` | List connected devices |
| `flutter pub get` | Install dependencies |
| `flutter clean` | Clean build files |
| `flutter run` | Run the app |
| `flutter build apk --release` | Build release APK |

---

## 🐛 Troubleshooting

### "flutter command not found"
- Restart your terminal after adding to PATH
- Ensure you added `C:\src\flutter\bin` to PATH

### "No devices found"
- Enable USB debugging on phone
- Start emulator from Android Studio
- Run `flutter devices` to verify

### "Build failed"
```powershell
flutter clean
flutter pub get
flutter run
```

### "Firebase error"
- Configure Firebase first (see INSTALL_AND_RUN.md)
- Or test UI only (app will show screens but auth won't work)

---

## ✅ Success Indicators

You'll know it's working when:
- ✅ `flutter --version` shows version info
- ✅ `flutter devices` shows your device
- ✅ App launches on device
- ✅ You see the splash screen animation
- ✅ You can navigate through screens

---

## 📚 Additional Resources

- **Full Setup Guide:** `INSTALL_AND_RUN.md`
- **Firebase Config:** `SETUP_GUIDE.md`
- **Quick Reference:** `QUICK_REFERENCE.md`
- **Complete Docs:** `README.md`

---

## 🎊 You're Ready!

Choose your path above and start building! 🚀

**Need help?** Check the troubleshooting section or the detailed guides.
