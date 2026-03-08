# 🚀 Quick Reference - Charav Space

## ⚡ Quick Start Commands

```bash
# Install dependencies
flutter pub get

# Run on connected device
flutter run

# Run in debug mode
flutter run --debug

# Clean build
flutter clean && flutter pub get

# Build release APK
flutter build apk --release

# Check for issues
flutter doctor
```

---

## 🔑 Key Files to Configure

### Firebase Configuration
| File | What to Change |
|------|----------------|
| `lib/main.dart` | Firebase options (lines 19-25) |
| `lib/firebase/firebase_options.dart` | All platform configs |
| `android/app/google-services.json` | Download from Firebase |

### Android Configuration
| File | Purpose |
|------|---------|
| `android/app/build.gradle` | App config & dependencies |
| `android/app/src/main/AndroidManifest.xml` | Permissions |
| `android/build.gradle` | Project dependencies |

---

## 📱 Main Entry Points

### App Starts Here
```dart
// lib/main.dart line 13
void main() async {
  await Firebase.initializeApp(options: ...);
  runApp(const CharavSpaceApp());
}
```

### Navigation Flow
```
SplashScreen → LoginScreen → OTPScreen → HomeScreen → ChatScreen
                                    ↘ ProfileScreen
```

---

## 💬 Sending Messages

### Send Text Message
```dart
// In chat_screen.dart or via ChatService
await chatService.sendTextMessage(receiverId, messageText);
```

### Send Image Message
```dart
await chatService.sendImageMessage(
  receiverId,
  imageUrl,
  metadata: {...},
);
```

### Receive Messages (Stream)
```dart
StreamBuilder<List<Message>>(
  stream: chatService.getMessages(receiverId),
  builder: (context, snapshot) {
    // Handle messages
  },
)
```

---

## 🔐 Encryption Usage

### Encrypt Message
```dart
final encrypted = await encryptionService.encrypt(messageText);
// Returns: {'encrypted': 'base64', 'iv': 'base64'}
```

### Decrypt Message
```dart
final decrypted = await encryptionService.decrypt(
  encryptedContent,
  ivBase64,
);
```

---

## 👤 User Management

### Get Current User
```dart
final currentUser = authService.currentUser;
final userId = authService.userId;
```

### Update Profile
```dart
await authService.updateUserProfile(
  displayName: 'New Name',
  status: 'New Status',
  photoURL: 'https://...',
);
```

### Get User Data
```dart
final user = await authService.getUserData(userId);
```

---

## 🎨 Theme Customization

### Change Primary Color
```dart
// lib/utils/constants.dart
static const Color primary = Color(0xFF34C759); // Change this
```

### Modify Theme
```dart
// lib/utils/theme.dart
ThemeData getLightTheme {
  return ThemeData(
    primaryColor: YourColor,
    // ... modify other properties
  );
}
```

---

## 📊 Database Structure

### Collections
```
/users/{userId}
  ├── id
  ├── phoneNumber
  ├── displayName
  ├── photoURL
  ├── createdAt
  ├── lastSeen
  ├── isOnline
  └── status

/messages/{chatRoomId}/messages/{messageId}
  ├── id
  ├── senderId
  ├── receiverId
  ├── content (encrypted)
  ├── timestamp
  ├── messageType
  ├── isRead
  ├── deletedAt
  ├── iv
  └── metadata

/chat_rooms/{chatRoomId}
  ├── participants: [userId1, userId2]
  ├── lastMessage
  ├── lastMessageTime
  └── typing
```

---

## 🔧 Common Tasks

### Show Loading Dialog
```dart
showLoadingDialog(context, message: 'Loading...');
hideLoadingDialog(context);
```

### Show Snackbar
```dart
showSnackbar(context, 'Success message');
showErrorSnackbar(context, 'Error message');
```

### Navigate to Screen
```dart
Navigator.of(context).push(
  MaterialPageRoute(builder: (_) => NewScreen()),
);

// Replace all
Navigator.of(context).pushAndRemoveUntil(
  MaterialPageRoute(builder: (_) => NewScreen()),
  (route) => false,
);
```

---

## 🐛 Debugging

### Enable Logging
```dart
// Add to main.dart after Firebase init
FirebaseFirestore.instance.settings = Settings(
  persistenceEnabled: true,
  cacheSizeBytes: CacheSizeBytes.UNLIMITED,
);

// Print logs
print('Debug message');
```

### Check Auth State
```dart
authService.authStateChanges.listen((user) {
  print('Auth state changed: ${user?.uid}');
});
```

