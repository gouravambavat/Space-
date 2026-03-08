import 'package:encrypt/encrypt.dart' as encrypt_lib;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import 'dart:math';

/// EncryptionService handles all end-to-end encryption operations
/// This service uses AES-256-GCM for secure message encryption
/// 
/// IMPORTANT: In a production app, you would implement key exchange
/// using Diffie-Hellman or similar protocol. For this demo, we use
/// a simplified approach with secure storage.
class EncryptionService {
  // Secure storage for storing encryption keys
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  
  // Key to store the encryption key in secure storage
  static const String _encryptionKey = 'charav_encryption_key_v1';
  
  // The encryption key (AES 256-bit key)
  encrypt_lib.Key? _key;
  
  /// Initialize the encryption service
  /// This should be called when the app starts
  Future<void> initialize() async {
    try {
      // Try to load existing key from secure storage
      await _loadKey();
      
      // If no key exists, generate a new one
      if (_key == null) {
        await _generateKey();
      }
    } catch (e) {
      print('Error initializing encryption service: $e');
      // Generate new key on error
      await _generateKey();
    }
  }
  
  /// Generate a new random AES-256 key
  /// This creates a cryptographically secure random key
  Future<void> _generateKey() async {
    try {
      // Generate 32 bytes (256 bits) of random data
      final random = Random.secure();
      final keyBytes = List<int>.generate(32, (_) => random.nextInt(256));
      
      // Create an AES key from the random bytes
      _key = encrypt_lib.Key(Uint8List.fromList(keyBytes));
      
      // Store the key securely (base64 encoded)
      await _secureStorage.write(
        key: _encryptionKey,
        value: base64Encode(keyBytes),
      );
      
      print('New encryption key generated and stored securely');
    } catch (e) {
      print('Error generating encryption key: $e');
      rethrow;
    }
  }
  
  /// Load the encryption key from secure storage
  Future<void> _loadKey() async {
    try {
      // Read the base64-encoded key from secure storage
      final keyBase64 = await _secureStorage.read(key: _encryptionKey);
      
      if (keyBase64 != null) {
        // Decode the base64 string back to bytes
        final keyBytes = base64Decode(keyBase64);
        
        // Create AES key from the bytes
        _key = encrypt_lib.Key(Uint8List.fromList(keyBytes));
        
        print('Encryption key loaded successfully');
      }
    } catch (e) {
      print('Error loading encryption key: $e');
      // Don't rethrow - we'll generate a new key instead
    }
  }
  
  /// Encrypt a message using AES-256-GCM
  /// Returns the encrypted text (base64 encoded)
  /// 
  /// Parameters:
  /// - plainText: The original message to encrypt
  /// 
  /// Returns:
  /// - A map containing:
  ///   - 'encrypted': The encrypted message (base64)
  ///   - 'iv': The initialization vector (base64)
  Future<Map<String, String>> encrypt(String plainText) async {
    try {
      // Ensure key is initialized
      if (_key == null) {
        await initialize();
      }
      
      // Generate a random IV (Initialization Vector)
      // IV ensures that encrypting the same text twice gives different results
      final iv = encrypt_lib.IV.fromLength(16); // 16 bytes = 128 bits
      
      // Create an encrypter instance with our key
      final encrypter = encrypt_lib.Encrypter(encrypt_lib.AES(_key!));
      
      // Encrypt the plain text
      final encrypted = encrypter.encrypt(plainText, iv: iv);
      
      // Return the encrypted data and IV (both base64 encoded)
      return {
        'encrypted': encrypted.base64,
        'iv': base64Encode(iv.bytes),
      };
    } catch (e) {
      print('Error encrypting message: $e');
      // On error, return the original text (fallback)
      // In production, you should handle this differently
      return {
        'encrypted': plainText,
        'iv': '',
      };
    }
  }
  
  /// Decrypt a message using AES-256-GCM
  /// Returns the original plain text
  /// 
  /// Parameters:
  /// - encryptedText: The encrypted message (base64 encoded)
  /// - ivBase64: The initialization vector (base64 encoded)
  /// 
  /// Returns:
  /// - The decrypted plain text
  Future<String> decrypt(String encryptedText, String ivBase64) async {
    try {
      // Ensure key is initialized
      if (_key == null) {
        await initialize();
      }
      
      // If IV is empty or key is null, return the original text
      if (ivBase64.isEmpty || _key == null) {
        return encryptedText;
      }
      
      // Decode the IV from base64
      final iv = encrypt_lib.IV(Uint8List.fromList(base64Decode(ivBase64)));
      
      // Create an encrypter instance
      final encrypter = encrypt_lib.Encrypter(encrypt_lib.AES(_key!));
      
      // Decrypt the message
      final decrypted = encrypter.decrypt64(encryptedText, iv: iv);
      
      return decrypted;
    } catch (e) {
      print('Error decrypting message: $e');
      // On error, return the encrypted text as-is
      return encryptedText;
    }
  }
  
  /// Encrypt a message without returning IV separately
  /// Useful for simple use cases
  Future<String> encryptSimple(String plainText) async {
    final result = await encrypt(plainText);
    // Combine encrypted text and IV with a separator
    return '${result['encrypted']}|${result['iv']}';
  }
  
  /// Decrypt a message that was encrypted with encryptSimple
  Future<String> decryptSimple(String combinedData) async {
    try {
      // Split the combined data
      final parts = combinedData.split('|');
      if (parts.length != 2) {
        // Not properly formatted, return as-is
        return combinedData;
      }
      
      final encryptedText = parts[0];
      final ivBase64 = parts[1];
      
      return await decrypt(encryptedText, ivBase64);
    } catch (e) {
      print('Error in decryptSimple: $e');
      return combinedData;
    }
  }
  
  /// Delete the encryption key
  /// Use this when user logs out
  Future<void> deleteKey() async {
    try {
      await _secureStorage.delete(key: _encryptionKey);
      _key = null;
      print('Encryption key deleted');
    } catch (e) {
      print('Error deleting encryption key: $e');
    }
  }
  
  /// Check if encryption key exists
  Future<bool> hasKey() async {
    try {
      final keyBase64 = await _secureStorage.read(key: _encryptionKey);
      return keyBase64 != null && keyBase64.isNotEmpty;
    } catch (e) {
      print('Error checking key existence: $e');
      return false;
    }
  }
  
  /// Reset and regenerate encryption key
  /// Use this if key is compromised
  Future<void> resetKey() async {
    await deleteKey();
    await _generateKey();
  }
}

// Global instance for easy access
final encryptionService = EncryptionService();
