# 🚀 Charav Space - Secure Messaging App

A modern, secure chat application built with Flutter, featuring end-to-end encryption, Firebase authentication, and real-time messaging. Inspired by Signal and WhatsApp.

![Charav Space](assets/splash_logo.png)

## ✨ Features

### 🔐 Security & Privacy
- **End-to-End Encryption**: All messages are encrypted using AES-256-GCM before being sent to the server
- **Phone Number Verification**: Secure OTP-based authentication via Firebase
- **Secure Key Storage**: Encryption keys stored securely using flutter_secure_storage
- **Message Deletion**: Support for deleting messages (soft and hard delete)

### 💬 Chat Features
- **Real-time Messaging**: Send and receive messages instantly using Firebase Firestore
- **Image Sharing**: Share images from gallery or camera
- **Typing Indicators**: See when someone is typing
- **Online/Offline Status**: Real-time user presence indicators
- **Read Receipts**: Double-tick system for message read status
- **Message Timestamps**: Accurate time display for all messages
- **Chat Bubbles**: Modern, Signal-like chat bubble UI

### 🎨 User Interface
- **Modern Design**: Clean, minimal UI inspired by Signal and Telegram
- **Dark Mode**: Full dark mode support following system preferences
- **Smooth Animations**: Beautiful transitions and micro-interactions
- **Responsive Layout**: Optimized for all Android device sizes
- **Custom Avatars**: Colorful avatar generation from initials

### 🔔 Notifications
- **Push Notifications**: Firebase Cloud Messaging integration
- **Local Notifications**: In-app notifications for new messages
- **Notification Channels**: Proper Android Oreo+ channel management

## 📱 Screenshots

<!-- Add screenshots here -->

## 🏗️ Project Structure

```
charav_space/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── screens/                     # All app screens
│   │   ├── splash_screen.dart
│   │   ├── login_screen.dart
│   │   ├── otp_screen.dart
│   │   ├── home_screen.dart
│   │   ├── chat_screen.dart
│   │   └── profile_screen.dart
│   ├── widgets/                     # Reusable UI components
│   │   ├── chat_bubble.dart
│   │   ├── message_input.dart
│   │   ├── user_tile.dart
│   │   └── custom_button.dart
│   ├── services/                    # Business logic & Firebase integration
│   │   ├── auth_service.dart
│   │   ├── chat_service.dart
│   │   ├── database_service.dart
│   │   └── notification_service.dart
│   ├── models/                      # Data models
│   │   ├── user_model.dart
│   │   └── message_model.dart
│   ├── utils/                       # Helper functions & constants
│   │   ├── constants.dart
│   │   ├── theme.dart
│   │   └── helpers.dart
│   ├── encryption/                  # Encryption logic
│   │   └── encryption_service.dart
│   └── firebase/                    # Firebase configuration
│       └── firebase_options.dart
├── android/                         # Android-specific files
├── assets/                          # Images, fonts, etc.
├── pubspec.yaml                     # Dependencies
└── README.md                        # This file
```

## 🚀 Getting Started

### Prerequisites

Before you begin, ensure you have:
- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Android Studio / VS Code
- A Firebase account
- An Android device/emulator for testing

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/charav-space.git
cd charav-space
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Firebase Setup

#### Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project" and follow the wizard
3. Enter your project name (e.g., "Charav Space")

#### Enable Authentication

1. In Firebase Console, go to **Authentication** → **Sign-in method**
2. Enable **Phone** authentication
3. Add test phone numbers if needed for development

#### Set Up Firestore Database

1. Go to **Firestore Database** → **Create database**
2. Start in **test mode** (you can set up security rules later)
3. Choose a location closest to your users

#### Configure Firebase for Android

1. In Firebase Console, go to **Project Settings** ⚙️
2. Under "Your apps", click the **Android** icon
3. Register your app with package name: `com.charavspace.charav_space`
4. Download `google-services.json`
5. Place it in: `android/app/google-services.json`

#### Get Firebase Configuration

In Firebase Console → Project Settings → General → Your apps:
- Copy the **Web API Key**
- Copy the **App ID**
- Copy the **Project ID**
- Copy the **Messaging Sender ID**

Update these values in:
- `lib/main.dart` (line 19-25)
- `lib/firebase/firebase_options.dart` (all platform configurations)

#### Enable Cloud Messaging (FCM)

1. Go to **Cloud Messaging** in Firebase Console
2. Note down your server credentials (for future backend integration)

### 4. Update Configuration Files

#### Update `lib/main.dart`

Replace the placeholder Firebase options with your actual credentials:

```dart
await Firebase.initializeApp(
  options: const FirebaseOptions(
    apiKey: 'YOUR_ACTUAL_API_KEY',
    appId: '1:YOUR_ACTUAL_APP_ID:android:YOUR_APP_ID',
    messagingSenderId: 'YOUR_ACTUAL_SENDER_ID',
    projectId: 'YOUR_ACTUAL_PROJECT_ID',
    storageBucket: 'YOUR_ACTUAL_PROJECT_ID.appspot.com',
  ),
);
```

#### Update `lib/firebase/firebase_options.dart`

Update all platform-specific configurations with your Firebase credentials.

### 5. Android Configuration

#### Update `android/app/build.gradle`

Ensure minimum SDK version is at least 21:

```gradle
android {
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 33
        // ... other config
    }
}
```

