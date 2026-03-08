import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../utils/constants.dart';

/// NotificationService handles push notifications using Firebase Cloud Messaging
/// This service manages notification permissions, tokens, and message handling
class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = 
      FlutterLocalNotificationsPlugin();
  
  // Notification channel for Android
  static const String _channelId = 'charav_messages';
  static const String _channelName = 'Messages';
  static const String _channelDescription = 'Chat message notifications';
  
  /// Initialize notification service
  /// Call this when the app starts
  Future<void> initialize() async {
    try {
      // Request permission
      await requestPermission();
      
      // Initialize local notifications for Android
      await _initializeLocalNotifications();
      
      // Get FCM token
      await getToken();
      
      // Setup message handlers
      setupMessageHandlers();
      
      print('Notification service initialized');
    } catch (e) {
      print('Error initializing notification service: $e');
    }
  }
  
  /// Request notification permissions
  Future<void> requestPermission() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
        announcement: false,
        carPlay: false,
        criticalAlert: false,
      );
      
      print('Notification permission status: ${settings.authorizationStatus}');
    } catch (e) {
      print('Error requesting notification permission: $e');
    }
  }
  
  /// Initialize local notification settings
  Future<void> _initializeLocalNotifications() async {
    try {
      // Android initialization settings
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      
      // iOS initialization settings
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      
      // Combined initialization settings
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );
      
      // Initialize the plugin
      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: onNotificationTapped,
      );
      
      // Create notification channel for Android
      await _createNotificationChannel();
    } catch (e) {
      print('Error initializing local notifications: $e');
    }
  }
  
  /// Create notification channel for Android Oreo and above
  Future<void> _createNotificationChannel() async {
    try {
      const androidChannel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDescription,
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
        showBadge: true,
      );
      
      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(androidChannel);
    } catch (e) {
      print('Error creating notification channel: $e');
    }
  }
  
  /// Get FCM token for push notifications
  Future<String?> getToken() async {
    try {
      final token = await _messaging.getToken();
      print('FCM Token: $token');
      
      // TODO: Save this token to Firestore so other users can send notifications
      // await databaseService.saveNotificationToken(token);
      
      return token;
    } catch (e) {
      print('Error getting FCM token: $e');
      return null;
    }
  }
  
  /// Refresh FCM token
  Future<String?> refreshToken() async {
    try {
      await _messaging.deleteToken();
      return await getToken();
    } catch (e) {
      print('Error refreshing token: $e');
      return null;
    }
  }
  
  /// Setup message handlers for foreground, background, and terminated states
  void setupMessageHandlers() {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    
    // Handle notification taps when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessageTap);
    
    // Check if app was opened from a notification
    checkInitialMessage();
  }
  
  /// Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    print('Received foreground message: ${message.data}');
    
    // Show local notification
    showNotification(
      title: message.notification?.title ?? 'New Message',
      body: message.notification?.body ?? 'You have a new message',
      payload: message.data['chatId'] as String?,
    );
  }
  
  /// Handle notification tap when app is in background
  void _handleBackgroundMessageTap(RemoteMessage message) {
    print('Notification tapped: ${message.data}');
    
    // Navigate to chat screen
    // This will be handled by the UI layer
  }
  
  /// Check if app was launched from a notification
  Future<void> checkInitialMessage() async {
    try {
      final initialMessage = await _messaging.getInitialMessage();
      
      if (initialMessage != null) {
        print('App opened from notification: ${initialMessage.data}');
        
        // Navigate to chat screen
        // This will be handled by the UI layer
      }
    } catch (e) {
      print('Error checking initial message: $e');
    }
  }
  
  /// Show a local notification
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      // Android specific details
      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        playSound: true,
        enableVibration: true,
        showWhen: true,
      );
      
      // iOS specific details
      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      
      // Combined notification details
      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );
      
      // Show the notification
      await _localNotifications.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        notificationDetails,
        payload: payload,
      );
    } catch (e) {
      print('Error showing notification: $e');
    }
  }
  
  /// Handle notification tap callback
  void onNotificationTapped(NotificationResponse response) {
    print('Notification tapped: ${response.payload}');
    
    // Navigate to chat screen with the chatId from payload
    // This will be handled by the UI layer
  }
  
  /// Subscribe to a topic (for group chats or announcements)
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      print('Subscribed to topic: $topic');
    } catch (e) {
      print('Error subscribing to topic: $e');
    }
  }
  
  /// Unsubscribe from a topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      print('Unsubscribed from topic: $topic');
    } catch (e) {
      print('Error unsubscribing from topic: $e');
    }
  }
  
  /// Delete all notifications
  Future<void> cancelAllNotifications() async {
    try {
      await _localNotifications.cancelAll();
    } catch (e) {
      print('Error cancelling notifications: $e');
    }
  }
  
  /// Cancel a specific notification by ID
  Future<void> cancelNotification(int id) async {
    try {
      await _localNotifications.cancel(id);
    } catch (e) {
      print('Error cancelling notification: $e');
    }
  }
}

// Global instance for easy access
final notificationService = NotificationService();
