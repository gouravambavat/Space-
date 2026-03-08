import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Helper functions for Charav Space
/// These utility functions are used throughout the app for common tasks

/// Format timestamp to a readable format
/// Examples: "10:30 AM", "Yesterday", "March 5"
String formatTimestamp(DateTime timestamp) {
  final now = DateTime.now();
  final difference = now.difference(timestamp);

  // If today, show time
  if (difference.inDays == 0) {
    return DateFormat('h:mm a').format(timestamp);
  }
  
  // If yesterday
  if (difference.inDays == 1) {
    return 'Yesterday';
  }
  
  // If this week, show day name
  if (difference.inDays < 7) {
    return DateFormat('EEEE').format(timestamp);
  }
  
  // Otherwise, show date
  return DateFormat('MMM d, yyyy').format(timestamp);
}

/// Get relative time string (e.g., "5 min ago", "2 hours ago")
String getRelativeTime(DateTime dateTime) {
  final now = DateTime.now();
  final difference = now.difference(dateTime);

  if (difference.inDays > 365) {
    return '${(difference.inDays / 365).floor()}y ago';
  } else if (difference.inDays > 30) {
    return '${(difference.inDays / 30).floor()}mo ago';
  } else if (difference.inDays > 0) {
    return '${difference.inDays}d ago';
  } else if (difference.inHours > 0) {
    return '${difference.inHours}h ago';
  } else if (difference.inMinutes > 0) {
    return '${difference.inMinutes}m ago';
  } else {
    return 'Just now';
  }
}

/// Show a loading dialog
void showLoadingDialog(BuildContext context, {String message = 'Loading...'}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      content: Row(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(width: 20),
          Text(message),
        ],
      ),
    ),
  );
}

/// Hide the loading dialog
void hideLoadingDialog(BuildContext context) {
  Navigator.of(context, rootNavigator: true).pop();
}

/// Show a snackbar message
void showSnackbar(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.red : Colors.green,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    ),
  );
}

/// Show an error snackbar
void showErrorSnackbar(BuildContext context, String message) {
  showSnackbar(context, message, isError: true);
}

/// Validate phone number format
bool isValidPhoneNumber(String phoneNumber) {
  // Remove spaces, dashes, and parentheses
  final cleaned = phoneNumber.replaceAll(RegExp(r'[\s\-\(\)]'), '');
  
  // Check if it starts with + and has at least 10 digits
  final digitPattern = RegExp(r'\d');
  final digits = cleaned.replaceAll(RegExp(r'[^\d]'), '');
  
  return digits.length >= 10 && digits.length <= 15;
}

/// Format phone number for display
String formatPhoneNumber(String phoneNumber) {
  // Basic formatting - can be enhanced based on country
  if (phoneNumber.length > 10) {
    return '${phoneNumber.substring(0, 3)} ${phoneNumber.substring(3, 7)} ${phoneNumber.substring(7)}';
  }
  return phoneNumber;
}

/// Get color from string (for avatar backgrounds)
Color getColorFromString(String text) {
  final colors = [
    Colors.red,
    Colors.pink,
    Colors.purple,
    Colors.deepPurple,
    Colors.indigo,
    Colors.blue,
    Colors.lightBlue,
    Colors.cyan,
    Colors.teal,
    Colors.green,
    Colors.lightGreen,
    Colors.lime,
    Colors.yellow,
    Colors.amber,
    Colors.orange,
    Colors.deepOrange,
    Colors.brown,
    Colors.grey,
    Colors.blueGrey,
  ];
  
  // Use hash code to consistently pick the same color for the same text
  final index = text.hashCode.abs() % colors.length;
  return colors[index];
}

/// Truncate text with ellipsis
String truncateText(String text, int maxLength) {
  if (text.length <= maxLength) {
    return text;
  }
  return '${text.substring(0, maxLength)}...';
}

/// Capitalize first letter of each word
String capitalizeWords(String text) {
  if (text.isEmpty) return text;
  return text.split(' ').map((word) {
    if (word.isEmpty) return word;
    return word[0].toUpperCase() + word.substring(1).toLowerCase();
  }).join(' ');
}

/// Check if a file extension is an image
bool isImageFile(String fileName) {
  final imageExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp'];
  final lowerFileName = fileName.toLowerCase();
  return imageExtensions.any((ext) => lowerFileName.endsWith(ext));
}

/// Get file size in human-readable format
String getFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
}

/// Delay execution for a specified duration
Future<void> delay(Duration duration) async {
  await Future.delayed(duration);
}

/// Parse ISO 8601 date string
DateTime? parseISODate(String? isoString) {
  if (isoString == null || isoString.isEmpty) return null;
  try {
    return DateTime.parse(isoString);
  } catch (e) {
    return null;
  }
}
