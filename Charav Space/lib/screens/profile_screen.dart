import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../widgets/custom_button.dart';
import '../utils/helpers.dart';
import 'splash_screen.dart';

/// ProfileScreen - Displays and allows editing user profile
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = authService;
  final ImagePicker _picker = ImagePicker();
  
  User? _currentUser;
  bool _isLoading = true;
  bool _isEditing = false;
  
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _statusController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  /// Load current user data from Firestore
  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = await _authService.getCurrentUserData();
      
      if (mounted) {
        setState(() {
          _currentUser = user;
          _isLoading = false;
          
          // Initialize controllers with current data
          _nameController.text = user?.displayName ?? '';
          _statusController.text = user?.status ?? '';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        showErrorSnackbar(context, 'Failed to load profile: $e');
      }
    }
  }

  /// Update user profile
  Future<void> _updateProfile() async {
    if (_nameController.text.trim().isEmpty) {
      showErrorSnackbar(context, 'Name cannot be empty');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.updateUserProfile(
        displayName: _nameController.text.trim(),
        status: _statusController.text.trim(),
      );

      if (mounted) {
        setState(() {
          _isLoading = false;
          _isEditing = false;
        });
        
        showSnackbar(context, 'Profile updated successfully!');
        _loadUserData(); // Reload data
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        showErrorSnackbar(context, 'Failed to update profile: $e');
      }
    }
  }

  /// Pick profile picture
  Future<void> _pickProfilePicture() async {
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
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (image != null) {
        // TODO: Upload image to Firebase Storage
        // For now, we'll just show a message
        showSnackbar(context, 'Image upload coming soon!');
      }
    } catch (e) {
      showErrorSnackbar(context, 'Error picking image: $e');
    }
  }

  /// Logout user
  Future<void> _logout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _authService.signOut();
              
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const SplashScreen()),
                  (route) => false,
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  /// Delete account
  Future<void> _deleteAccount() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure? This action cannot be undone and all your data will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _authService.deleteAccount();
              
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const SplashScreen()),
                  (route) => false,
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _currentUser == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        actions: [
          if (!_isEditing)
            IconButton(
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
              icon: const Icon(Icons.edit),
            )
          else ...[
            IconButton(
              onPressed: () {
                setState(() {
                  _isEditing = false;
                  _loadUserData();
                });
              },
              icon: const Icon(Icons.close),
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Profile Picture
            _buildProfilePicture(),
            
            const SizedBox(height: 32),
            
            // Editable fields or view mode
            if (_isEditing) ...[
              _buildEditableFields(),
            ] else ...[
              _buildViewMode(),
            ],
            
            const SizedBox(height: 32),
            
            // Save button (when editing)
            if (_isEditing)
              CustomButton(
                text: 'Save Changes',
                onPressed: _updateProfile,
                isLoading: _isLoading,
              ),
            
            const SizedBox(height: 24),
            
            // Account settings
            _buildAccountSettings(),
            
            const SizedBox(height: 24),
            
            // Logout button
            CustomButton(
              text: 'Logout',
              onPressed: _logout,
              isOutlined: true,
              backgroundColor: Colors.red,
              textColor: Colors.red,
            ),
            
            const SizedBox(height: 16),
            
            // Delete account button
            TextButton(
              onPressed: _deleteAccount,
              child: const Text(
                'Delete Account',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build profile picture section
  Widget _buildProfilePicture() {
    return Stack(
      children: [
        CircleAvatar(
          radius: 60,
          backgroundColor: getColorFromString(_currentUser?.id ?? ''),
          backgroundImage: _currentUser?.photoURL != null
              ? NetworkImage(_currentUser!.photoURL!)
              : null,
          child: _currentUser?.photoURL == null
              ? Text(
                  _currentUser?.getInitials() ?? '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : null,
        ),
        if (_isEditing)
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _pickProfilePicture,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: const Icon(
                  Icons.camera_alt,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Build editable fields
  Widget _buildEditableFields() {
    return Column(
      children: [
        // Display Name
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Display Name',
            prefixIcon: Icon(Icons.person),
          ),
          textCapitalization: TextCapitalization.words,
        ),
        
        const SizedBox(height: 16),
        
        // Status/About
        TextFormField(
          controller: _statusController,
          decoration: const InputDecoration(
            labelText: 'Status',
            prefixIcon: Icon(Icons.info_outline),
          ),
          maxLines: 3,
          maxLength: 100,
        ),
      ],
    );
  }

  /// Build view mode
  Widget _buildViewMode() {
    return Column(
      children: [
        // Display Name
        _buildInfoTile(
          icon: Icons.person,
          label: 'Display Name',
          value: _currentUser?.displayName ?? 'Not set',
        ),
        
        const Divider(height: 32),
        
        // Phone Number
        _buildInfoTile(
          icon: Icons.phone,
          label: 'Phone Number',
          value: _currentUser?.phoneNumber ?? 'Not set',
        ),
        
        const Divider(height: 32),
        
        // Status
        _buildInfoTile(
          icon: Icons.info_outline,
          label: 'Status',
          value: _currentUser?.status ?? 'Not set',
        ),
        
        const Divider(height: 32),
        
        // Member Since
        _buildInfoTile(
          icon: Icons.calendar_today,
          label: 'Member Since',
          value: _formatDate(_currentUser?.createdAt),
        ),
      ],
    );
  }

  /// Build info tile widget
  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Theme.of(context).primaryColor),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build account settings section
  Widget _buildAccountSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Account Settings',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 16),
        
        // Privacy settings (placeholder)
        ListTile(
          leading: const Icon(Icons.lock_outline),
          title: const Text('Privacy'),
          subtitle: const Text('Manage your privacy settings'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Privacy settings coming soon!')),
            );
          },
        ),
        
        // Notifications (placeholder)
        ListTile(
          leading: const Icon(Icons.notifications_outlined),
          title: const Text('Notifications'),
          subtitle: const Text('Manage notification preferences'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Notification settings coming soon!')),
            );
          },
        ),
        
        // Help & Support (placeholder)
        ListTile(
          leading: const Icon(Icons.help_outline),
          title: const Text('Help & Support'),
          subtitle: const Text('Get help and support'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Help center coming soon!')),
            );
          },
        ),
      ],
    );
  }

  /// Format date for display
  String _formatDate(DateTime? date) {
    if (date == null) return 'Not available';
    return '${date.day}/${date.month}/${date.year}';
  }
}
