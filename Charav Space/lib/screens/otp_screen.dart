import 'package:flutter/material.dart';
import '../widgets/custom_button.dart';
import '../utils/helpers.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';

/// OTPScreen - Allows users to verify their phone number with OTP code
class OTPScreen extends StatefulWidget {
  final String phoneNumber;

  const OTPScreen({
    super.key,
    required this.phoneNumber,
  });

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final TextEditingController _otpController = TextEditingController();
  final List<TextEditingController> _controllers = List.generate(
    6,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  
  bool _isLoading = false;
  int _resendTimer = 30; // 30 seconds cooldown
  bool _canResend = false;
  
  // For Firebase Auth verification
  String? _verificationId;

  @override
  void initState() {
    super.initState();
    
    // Start resend timer
    _startResendTimer();
    
    // Send OTP on screen load
    _sendOTP();
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  /// Start countdown timer for resend OTP
  void _startResendTimer() {
    setState(() {
      _canResend = false;
      _resendTimer = 30;
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _resendTimer > 0) {
        setState(() {
          _resendTimer--;
        });
        _startResendTimer();
      } else if (mounted) {
        setState(() {
          _canResend = true;
        });
      }
    });
  }

  /// Send OTP to phone number
  Future<void> _sendOTP() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await authService.sendOTP(
        widget.phoneNumber,
        onCodeSent: (verificationId, resendToken) {
          setState(() {
            _verificationId = verificationId;
            _isLoading = false;
          });
          
          showSnackbar(context, 'OTP sent successfully!');
        },
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        showErrorSnackbar(context, 'Failed to send OTP. Please try again.');
      }
    }
  }

  /// Verify OTP code
  Future<void> _verifyOTP() async {
    // Combine all OTP digits
    final otpCode = _controllers.map((c) => c.text).join('');
    
    if (otpCode.length != 6) {
      showErrorSnackbar(context, 'Please enter complete OTP code');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Verify the OTP
      final user = await authService.verifyOTP(_verificationId!, otpCode);
      
      if (user != null && mounted) {
        setState(() {
          _isLoading = false;
        });
        
        // Navigate to home screen
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        
        if (mounted) {
          showErrorSnackbar(context, 'Invalid OTP code. Please try again.');
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        showErrorSnackbar(context, 'Verification failed. Please try again.');
      }
    }
  }

  /// Resend OTP code
  Future<void> _resendOTP() async {
    if (!_canResend) return;
    
    _startResendTimer();
    await _sendOTP();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Phone Number'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              
              // Title
              const Text(
                'Enter Verification Code',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 8),
              
              // Subtitle
              Text(
                'We\'ve sent a 6-digit code to ${widget.phoneNumber}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              
              const SizedBox(height: 40),
              
              // OTP Input Fields
              _buildOTPInputFields(),
              
              const SizedBox(height: 32),
              
              // Verify Button
              CustomButton(
                text: 'Verify',
                onPressed: _verifyOTP,
                isLoading: _isLoading,
                icon: Icons.check_circle,
              ),
              
              const SizedBox(height: 24),
              
              // Resend Code
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Didn\'t receive the code?',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_canResend)
                      GestureDetector(
                        onTap: _resendOTP,
                        child: const Text(
                          'Resend',
                          style: TextStyle(
                            color: Color(0xFF34C759),
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      )
                    else
                      Text(
                        'Resend in $_resendTimer s',
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build OTP input fields
  Widget _buildOTPInputFields() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(6, (index) {
        return SizedBox(
          width: 45,
          child: TextFormField(
            controller: _controllers[index],
            focusNode: _focusNodes[index],
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            maxLength: 1,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF34C759), width: 2),
              ),
            ),
            onChanged: (value) {
              if (value.isNotEmpty && index < 5) {
                _focusNodes[index + 1].requestFocus();
              } else if (value.isEmpty && index > 0) {
                _focusNodes[index - 1].requestFocus();
              }
              
              // Auto-verify when all 6 digits are entered
              final otpCode = _controllers.map((c) => c.text).join('');
              if (otpCode.length == 6) {
                _verifyOTP();
              }
            },
          ),
        );
      }),
    );
  }
}
