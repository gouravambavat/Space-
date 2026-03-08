import 'dart:async';
import '../models/message_model.dart';
import '../encryption/encryption_service.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';

/// ChatService handles all chat-related operations
/// including sending/receiving messages, encryption, and typing indicators
class ChatService {
  final DatabaseService _databaseService = databaseService;
  final AuthService _authService = authService;
  final EncryptionService _encryptionService = encryptionService;
  
  // Timer for typing indicator
  Timer? _typingTimer;
  
  /// Send a text message
  /// This encrypts the message before saving to database
  /// 
  /// Parameters:
  /// - receiverId: The ID of the user receiving the message
  /// - messageText: The plain text message to send
  /// 
  /// Returns:
  /// - true if message sent successfully
  Future<bool> sendTextMessage(String receiverId, String messageText) async {
    try {
      // Validate input
      if (messageText.trim().isEmpty) {
        return false;
      }
      
      // Get sender ID (current user)
      final senderId = _authService.userId;
      if (senderId == null) {
        throw Exception('No user logged in');
      }
      
      // Encrypt the message
      final encryptedData = await _encryptionService.encrypt(messageText);
      
      // Create message object
      final message = Message.createTextMessage(
        senderId: senderId,
        receiverId: receiverId,
        content: encryptedData['encrypted']!,
        iv: encryptedData['iv'],
      );
      
      // Save to database
      await _databaseService.sendMessage(message);
      
      // Clear typing indicator after sending
      clearTypingIndicator(receiverId);
      
      return true;
    } catch (e) {
      print('Error sending text message: $e');
      return false;
    }
  }
  
  /// Send an image message
  /// 
  /// Parameters:
  /// - receiverId: The ID of the user receiving the message
  /// - imageUrl: URL of the uploaded image
  /// - metadata: Optional metadata (caption, thumbnail, etc.)
  /// 
  /// Returns:
  /// - true if message sent successfully
  Future<bool> sendImageMessage(
    String receiverId,
    String imageUrl, {
    Map<String, dynamic>? metadata,
  }) async {
    try {
      // Get sender ID
      final senderId = _authService.userId;
      if (senderId == null) {
        throw Exception('No user logged in');
      }
      
      // Encrypt the image URL (optional - you might want to keep URLs public)
      final encryptedData = await _encryptionService.encrypt(imageUrl);
      
      // Create message object
      final message = Message.createImageMessage(
        senderId: senderId,
        receiverId: receiverId,
        imageUrl: encryptedData['encrypted']!,
        iv: encryptedData['iv'],
        metadata: metadata,
      );
      
      // Save to database
      await _databaseService.sendMessage(message);
      
      return true;
    } catch (e) {
      print('Error sending image message: $e');
      return false;
    }
  }
  
  /// Get messages stream between current user and another user
  Stream<List<Message>> getMessages(String otherUserId) {
    final currentUserId = _authService.userId;
    if (currentUserId == null) {
      return Stream.value([]);
    }
    
    return _databaseService.getMessages(currentUserId, otherUserId);
  }
  
  /// Decrypt a message
  /// This decrypts the message content using the stored encryption key
  /// 
  /// Parameters:
  /// - message: The encrypted message to decrypt
  /// 
  /// Returns:
  /// - The decrypted plain text
  Future<String> decryptMessage(Message message) async {
    try {
      // If message is already decrypted or is a system message
      if (message.messageType == MessageType.system) {
        return message.content;
      }
      
      // Decrypt using IV from message
      if (message.iv != null && message.iv!.isNotEmpty) {
        return await _encryptionService.decrypt(message.content, message.iv!);
      } else {
        // Fallback for messages without IV
        return await _encryptionService.decryptSimple(message.content);
      }
    } catch (e) {
      print('Error decrypting message: $e');
      return message.content; // Return encrypted content on error
    }
  }
  
  /// Mark a message as read
  Future<void> markMessageAsRead(String messageId, String chatWithId) async {
    try {
      final currentUserId = _authService.userId;
      if (currentUserId == null) return;
      
      await _databaseService.markMessageAsRead(messageId, currentUserId, chatWithId);
    } catch (e) {
      print('Error marking message as read: $e');
    }
  }
  
  /// Mark all messages from a user as read
  Future<void> markAllMessagesAsRead(String chatWithId) async {
    try {
      final currentUserId = _authService.userId;
      if (currentUserId == null) return;
      
      await _databaseService.markAllMessagesAsRead(chatWithId, currentUserId);
    } catch (e) {
      print('Error marking all messages as read: $e');
    }
  }
  
  /// Delete a message
  Future<void> deleteMessage(String messageId, String chatWithId) async {
    try {
      final currentUserId = _authService.userId;
      if (currentUserId == null) return;
      
      await _databaseService.deleteMessage(messageId, currentUserId, chatWithId);
    } catch (e) {
      print('Error deleting message: $e');
      rethrow;
    }
  }
  
  /// Set typing indicator
  /// Automatically clears after 2 seconds of inactivity
  void setTypingIndicator(String chatWithId) {
    // Cancel existing timer
    _typingTimer?.cancel();
    
    // Set typing to true
    _databaseService.setTypingIndicator(_authService.userId!, chatWithId, true);
    
    // Auto-clear after 2 seconds
    _typingTimer = Timer(const Duration(seconds: 2), () {
      clearTypingIndicator(chatWithId);
    });
  }
  
  /// Clear typing indicator
  void clearTypingIndicator(String chatWithId) {
    _typingTimer?.cancel();
    _databaseService.setTypingIndicator(_authService.userId!, chatWithId, false);
  }
  
  /// Get typing indicator stream
  Stream<bool> getTypingIndicator(String chatWithId) {
    final currentUserId = _authService.userId;
    if (currentUserId == null) {
      return Stream.value(false);
    }
    
    return _databaseService.getTypingIndicator(currentUserId, chatWithId);
  }
  
  /// Get chat rooms for current user
  Stream<List<Map<String, dynamic>>> getChatRooms() {
    final currentUserId = _authService.userId;
    if (currentUserId == null) {
      return Stream.value([]);
    }
    
    return _databaseService.getChatRooms(currentUserId);
  }
  
  /// Dispose resources
  void dispose() {
    _typingTimer?.cancel();
  }
}

// Global instance for easy access
final chatService = ChatService();