---

## 📦 Adding Dependencies

Edit `pubspec.yaml`:
```yaml
dependencies:
  flutter:
    sdk: flutter
  your_package: ^version
```

Then run:
```bash
flutter pub get
```

---

## 🔥 Firebase Console URLs

- **Console**: https://console.firebase.google.com/
- **Authentication**: Console → Authentication → Sign-in method
- **Firestore**: Console → Firestore Database
- **FCM**: Console → Cloud Messaging
- **Settings**: Console → Project Settings

---

## 📱 Testing Phone Auth

### Use Test Phone Numbers
1. Firebase Console → Authentication → Sign-in method → Phone
2. Add test phone numbers
3. Set test OTP codes
4. Use during development (no SMS sent)

### Example Test Numbers
```
+1 123-456-7890 (OTP: 123456)
+91 98765-43210 (OTP: 654321)
```

---

## 🎯 Service Methods Reference

### AuthService
```dart
authService.sendOTP(phoneNumber, onCodeSent: callback)
authService.verifyOTP(verificationId, smsCode)
authService.signOut()
authService.getCurrentUser()
authService.updateUserProfile(...)
```

### ChatService
```dart
chatService.sendTextMessage(receiverId, text)
chatService.sendImageMessage(receiverId, imageUrl)
chatService.getMessages(otherUserId)
chatService.markAllMessagesAsRead(otherUserId)
chatService.deleteMessage(messageId, otherUserId)
chatService.setTypingIndicator(otherUserId)
```

### DatabaseService
```dart
databaseService.createUser(user)
databaseService.getUserById(userId)
databaseService.searchUsers(query)
databaseService.sendMessage(message)
databaseService.getMessages(userId1, userId2)
databaseService.deleteMessage(messageId, ...)
```

---

## 🎨 Widget Usage

### ChatBubble
```dart
ChatBubble(
  message: message,
  isSender: true,
  decryptedContent: 'Hello',
  onLongPress: () => print('Long pressed'),
)
```

### MessageInput
```dart
MessageInput(
  onSendMessage: (text) => sendMessage(text),
  onImageSelected: (file) => sendImage(file),
  isTyping: _isTyping,
  onTypingChanged: () => setTyping(),
)
```

### UserTile
```dart
UserTile(
  user: user,
  lastMessage: 'Hello',
  lastMessageTime: DateTime.now(),
  unreadCount: 3,
  onTap: () => navigateToChat(),
)
```

### CustomButton
```dart
CustomButton(
  text: 'Continue',
  onPressed: () => print('Pressed'),
  isLoading: false,
  icon: Icons.send,
)
```

---

## 🌐 Environment Setup

### Flutter Version Required
```
Flutter 3.x
Dart 3.x
```

### Minimum SDK Versions
```yaml
android:
  minSdkVersion: 21
  targetSdkVersion: 34
```

---

## 📝 Code Style

### Naming Conventions
- **Files**: snake_case (e.g., `chat_bubble.dart`)
- **Classes**: PascalCase (e.g., `ChatBubble`)
- **Variables**: camelCase (e.g., `messageText`)
- **Constants**: camelCase with static const (e.g., `static const Color primary`)

### File Organization
```
lib/
├── screens/     # Full-screen widgets
├── widgets/     # Reusable components
├── services/    # Business logic
├── models/      # Data classes
├── utils/       # Helpers & constants
└── encryption/  # Security code
```

---

## 🔍 Finding Things

### Looking for...
- **Authentication logic?** → `services/auth_service.dart`
- **Message UI?** → `widgets/chat_bubble.dart` & `widgets/message_input.dart`
- **Database queries?** → `services/database_service.dart`
- **Encryption code?** → `encryption/encryption_service.dart`
- **Theme colors?** → `utils/constants.dart` & `utils/theme.dart`
- **Screens?** → `screens/` folder
- **Models?** → `models/` folder

---

## 🆘 Emergency Commands

### If Build Fails
```bash
flutter clean
flutter pub get
flutter run
```

### If Firebase Issues
```bash
# Delete and re-add google-services.json
rm android/app/google-services.json
# Download again from Firebase
```

### If Dependencies Broken
```bash
flutter pub cache repair
flutter pub get
```

---

## 📞 Quick Links

- **Flutter Docs**: https://docs.flutter.dev/
- **Firebase Docs**: https://firebase.google.com/docs
- **Material Design**: https://material.io/design
- **Dart Language**: https://dart.dev/guides

---

**Keep this handy for quick reference! 📌**
