import 'package:flutter/material.dart';
import 'dart:io';
import '../models/message_model.dart';
import '../services/chat_service.dart';
import '../services/auth_service.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/message_input.dart';
import '../utils/helpers.dart';
import 'package:image_picker/image_picker.dart';

/// ChatScreen - Main messaging interface for one-on-one chats
class ChatScreen extends StatefulWidget {
  final String receiverId;
  final String receiverName;

  const ChatScreen({
    super.key,
    required this.receiverId,
    required this.receiverName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatService _chatService = chatService;
  final AuthService _authService = authService;
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();
  
  bool _isTyping = false;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _currentUserId = _authService.userId;
    
    // Mark all messages as read when entering chat
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _chatService.markAllMessagesAsRead(widget.receiverId);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _chatService.clearTypingIndicator(widget.receiverId);
    super.dispose();
  }

  /// Handle sending text message
  Future<void> _handleSendMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _isTyping = false;
    });

    await _chatService.sendTextMessage(widget.receiverId, text);
    
    // Scroll to bottom after sending
    _scrollToBottom();
  }

  /// Handle sending image message
  Future<void> _handleSendImage(File imageFile) async {
    try {
      // Show loading indicator
      showLoadingDialog(context, message: 'Sending image...');

      // TODO: Upload image to Firebase Storage and get URL
      // For now, we'll use a placeholder
      final imageUrl = imageFile.path;
      
      await _chatService.sendImageMessage(
        widget.receiverId,
        imageUrl,
        metadata: {
          'fileName': imageFile.path.split('/').last,
          'fileSize': await imageFile.length(),
        },
      );

      if (mounted) {
        Navigator.of(context).pop(); // Hide loading dialog
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Hide loading dialog
        showErrorSnackbar(context, 'Failed to send image: $e');
      }
    }
  }

  /// Pick image from gallery or camera
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        _handleSendImage(File(image.path));
      }
    } catch (e) {
      showErrorSnackbar(context, 'Error picking image: $e');
    }
  }

  /// Show image source selection dialog
  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Delete a message
  void _handleDeleteMessage(String messageId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Message'),
        content: const Text('Are you sure you want to delete this message?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _chatService.deleteMessage(messageId, widget.receiverId);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  /// Scroll to bottom of chat
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // Messages list
          Expanded(
            child: _buildMessagesList(),
          ),
          
          // Typing indicator
          _buildTypingIndicator(),
          
          // Message input
          MessageInput(
            onSendMessage: _handleSendMessage,
            onImageSelected: _handleSendImage,
            isTyping: _isTyping,
            onTypingChanged: () {
              setState(() {
                _isTyping = true;
              });
              _chatService.setTypingIndicator(widget.receiverId);
            },
          ),
        ],
      ),
    );
  }

  /// Build app bar with user info
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back),
      ),
      title: Row(
        children: [
          // User avatar
          CircleAvatar(
            radius: 20,
            backgroundColor: getColorFromString(widget.receiverId),
            child: Text(
              widget.receiverName.substring(0, 1).toUpperCase(),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          
          // User name
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.receiverName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                StreamBuilder<bool>(
                  stream: _chatService.getTypingIndicator(widget.receiverId),
                  builder: (context, snapshot) {
                    final isOtherUserTyping = snapshot.data ?? false;
                    return Text(
                      isOtherUserTyping ? 'typing...' : 'Online',
                      style: TextStyle(
                        fontSize: 12,
                        color: isOtherUserTyping 
                            ? Theme.of(context).primaryColor 
                            : Colors.grey[600],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // Voice call button (placeholder)
        IconButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Voice calls coming soon!')),
            );
          },
          icon: const Icon(Icons.call),
        ),
        
        // Video call button (placeholder)
        IconButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Video calls coming soon!')),
            );
          },
          icon: const Icon(Icons.videocam),
        ),
        
        // More options
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'search') {
              // TODO: Search in chat
            } else if (value == 'profile') {
              // TODO: View profile
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'search',
              child: ListTile(
                leading: Icon(Icons.search),
                title: Text('Search in chat'),
              ),
            ),
            const PopupMenuItem(
              value: 'profile',
              child: ListTile(
                leading: Icon(Icons.person),
                title: Text('View profile'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build messages list using StreamBuilder
  Widget _buildMessagesList() {
    return StreamBuilder<List<Message>>(
      stream: _chatService.getMessages(widget.receiverId),
      builder: (context, snapshot) {
        // Handle loading state
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        
        // Handle error state
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  'Error loading messages',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }
        
        final messages = snapshot.data ?? [];
        
        // Handle empty state
        if (messages.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  size: 80,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No messages yet',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Say hi! 👋',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          );
        }
        
        // Build messages list
        return ListView.builder(
          controller: _scrollController,
          reverse: true,
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final message = messages[index];
            final isSender = message.senderId == _currentUserId;
            
            return FutureBuilder<String>(
              future: _chatService.decryptMessage(message),
              builder: (context, snapshot) {
                final decryptedContent = snapshot.data ?? message.content;
                
                return ChatBubble(
                  message: message,
                  isSender: isSender,
                  decryptedContent: decryptedContent,
                  onLongPress: () => _handleDeleteMessage(message.id),
                  onDeleteTap: (messageId) => _handleDeleteMessage(messageId),
                );
              },
            );
          },
        );
      },
    );
  }

  /// Build typing indicator
  Widget _buildTypingIndicator() {
    return StreamBuilder<bool>(
      stream: _chatService.getTypingIndicator(widget.receiverId),
      builder: (context, snapshot) {
        final isTyping = snapshot.data ?? false;
        
        if (!isTyping) {
          return const SizedBox.shrink();
        }
        
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTypingDot(0),
                    const SizedBox(width: 4),
                    _buildTypingDot(1),
                    const SizedBox(width: 4),
                    _buildTypingDot(2),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build animated typing dot
  Widget _buildTypingDot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + (index * 200)),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, -value * 4),
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Colors.grey,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}