#### Add Permissions to `android/app/src/main/AndroidManifest.xml`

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
    
    <!-- ... other permissions -->
</manifest>
```

### 6. Run the App

```bash
# For Android
flutter run

# For specific device
flutter devices
flutter run -d <device_id>
```

## 🔧 Development

### Running in Debug Mode

```bash
flutter run --debug
```

### Building for Release

```bash
flutter build apk --release
```

The APK will be located at: `build/app/outputs/flutter-apk/app-release.apk`

### Running Tests

```bash
flutter test
```

## 🛠️ Technologies Used

### Core Technologies
- **Flutter**: Cross-platform mobile framework
- **Dart**: Programming language
- **Firebase**: Backend-as-a-Service

### Firebase Services
- **Firebase Auth**: Phone number authentication
- **Cloud Firestore**: NoSQL real-time database
- **Firebase Cloud Messaging**: Push notifications
- **Firebase Storage**: Image storage (future implementation)

### Key Packages

| Package | Purpose |
|---------|---------|
| `firebase_core` | Firebase initialization |
| `firebase_auth` | Phone OTP authentication |
| `cloud_firestore` | Real-time database |
| `firebase_messaging` | Push notifications |
| `encrypt` | AES encryption/decryption |
| `flutter_secure_storage` | Secure key storage |
| `provider` | State management |
| `image_picker` | Image selection |
| `cached_network_image` | Image caching |
| `google_fonts` | Custom fonts |
| `flutter_animate` | Animations |
| `country_code_picker` | Country code selection |

## 🔐 Security Features

### Message Encryption
- **Algorithm**: AES-256-GCM
- **Key Generation**: Cryptographically secure random generation
- **Key Storage**: Android Keystore / iOS Keychain
- **IV Management**: Unique IV per message

### Authentication Flow
1. User enters phone number
2. Firebase sends OTP via SMS
3. User enters OTP code
4. Firebase verifies and returns user credentials
5. App creates/updates user in Firestore
6. Encryption key generated and stored securely

## 📝 Database Schema

### Collections

#### `users`
```javascript
{
  id: string,              // Firebase Auth UID
  phoneNumber: string,     // User's phone number
  displayName: string?,    // User's chosen name
  photoURL: string?,       // Profile picture URL
  createdAt: timestamp,    // Account creation date
  lastSeen: timestamp?,    // Last online time
  isOnline: boolean,       // Current online status
  status: string?          // About/Status message
}
```

#### `messages`
```javascript
{
  id: string,              // Unique message ID
  senderId: string,        // Sender's UID
  receiverId: string,      // Receiver's UID
  content: string,         // Encrypted message content
  timestamp: timestamp,    // When message was sent
  messageType: string,     // 'text' | 'image' | 'system'
  isRead: boolean,         // Read receipt
  deletedAt: timestamp?,   // When message was deleted
  iv: string,              // Encryption IV
  metadata: map?           // Additional data (e.g., image info)
}
```

#### `chat_rooms`
```javascript
{
  participants: array,     // Array of user IDs
  lastMessage: string,     // Last message preview
  lastMessageTime: timestamp,
  lastMessageSenderId: string,
  updatedAt: timestamp,
  typing: map             // Typing indicators
}
```

## 🎨 Customization

### Changing App Colors

Edit `lib/utils/constants.dart`:

```dart
class AppColors {
  static const Color primary = Color(0xFF34C759); // Change this
  // ... other colors
}
```

### Changing App Name

1. Update `pubspec.yaml`:
```yaml
name: your_app_name
description: Your description
```

2. Update `android/app/src/main/AndroidManifest.xml`:
```xml
<application android:label="Your App Name">
```

### Changing Theme

Edit `lib/utils/theme.dart` to customize light and dark themes.

## 🐛 Troubleshooting

### Common Issues

#### 1. Firebase Initialization Error
**Problem**: "No Firebase App" error
**Solution**: Ensure `google-services.json` is in the correct location and Firebase options are updated

#### 2. Phone Auth Not Working
**Problem**: OTP not being sent
**Solution**: 
- Check that Phone authentication is enabled in Firebase Console
- Verify SHA-1 fingerprint is added to Firebase project
- Use a real device (phone auth may not work on emulators)

#### 3. Build Failed - Duplicate Files
**Problem**: Duplicate `google-services.json` files
**Solution**: Remove any duplicate files from your project

#### 4. Encryption Key Lost After App Reinstall
**Note**: This is expected behavior. Messages encrypted with the old key cannot be decrypted.
**Solution**: Implement key backup/restore mechanism for production apps

### Getting Help

- Check existing issues on GitHub
- Review Firebase documentation
- Join Flutter/Dart communities

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 👥 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 🙏 Acknowledgments

- Design inspiration from Signal and Telegram
- Firebase team for excellent backend services
- Flutter community for amazing packages

## 📞 Contact

For questions or support:
- Open an issue on GitHub
- Email: support@charavspace.com (if applicable)

## 🗺️ Roadmap

### Phase 1 (Current) ✅
- Basic chat functionality
- Phone authentication
- End-to-end encryption
- Text and image messages

### Phase 2 (Upcoming)
- Group chats
- Voice messages
- Video sharing
- Message reactions
- Emoji picker

### Phase 3 (Future)
- Voice calls
- Video calls
- Message forwarding
- Starred messages
- Chat backups
- Multi-device sync

---

**Made with ❤️ using Flutter**

*Secure messaging for everyone*
