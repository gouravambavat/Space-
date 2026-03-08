import 'package:cloud_firestore/cloud_firestore.dart';

/// UserModel represents a user in the Charav Space application.
/// This model is used to store and retrieve user data from Firebase Firestore.
class User {
  // Unique user ID (same as Firebase Auth UID)
  final String id;
  
  // User's phone number with country code
  final String phoneNumber;
  
  // Display name chosen by the user
  final String? displayName;
  
  // Profile picture URL
  final String? photoURL;
  
  // Account creation timestamp
  final DateTime createdAt;
  
  // Last time the user was online
  final DateTime? lastSeen;
  
  // Whether the user is currently online
  final bool isOnline;
  
  // User's status message or about info
  final String? status;

  /// Constructor for creating a new User instance
  User({
    required this.id,
    required this.phoneNumber,
    this.displayName,
    this.photoURL,
    DateTime? createdAt,
    this.lastSeen,
    this.isOnline = false,
    this.status,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Create a User from Firestore document
  /// This converts Firestore data into a User object
  factory User.fromMap(Map<String, dynamic> map, {String? documentId}) {
    return User(
      id: documentId ?? map['id'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      displayName: map['displayName'],
      photoURL: map['photoURL'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastSeen: (map['lastSeen'] as Timestamp?)?.toDate(),
      isOnline: map['isOnline'] ?? false,
      status: map['status'],
    );
  }

  /// Convert User to Firestore document
  /// This prepares user data for storage in Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'phoneNumber': phoneNumber,
      'displayName': displayName,
      'photoURL': photoURL,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastSeen': lastSeen != null ? Timestamp.fromDate(lastSeen!) : null,
      'isOnline': isOnline,
      'status': status,
    };
  }

  /// Create a copy of the user with updated fields
  /// Useful for updating specific user properties
  User copyWith({
    String? id,
    String? phoneNumber,
    String? displayName,
    String? photoURL,
    DateTime? createdAt,
    DateTime? lastSeen,
    bool? isOnline,
    String? status,
  }) {
    return User(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      createdAt: createdAt ?? this.createdAt,
      lastSeen: lastSeen ?? this.lastSeen,
      isOnline: isOnline ?? this.isOnline,
      status: status ?? this.status,
    );
  }

  /// Get a formatted display name
  /// Returns displayName if available, otherwise returns phone number
  String getDisplayName() {
    return displayName ?? phoneNumber;
  }

  /// Get initials for avatar
  /// Used when no profile picture is available
  String getInitials() {
    if (displayName != null && displayName!.isNotEmpty) {
      // Take first letter of first and last word
      final words = displayName!.trim().split(' ');
      if (words.length > 1) {
        return '${words[0][0]}${words[words.length - 1][0]}'.toUpperCase();
      }
      return words[0].substring(0, 1).toUpperCase();
    }
    // Fallback to phone number initials
    return phoneNumber.substring(0, 2).toUpperCase();
  }
}
