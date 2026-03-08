import 'package:flutter/material.dart';

/// App Colors - Inspired by Signal's color palette
/// These colors are used throughout the application for consistent branding
class AppColors {
  // Primary brand color - Signal-like green
  static const Color primary = Color(0xFF34C759);
  
  // Dark variant of primary color
  static const Color primaryDark = Color(0xFF28A745);
  
  // Light variant for backgrounds
  static const Color primaryLight = Color(0xFF34C75915);
  
  // Error color for warnings and errors
  static const Color error = Color(0xFFDC3545);
  
  // Success color
  static const Color success = Color(0xFF28A745);
  
  // Warning color
  static const Color warning = Color(0xFFFFC107);
  
  // Info color
  static const Color info = Color(0xFF17A2B8);
}

/// Light Theme Colors
class LightThemeColors {
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF5F5F5);
  static const Color card = Color(0xFFFFFFFF);
  static const Color text = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6B6B6B);
  static const Color divider = Color(0xFFE0E0E0);
  static const Color chatBubbleSent = Color(0xFF34C759);
  static const Color chatBubbleReceived = Color(0xFFF0F0F0);
  static const Color chatTextSent = Color(0xFFFFFFFF);
  static const Color chatTextReceived = Color(0xFF1A1A1A);
  static const Color appBar = Color(0xFFFFFFFF);
  static const Color icon = Color(0xFF1A1A1A);
  static const Color iconSecondary = Color(0xFF6B6B6B);
}

/// Dark Theme Colors
class DarkThemeColors {
  static const Color background = Color(0xFF1A1A1A);
  static const Color surface = Color(0xFF2D2D2D);
  static const Color card = Color(0xFF2D2D2D);
  static const Color text = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color divider = Color(0xFF3D3D3D);
  static const Color chatBubbleSent = Color(0xFF34C759);
  static const Color chatBubbleReceived = Color(0xFF3D3D3D);
  static const Color chatTextSent = Color(0xFFFFFFFF);
  static const Color chatTextReceived = Color(0xFFFFFFFF);
  static const Color appBar = Color(0xFF2D2D2D);
  static const Color icon = Color(0xFFFFFFFF);
  static const Color iconSecondary = Color(0xFFB0B0B0);
}

/// Firebase Firestore Collection Names
/// Using constants to avoid typos and make updates easier
class Collections {
  static const String users = 'users';
  static const String messages = 'messages';
  static const String chatRooms = 'chat_rooms';
  static const String notifications = 'notifications';
}

/// Regular Expressions for validation
class RegexPatterns {
  // Phone number pattern (international format)
  static const String phone = r'^[+]?[(]?[0-9]{1,4}[)]?[-\s./0-9]*$';
  
  // Email pattern (for future use)
  static const String email = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
  
  // Name pattern (letters, spaces, and basic punctuation)
  static const String name = r'^[a-zA-Z\s\.\-\']+$';
}

/// Default values and constants
class Defaults {
  // Default avatar colors for different users
  static const List<Color> avatarColors = [
    Color(0xFF34C759), // Green
    Color(0xFF007AFF), // Blue
    Color(0xFF5856D6), // Purple
    Color(0xFFFF9500), // Orange
    Color(0xFFFF2D55), // Pink
    Color(0xFFAF52DE), // Violet
    Color(0xFF00C7BE), // Teal
    Color(0xFFFFCC00), // Yellow
  ];
  
  // Default status message
  static const String defaultStatus = 'Hey there! I am using Charav Space.';
  
  // Message pagination limit
  static const int messagesPerPage = 20;
  
  // OTP code length
  static const int otpLength = 6;
  
  // OTP resend cooldown in seconds
  static const int otpResendCooldown = 30;
  
  // Typing indicator timeout in milliseconds
  static const int typingTimeout = 2000;
  
  // Online status timeout in minutes
  static const int onlineTimeout = 5;
}

/// API Endpoints (for future use)
class ApiEndpoints {
  // Placeholder for future REST API endpoints
  static const String baseUrl = 'https://api.charavspace.com';
  static const String sendNotification = '$baseUrl/notifications/send';
}

/// Asset paths
class Assets {
  static const String logo = 'assets/logo.png';
  static const String splashLogo = 'assets/splash_logo.png';
}
