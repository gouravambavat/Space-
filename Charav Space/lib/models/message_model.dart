import 'package:cloud_firestore/cloud_firestore.dart';

/// MessageType defines the type of message being sent
enum MessageType {
  text,      // Regular text message
  image,     // Image message
  system,    // System-generated message (e.g., encryption notice)
}

/// MessageModel represents a chat message in Charav Space.
/// All messages are encrypted before being stored in Firebase.
class Message {
  // Unique message ID
  final String id;
  
  // ID of the user who sent the message
  final String senderId;
  
  // ID of the user who received the message
  final String receiverId;
  
  // Encrypted message content
  // For text messages: encrypted text
  // For image messages: encrypted image URL
  final String content;
  
  // When the message was sent
  final DateTime timestamp;
  
  // Type of message (text, image, system)
  final MessageType messageType;
  
  // Whether the message has been read by the receiver
  final bool isRead;
  
  // If message was deleted, when it was deleted
  final DateTime? deletedAt;
  
  // Optional: IV (Initialization Vector) used for encryption
  // Stored separately for security
  final String? iv;
  
  // Optional: Additional metadata (e.g., image thumbnail, caption)
  final Map<String, dynamic>? metadata;

  /// Constructor for creating a new Message instance
  Message({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    DateTime? timestamp,
    this.messageType = MessageType.text,
    this.isRead = false,
    this.deletedAt,
    this.iv,
    this.metadata,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Create a Message from Firestore document
  /// Converts Firestore data into a Message object
  factory Message.fromMap(Map<String, dynamic> map, {String? documentId}) {
    return Message(
      id: documentId ?? map['id'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      content: map['content'] ?? '',
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      messageType: MessageType.values.firstWhere(
        (type) => type.toString() == 'MessageType.${map['messageType']}',
        orElse: () => MessageType.text,
      ),
      isRead: map['isRead'] ?? false,
      deletedAt: (map['deletedAt'] as Timestamp?)?.toDate(),
      iv: map['iv'],
      metadata: map['metadata'] != null ? Map<String, dynamic>.from(map['metadata']) : null,
    );
  }

  /// Convert Message to Firestore document
  /// Prepares message data for storage in Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'content': content,
      'timestamp': Timestamp.fromDate(timestamp),
      'messageType': messageType.name,
      'isRead': isRead,
      'deletedAt': deletedAt != null ? Timestamp.fromDate(deletedAt!) : null,
      'iv': iv,
      'metadata': metadata,
    };
  }

  /// Create a copy of the message with updated fields
  /// Useful for updating message status (e.g., marking as read)
  Message copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    String? content,
    DateTime? timestamp,
    MessageType? messageType,
    bool? isRead,
    DateTime? deletedAt,
    String? iv,
    Map<String, dynamic>? metadata,
  }) {
    return Message(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      messageType: messageType ?? this.messageType,
      isRead: isRead ?? this.isRead,
      deletedAt: deletedAt ?? this.deletedAt,
      iv: iv ?? this.iv,
      metadata: metadata ?? this.metadata,
    );
  }

  /// Check if message was deleted
  bool get isDeleted => deletedAt != null;

  /// Get formatted timestamp for display
  /// Returns time in HH:MM format
  String getFormattedTime() {
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Get relative time string (e.g., "5 min ago", "2 hours ago")
  String getRelativeTime() {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()} year${(difference.inDays / 365).floor() > 1 ? 's' : ''} ago';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} month${(difference.inDays / 30).floor() > 1 ? 's' : ''} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }

  /// Create a text message helper
  static Message createTextMessage({
    required String senderId,
    required String receiverId,
    required String content,
    String? iv,
  }) {
    return Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: senderId,
      receiverId: receiverId,
      content: content,
      messageType: MessageType.text,
      iv: iv,
    );
  }

  /// Create an image message helper
  static Message createImageMessage({
    required String senderId,
    required String receiverId,
    required String imageUrl,
    String? iv,
    Map<String, dynamic>? metadata,
  }) {
    return Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: senderId,
      receiverId: receiverId,
      content: imageUrl,
      messageType: MessageType.image,
      iv: iv,
      metadata: metadata,
    );
  }
}
