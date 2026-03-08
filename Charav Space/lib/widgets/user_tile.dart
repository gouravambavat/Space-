import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

/// UserTile widget displays a user in the chat list
/// Shows avatar, name, last message, and online status
class UserTile extends StatelessWidget {
  final User user;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int? unreadCount;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const UserTile({
    super.key,
    required this.user,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      onLongPress: onLongPress,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: _buildAvatar(),
      title: _buildTitle(context),
      subtitle: _buildSubtitle(context),
      trailing: _buildTrailing(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  /// Build user avatar with online status indicator
  Widget _buildAvatar() {
    return Stack(
      children: [
        // Avatar circle
        CircleAvatar(
          radius: 28,
          backgroundColor: getColorFromString(user.id),
          backgroundImage: user.photoURL != null
              ? CachedNetworkImageProvider(user.photoURL!)
              : null,
          child: user.photoURL == null
              ? Text(
                  user.getInitials(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : null,
        ),
        
        // Online status indicator
        if (user.isOnline)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }

  /// Build user display name
  Widget _buildTitle(BuildContext context) {
    return Text(
      user.getDisplayName(),
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 16,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// Build last message preview and timestamp
  Widget _buildSubtitle(BuildContext context) {
    return Row(
      children: [
        // Last message text
        Expanded(
          child: Text(
            lastMessage ?? user.status ?? '',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        
        // Timestamp
        if (lastMessageTime != null) ...[
          const SizedBox(width: 4),
          Text(
            formatTimestamp(lastMessageTime!),
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  /// Build trailing widgets (unread count badge)
  Widget _buildTrailing(BuildContext context) {
    if (unreadCount != null && unreadCount! > 0) {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        constraints: const BoxConstraints(
          minWidth: 20,
          minHeight: 20,
        ),
        child: Center(
          child: Text(
            unreadCount! > 99 ? '99+' : unreadCount.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }
    
    return const SizedBox.shrink();
  }
}

/// ChatListTile - Similar to UserTile but for chat rooms
class ChatListTile extends StatelessWidget {
  final String chatId;
  final User otherUser;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int? unreadCount;
  final VoidCallback onTap;

  const ChatListTile({
    super.key,
    required this.chatId,
    required this.otherUser,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return UserTile(
      user: otherUser,
      lastMessage: lastMessage,
      lastMessageTime: lastMessageTime,
      unreadCount: unreadCount,
      onTap: onTap,
    );
  }
}
