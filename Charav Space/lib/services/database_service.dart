import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/message_model.dart';
import '../utils/constants.dart';

/// DatabaseService handles all Firestore database operations
/// This service provides methods for CRUD operations on users and messages
class DatabaseService {
  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  /// Get reference to users collection
  CollectionReference get _usersCollection => 
      _firestore.collection(Collections.users);
  
  /// Get reference to messages collection
  CollectionReference get _messagesCollection => 
      _firestore.collection(Collections.messages);
  
  // ==================== USER OPERATIONS ====================
  
  /// Create or update user in database
  Future<void> createUser(User user) async {
    try {
      await _usersCollection.doc(user.id).set(user.toMap());
    } catch (e) {
      print('Error creating user: $e');
      rethrow;
    }
  }
  
  /// Update user data
  Future<void> updateUser(String userId, Map<String, dynamic> updates) async {
    try {
      await _usersCollection.doc(userId).update(updates);
    } catch (e) {
      print('Error updating user: $e');
      rethrow;
    }
  }
  
  /// Get user by ID
  Future<User?> getUserById(String userId) async {
    try {
      final doc = await _usersCollection.doc(userId).get();
      
      if (doc.exists) {
        return User.fromMap(doc.data()!, documentId: doc.id);
      }
      return null;
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }
  
  /// Get all users (for chat list)
  Future<List<User>> getAllUsers({String? excludeUserId}) async {
    try {
      QuerySnapshot query;
      
      if (excludeUserId != null) {
        query = await _usersCollection
            .where('id', isNotEqualTo: excludeUserId)
            .orderBy('displayName')
            .get();
      } else {
        query = await _usersCollection
            .orderBy('displayName')
            .get();
      }
      
      return query.docs
          .map((doc) => User.fromMap(doc.data() as Map<String, dynamic>, documentId: doc.id))
          .toList();
    } catch (e) {
      print('Error getting all users: $e');
      return [];
    }
  }
  
  /// Search users by phone number or display name
  Future<List<User>> searchUsers(String query) async {
    try {
      // Note: For production, consider using Algolia or similar for better search
      final snapshot = await _usersCollection.get();
      
      final lowercaseQuery = query.toLowerCase();
      
      return snapshot.docs
          .map((doc) => User.fromMap(doc.data() as Map<String, dynamic>, documentId: doc.id))
          .where((user) {
        final displayName = user.displayName?.toLowerCase() ?? '';
        final phoneNumber = user.phoneNumber.toLowerCase();
        return displayName.contains(lowercaseQuery) || 
               phoneNumber.contains(lowercaseQuery);
      }).toList();
    } catch (e) {
      print('Error searching users: $e');
      return [];
    }
  }
  
  // ==================== MESSAGE OPERATIONS ====================
  
  /// Send a message
  Future<void> sendMessage(Message message) async {
    try {
      // Create a unique chat room ID based on both user IDs
      final chatRoomId = _getChatRoomId(message.senderId, message.receiverId);
      
      // Add chat room metadata
      await _firestore.collection(Collections.chatRooms).doc(chatRoomId).set({
        'participants': [message.senderId, message.receiverId],
        'lastMessage': message.content,
        'lastMessageTime': message.timestamp,
        'lastMessageSenderId': message.senderId,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      
      // Save the message
      await _messagesCollection
          .doc(chatRoomId)
          .collection('messages')
          .doc(message.id)
          .set(message.toMap());
      
      // Update last message time in chat rooms for both users
      await _updateChatRoomLastMessage(message.senderId, message.receiverId, message);
      
    } catch (e) {
      print('Error sending message: $e');
      rethrow;
    }
  }
  
  /// Update chat room with last message info
  Future<void> _updateChatRoomLastMessage(
    String senderId,
    String receiverId,
    Message message,
  ) async {
    try {
      final chatRoomId = _getChatRoomId(senderId, receiverId);
      
      await _firestore.collection(Collections.chatRooms).doc(chatRoomId).update({
        'lastMessage': message.content,
        'lastMessageTime': message.timestamp,
        'lastMessageSenderId': senderId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating chat room: $e');
    }
  }
  
  /// Get messages between two users
  Stream<List<Message>> getMessages(String userId1, String userId2, {int limit = 50}) {
    try {
      final chatRoomId = _getChatRoomId(userId1, userId2);
      
      return _messagesCollection
          .doc(chatRoomId)
          .collection('messages')
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => Message.fromMap(doc.data() as Map<String, dynamic>, documentId: doc.id))
            .toList();
      });
    } catch (e) {
      print('Error getting messages stream: $e');
      return Stream.value([]);
    }
  }
  
  /// Mark message as read
  Future<void> markMessageAsRead(String messageId, String userId1, String userId2) async {
    try {
      final chatRoomId = _getChatRoomId(userId1, userId2);
      
      await _messagesCollection
          .doc(chatRoomId)
          .collection('messages')
          .doc(messageId)
          .update({'isRead': true});
    } catch (e) {
      print('Error marking message as read: $e');
    }
  }
  
  /// Mark all messages from a user as read
  Future<void> markAllMessagesAsRead(String senderId, String receiverId) async {
    try {
      final chatRoomId = _getChatRoomId(senderId, receiverId);
      
      final snapshot = await _messagesCollection
          .doc(chatRoomId)
          .collection('messages')
          .where('senderId', isEqualTo: senderId)
          .where('isRead', isEqualTo: false)
          .get();
      
      final batch = _firestore.batch();
      
      for (var doc in snapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      
      await batch.commit();
    } catch (e) {
      print('Error marking all messages as read: $e');
    }
  }
  
  /// Delete a message
  Future<void> deleteMessage(String messageId, String userId1, String userId2) async {
    try {
      final chatRoomId = _getChatRoomId(userId1, userId2);
      
      // Soft delete - mark as deleted instead of removing
      await _messagesCollection
          .doc(chatRoomId)
          .collection('messages')
          .doc(messageId)
          .update({
        'deletedAt': Timestamp.fromDate(DateTime.now()),
        'content': 'This message was deleted',
      });
    } catch (e) {
      print('Error deleting message: $e');
      rethrow;
    }
  }
  
  /// Permanently delete a message (hard delete)
  Future<void> permanentlyDeleteMessage(String messageId, String userId1, String userId2) async {
    try {
      final chatRoomId = _getChatRoomId(userId1, userId2);
      
      await _messagesCollection
          .doc(chatRoomId)
          .collection('messages')
          .doc(messageId)
          .delete();
    } catch (e) {
      print('Error permanently deleting message: $e');
      rethrow;
    }
  }
  
  /// Get chat rooms for a user
  Stream<List<Map<String, dynamic>>> getChatRooms(String userId) {
    try {
      return _firestore.collection(Collections.chatRooms)
          .where('participants', arrayContains: userId)
          .orderBy('updatedAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => {
                  'id': doc.id,
                  ...doc.data() as Map<String, dynamic>,
                })
            .toList();
      });
    } catch (e) {
      print('Error getting chat rooms: $e');
      return Stream.value([]);
    }
  }
  
