import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'utils/theme.dart';
import 'utils/constants.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'encryption/encryption_service.dart';
import 'services/notification_service.dart';

/// Main entry point of the Charav Space application
void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'YOUR_API_KEY', // Replace with your Firebase API key
      appId: '1:YOUR_APP_ID:android:YOUR_APP_ID', // Replace with your Firebase App ID
      messagingSenderId: 'YOUR_SENDER_ID', // Replace with your Firebase Sender ID
      projectId: 'YOUR_PROJECT_ID', // Replace with your Firebase Project ID
      storageBucket: 'YOUR_PROJECT_ID.appspot.com',
    ),
  );
  
  // Initialize encryption service
  await encryptionService.initialize();
  
  // Initialize notification service
  await notificationService.initialize();
  
  // Run the app
  runApp(const CharavSpaceApp());
}

/// Main application widget
class CharavSpaceApp extends StatelessWidget {
  const CharavSpaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Provider for AuthService
        Provider<AuthService>(
          create: (_) => authService,
        ),
        
        // Add more providers as needed
        // Provider<ChatService>(create: (_) => chatService),
        // Provider<DatabaseService>(create: (_) => databaseService),
      ],
      child: MaterialApp(
        title: 'Charav Space',
        debugShowCheckedModeBanner: false,
        
        // Theme configuration
        theme: getLightTheme(),
        darkTheme: getDarkTheme(),
        themeMode: ThemeMode.system, // Use system theme preference
        
        // Initial route
        initialRoute: '/',
        
        // Route configuration
        routes: {
          '/': (context) => const SplashScreen(),
          // Add more routes as needed
        },
        
        // Error handling
        builder: (context, child) {
          return ErrorWidgetBuilder(
            child: child!,
          );
        },
      ),
    );
  }
}

/// Custom error widget for better error handling
class ErrorWidgetBuilder extends StatelessWidget {
  final Widget child;

  const ErrorWidgetBuilder({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return NotificationListener<FlutterErrorDetails>(
      onNotification: (error) {
        // Log error or send to crash reporting service
        debugPrint('Flutter Error: ${error.exception}');
        return true;
      },
      child: child,
    );
  }
}
