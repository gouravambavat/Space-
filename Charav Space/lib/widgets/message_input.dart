import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

/// MessageInput widget provides a text field and buttons for sending messages
/// Includes attachment button for images and send button with animation
class MessageInput extends StatefulWidget {
  final Function(String) onSendMessage;
  final Function(File)? onImageSelected;
  final bool isTyping;
  final VoidCallback? onTypingChanged;

  const MessageInput({
    super.key,
    required this.onSendMessage,
    this.onImageSelected,
    this.isTyping = false,
    this.onTypingChanged,
  });

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ImagePicker _picker = ImagePicker();
  
  bool _showSendButton = false;

  @override
  void initState() {
    super.initState();
    
    // Listen to text changes to show/hide send button
    _controller.addListener(() {
      setState(() {
        _showSendButton = _controller.text.trim().isNotEmpty;
      });
      
      // Notify parent about typing state
      if (_controller.text.isNotEmpty && !widget.isTyping) {
        widget.onTypingChanged?.call();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Attachment button
            _buildAttachButton(),
            
            const SizedBox(width: 8),
            
            // Text input field
            Expanded(
              child: _buildTextField(),
            ),
            
            const SizedBox(width: 8),
            
            // Send button or microphone
            _buildSendButton(),
          ],
        ),
      ),
    );
  }

  /// Build attachment button
  Widget _buildAttachButton() {
    return IconButton(
      onPressed: () => _showImageSourceDialog(),
      icon: const Icon(Icons.attach_file),
      color: Colors.grey[600],
      tooltip: 'Attach file',
    );
  }

  /// Build text input field
  Widget _buildTextField() {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      maxLines: null,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.send,
      decoration: InputDecoration(
        hintText: 'Type a message...',
        hintStyle: TextStyle(color: Colors.grey[500]),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
      ),
      onSubmitted: (_) => _handleSend(),
    );
  }

  /// Build send button
  Widget _buildSendButton() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      transitionBuilder: (child, animation) {
        return ScaleTransition(scale: animation, child: child);
      },
      child: _showSendButton
          ? IconButton(
              key: const ValueKey('send'),
              onPressed: _handleSend,
              icon: const Icon(Icons.send),
              color: Theme.of(context).primaryColor,
              tooltip: 'Send message',
            )
          : IconButton(
              key: const ValueKey('mic'),
              onPressed: () {
                // TODO: Implement voice note recording
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Voice notes coming soon!')),
                );
              },
              icon: const Icon(Icons.mic),
              color: Colors.grey[600],
              tooltip: 'Voice note',
            ),
    );
  }

  /// Show dialog to choose image source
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
        // Send image using parent callback
        widget.onImageSelected?.call(File(image.path));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  /// Handle send button tap
  void _handleSend() {
    final text = _controller.text.trim();
    
    if (text.isNotEmpty) {
      widget.onSendMessage(text);
      _controller.clear();
      _focusNode.unfocus();
    }
  }
}
