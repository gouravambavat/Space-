import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

/// AuthService handles all authentication-related operations
/// including phone number verification and user session management
class AuthService {
  // Firebase Auth instance
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  /// Get the current authenticated user
  /// Returns null if no user is logged in
  User? get currentUser => _auth.currentUser;
  
  /// Get the current user's ID
  /// Returns null if no user is logged in
  String? get userId => currentUser?.uid;
  
  /// Check if user is authenticated
  bool get isAuthenticated => currentUser != null;
  
  /// Stream of auth state changes
  /// Use this to listen for login/logout events
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  
  /// Send OTP to phone number
  /// 
  /// Parameters:
  /// - phoneNumber: Complete phone number with country code (e.g., +1234567890)
  /// - context: BuildContext for showing verification UI (optional)
  /// 
  /// Returns:
  /// - true if OTP sent successfully
  /// - false otherwise
  Future<bool> sendOTP(String phoneNumber, {dynamic verificationId, dynamic onCodeSent}) async {
    try {
      // Verify phone number with Firebase
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        
        // Callback when verification code is sent
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-retrieve (some devices support this)
          print('Auto-retrieved verification code');
          await _auth.signInWithCredential(credential);
        },
        
        // Callback when verification fails
        verificationFailed: (FirebaseAuthException e) {
          print('Verification failed: ${e.message}');
          throw Exception('Failed to verify phone number: ${e.message}');
        },
        
        // Callback when code is sent
        codeSent: (String verificationId, int? resendToken) {
          print('Code sent to $phoneNumber');
          if (onCodeSent != null) {
            onCodeSent(verificationId, resendToken);
          }
        },
        
        // Callback when auto-retrieve times out
        codeAutoRetrievalTimeout: (String verificationId) {
          print('Auto-retrieval timeout');
        },
      );
      
      return true;
    } catch (e) {
      print('Error sending OTP: $e');
      return false;
    }
  }
  
  /// Verify OTP code and sign in
  /// 
  /// Parameters:
  /// - verificationId: The verification ID received in codeSent callback
  /// - smsCode: The OTP code entered by the user
  /// 
  /// Returns:
  /// - User object if successful
  /// - null otherwise
  Future<User?> verifyOTP(String verificationId, String smsCode) async {
    try {
      // Create credential from verification ID and SMS code
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      
      // Sign in with the credential
      final userCredential = await _auth.signInWithCredential(credential);
      
      // Create or update user in Firestore
      await _createOrUpdateUser(userCredential.user!);
      
      return userCredential.user;
    } catch (e) {
      print('Error verifying OTP: $e');
      return null;
    }
  }
  
  /// Create or update user in Firestore
  /// This ensures user data exists after authentication
  Future<void> _createOrUpdateUser(User firebaseUser) async {
    try {
      final userRef = _firestore.collection(Collections.users).doc(firebaseUser.uid);
      final userDoc = await userRef.get();
      
      if (!userDoc.exists) {
        // Create new user document
        final user = User(
          id: firebaseUser.uid,
          phoneNumber: firebaseUser.phoneNumber ?? '',
          displayName: firebaseUser.displayName,
          photoURL: firebaseUser.photoURL,
          createdAt: DateTime.now(),
          isOnline: true,
          status: Defaults.defaultStatus,
        );
        
        await userRef.set(user.toMap());
      } else {
        // Update existing user - set as online
        await userRef.update({
          'isOnline': true,
          'lastSeen': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error creating/updating user: $e');
    }
  }
  
  /// Update user profile in Firestore
  Future<void> updateUserProfile({
    String? displayName,
    String? photoURL,
    String? status,
  }) async {
    try {
      if (userId == null) {
        throw Exception('No user logged in');
      }
      
      final userRef = _firestore.collection(Collections.users).doc(userId);
      final updates = <String, dynamic>{};
      
      if (displayName != null) {
        updates['displayName'] = displayName;
      }
      if (photoURL != null) {
        updates['photoURL'] = photoURL;
      }
      if (status != null) {
        updates['status'] = status;
      }
      
      if (updates.isNotEmpty) {
        await userRef.update(updates);
      }
    } catch (e) {
      print('Error updating profile: $e');
      rethrow;
    }
  }
  
  /// Set user online status
  Future<void> setOnlineStatus(bool isOnline) async {
    try {
      if (userId == null) return;
      
      await _firestore.collection(Collections.users).doc(userId).update({
        'isOnline': isOnline,
        'lastSeen': isOnline 
            ? FieldValue.serverTimestamp() 
            : Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      print('Error setting online status: $e');
    }
  }
  
  /// Get user data from Firestore
  Future<User?> getUserData(String uid) async {
    try {
      final userDoc = await _firestore.collection(Collections.users).doc(uid).get();
      
      if (userDoc.exists) {
        return User.fromMap(userDoc.data()!, documentId: userDoc.id);
      }
      return null;
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }
  
  /// Get current user data
  Future<User?> getCurrentUserData() async {
    if (userId == null) return null;
    return getUserData(userId!);
  }
  
  /// Sign out
  /// Clears user session and sets offline status
  Future<void> signOut() async {
    try {
      // Set offline status before signing out
      await setOnlineStatus(false);
      
      // Clear encryption key
      // Note: In production, you might want to keep the key or use a different strategy
      
      // Sign out from Firebase
      await _auth.signOut();
      
      print('User signed out successfully');
    } catch (e) {
      print('Error signing out: $e');
    }
  }
  
  /// Delete account permanently
  /// WARNING: This action cannot be undone
  Future<void> deleteAccount() async {
    try {
      if (currentUser == null) {
        throw Exception('No user logged in');
      }
      
      // Delete user document from Firestore
      await _firestore.collection(Collections.users).doc(userId).delete();
      
      // Delete Firebase Auth account
      await currentUser!.delete();
      
      print('Account deleted successfully');
    } catch (e) {
      print('Error deleting account: $e');
      rethrow;
    }
  }
}

// Global instance for easy access
final authService = AuthService();