  /// Helper method to generate consistent chat room ID
  /// This ensures that the same room ID is generated regardless of order
  String _getChatRoomId(String userId1, String userId2) {
    // Sort user IDs to ensure consistent room ID
    final ids = [userId1, userId2]..sort();
    return '${ids[0]}_${ids[1]}';
  }
  
  // ==================== TYPING INDICATOR ====================
  
  /// Set typing indicator
  Future<void> setTypingIndicator(String userId, String chatWithId, bool isTyping) async {
    try {
      final chatRoomId = _getChatRoomId(userId, chatWithId);
      
      await _firestore.collection(Collections.chatRooms).doc(chatRoomId).update({
        'typing.$userId': isTyping,
        'typingUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      print('Error setting typing indicator: $e');
    }
  }
  
  /// Get typing indicator stream
  Stream<bool> getTypingIndicator(String userId, String chatWithId) {
    try {
      final chatRoomId = _getChatRoomId(userId, chatWithId);
      
      return _firestore.collection(Collections.chatRooms)
          .doc(chatRoomId)
          .snapshots()
          .map((snapshot) {
        if (!snapshot.exists) return false;
        
        final data = snapshot.data() as Map<String, dynamic>;
        final typing = data['typing'] as Map<dynamic, dynamic>?;
        return typing?[userId] as bool? ?? false;
      });
    } catch (e) {
      print('Error getting typing indicator: $e');
      return Stream.value(false);
    }
  }
}

// Global instance for easy access
final databaseService = DatabaseService();
