import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../widgets/user_tile.dart';
import '../utils/helpers.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';

/// HomeScreen - Displays list of all chats for the current user
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = authService;
  final ChatService _chatService = chatService;
  
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _currentUserId = _authService.userId;
    
    // Set online status when app opens
    _authService.setOnlineStatus(true);
  }

  @override
  void dispose() {
    // Set offline status when leaving screen
    _authService.setOnlineStatus(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
        centerTitle: false,
        actions: [
          // Search button
          IconButton(
            onPressed: () {
              showSearch(context: context, delegate: ChatSearchDelegate());
            },
            icon: const Icon(Icons.search),
          ),
          
          // Profile button
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
            icon: const CircleAvatar(
              backgroundColor: Color(0xFF34C759),
              child: Icon(Icons.person, color: Colors.white),
            ),
          ),
        ],
      ),
      body: _buildChatList(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // TODO: Show new chat dialog
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('New chat feature coming soon!')),
          );
        },
        icon: const Icon(Icons.chat),
        label: const Text('New Chat'),
      ),
    );
  }

  /// Build chat list using StreamBuilder
  Widget _buildChatList() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _chatService.getChatRooms(),
      builder: (context, snapshot) {
        // Handle loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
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
                  'Error loading chats',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    setState(() {}); // Retry
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        
        // Handle empty state
        final chatRooms = snapshot.data ?? [];
        if (chatRooms.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  size: 80,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 24),
                Text(
                  'No chats yet',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Start a conversation!',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          );
        }
        
        // Build chat list
        return RefreshableChatList(
          chatRooms: chatRooms,
          currentUserId: _currentUserId,
        );
      },
    );
  }
}

/// Refreshable chat list widget with pull-to-refresh
class RefreshableChatList extends StatelessWidget {
  final List<Map<String, dynamic>> chatRooms;
  final String? currentUserId;

  const RefreshableChatList({
    super.key,
    required this.chatRooms,
    this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        // Trigger refresh by rebuilding the widget
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: chatRooms.length,
        itemBuilder: (context, index) {
          final chatRoom = chatRooms[index];
          return ChatRoomTile(
            chatRoom: chatRoom,
            currentUserId: currentUserId,
          );
        },
      ),
    );
  }
}

/// Individual chat room tile
class ChatRoomTile extends StatelessWidget {
  final Map<String, dynamic> chatRoom;
  final String? currentUserId;

  const ChatRoomTile({
    super.key,
    required this.chatRoom,
    this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    // Get other participant's ID
    final participants = chatRoom['participants'] as List<dynamic>;
    final otherUserId = participants.firstWhere(
      (id) => id != currentUserId,
      orElse: () => null,
    );

    if (otherUserId == null) {
      return const SizedBox.shrink();
    }

    return FutureBuilder(
      future: authService.getUserData(otherUserId),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data == null) {
          return const SizedBox.shrink();
        }

        final otherUser = snapshot.data!;
        final lastMessage = chatRoom['lastMessage'] ?? '';
        final lastMessageTime = (chatRoom['lastMessageTime'] as dynamic)?.toDate();
        
        return ListTile(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ChatScreen(
                  receiverId: otherUserId,
                  receiverName: otherUser.getDisplayName(),
                ),
              ),
            );
          },
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(
            radius: 28,
            backgroundColor: getColorFromString(otherUserId),
            backgroundImage: otherUser.photoURL != null
                ? NetworkImage(otherUser.photoURL!)
                : null,
            child: otherUser.photoURL == null
                ? Text(
                    otherUser.getInitials(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          title: Text(
            otherUser.getDisplayName(),
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Row(
            children: [
              Expanded(
                child: Text(
                  _decryptLastMessage(lastMessage),
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (lastMessageTime != null) ...[
                const SizedBox(width: 4),
                Text(
                  formatTimestamp(lastMessageTime),
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        );
      },
    );
  }

  /// Decrypt last message preview
  String _decryptLastMessage(String message) {
    // For demo purposes, just return the message
    // In production, decrypt using encryption service
    return message;
  }
}

/// Search delegate for searching chats
class ChatSearchDelegate extends SearchDelegate {
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        onPressed: () {
          query = '';
        },
        icon: const Icon(Icons.clear),
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () {
        close(context, null);
      },
      icon: const Icon(Icons.arrow_back),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return buildSuggestions(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return const Center(
        child: Text('Search for users...'),
      );
    }

    return FutureBuilder(
      future: databaseService.searchUsers(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Center(child: Text('Error searching users'));
        }

        final users = snapshot.data ?? [];

        if (users.isEmpty) {
          return const Center(
            child: Text('No users found'),
          );
        }

        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            return ListTile(
              onTap: () {
                close(context, null);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(
                      receiverId: user.id,
                      receiverName: user.getDisplayName(),
                    ),
                  ),
                );
              },
              leading: CircleAvatar(
                radius: 24,
                backgroundColor: getColorFromString(user.id),
                backgroundImage: user.photoURL != null
                    ? NetworkImage(user.photoURL!)
                    : null,
                child: user.photoURL == null
                    ? Text(
                        user.getInitials(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
              title: Text(user.getDisplayName()),
              subtitle: Text(user.phoneNumber),
            );
          },
        );
      },
    );
  }
}
