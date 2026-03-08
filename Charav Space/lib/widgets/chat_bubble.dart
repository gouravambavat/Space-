import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/message_model.dart';
import '../utils/constants.dart';

/// ChatBubble widget displays a single message in the chat
/// Shows different styles for sent and received messages
class ChatBubble extends StatelessWidget {
  final Message message;
  final bool isSender;
  final String decryptedContent;
  final VoidCallback? onLongPress;
  final Function(String)? onDeleteTap;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isSender,
    required this.decryptedContent,
    this.onLongPress,
    this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    // Skip rendering if message is deleted
    if (message.isDeleted) {
      return _buildDeletedMessage(context);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: InkWell(
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Align(
          alignment: isSender ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSender 
                  ? LightThemeColors.chatBubbleSent 
                  : LightThemeColors.chatBubbleReceived,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isSender ? 16 : 4),
                bottomRight: Radius.circular(isSender ? 4 : 16),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Message content
                _buildMessageContent(context),
                
                const SizedBox(height: 4),
                
                // Timestamp and read status
                _buildMetadata(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build message content based on type
  Widget _buildMessageContent(BuildContext context) {
    switch (message.messageType) {
      case MessageType.text:
        return _buildTextMessage(context);
      
      case MessageType.image:
        return _buildImageMessage(context);
      
      case MessageType.system:
        return _buildSystemMessage(context);
      
      default:
        return _buildTextMessage(context);
    }
  }

  /// Build text message
  Widget _buildTextMessage(BuildContext context) {
    return SelectableText(
      decryptedContent,
      style: TextStyle(
        color: isSender 
            ? LightThemeColors.chatTextSent 
            : LightThemeColors.chatTextReceived,
        fontSize: 15,
        height: 1.4,
      ),
    );
  }

  /// Build image message
  Widget _buildImageMessage(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: CachedNetworkImage(
        imageUrl: decryptedContent,
        width: 200,
        height: 200,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          width: 200,
          height: 200,
          color: Colors.grey[300],
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        ),
        errorWidget: (context, url, error) => Container(
          width: 200,
          height: 200,
          color: Colors.grey[300],
          child: const Icon(Icons.error),
        ),
      ),
    );
  }

  /// Build system message
  Widget _buildSystemMessage(BuildContext context) {
    return Text(
      decryptedContent,
      style: TextStyle(
        color: isSender 
            ? LightThemeColors.chatTextSent.withOpacity(0.7)
            : LightThemeColors.chatTextReceived.withOpacity(0.7),
        fontSize: 13,
        fontStyle: FontStyle.italic,
      ),
    );
  }

  /// Build metadata (timestamp and read status)
  Widget _buildMetadata(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Timestamp
        Text(
          message.getFormattedTime(),
          style: TextStyle(
            color: isSender 
                ? LightThemeColors.chatTextSent.withOpacity(0.7)
                : LightThemeColors.chatTextReceived.withOpacity(0.7),
            fontSize: 11,
          ),
        ),
        
        // Read receipt (only for sent messages)
        if (isSender) ...[
          const SizedBox(width: 4),
          Icon(
            message.isRead ? Icons.done_all : Icons.done,
            size: 14,
            color: message.isRead 
                ? Colors.blue 
                : LightThemeColors.chatTextSent.withOpacity(0.7),
          ),
        ],
        
        // Delete button (shown on long press)
        if (onDeleteTap != null) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => onDeleteTap!(message.id),
            child: Icon(
              Icons.delete_outline,
              size: 14,
              color: isSender 
                  ? LightThemeColors.chatTextSent.withOpacity(0.7)
                  : LightThemeColors.chatTextReceived.withOpacity(0.7),
            ),
          ),
        ],
      ],
    );
  }

  /// Build deleted message placeholder
  Widget _buildDeletedMessage(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Align(
        alignment: isSender ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.delete_outline,
                size: 14,
                color: Colors.grey[600],
              ),
              const SizedBox(width: 8),
              Text(
                'This message was deleted',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
