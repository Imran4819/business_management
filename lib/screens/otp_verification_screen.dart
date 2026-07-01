import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/custom_button.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'dashboard_screen.dart';
import '../egg_farm/screens/egg_farm_main_screen.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String contactInfo;

  const OtpVerificationScreen({super.key, required this.contactInfo});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<TextEditingController> _otpControllers =
      List.generate(4, (index) => TextEditingController());
  final List<FocusNode> _focusNodes =
      List.generate(4, (index) => FocusNode());

  bool _isVerifying = false;
  bool _isResending = false;

  bool get _isEmail => widget.contactInfo.contains('@');

  Future<void> _verifyOTP() async {
    final otp = _otpControllers.map((c) => c.text).join();
    if (otp.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the complete 4-digit OTP')),
      );
      return;
    }

    setState(() => _isVerifying = true);

    try {
      final responseBody = await ApiService.verifyOtp(contact: widget.contactInfo, otp: otp);
      final payload = responseBody['data'] is Map<String, dynamic>
          ? responseBody['data'] as Map<String, dynamic>
          : responseBody;
      final user = payload['user'] ?? responseBody['user'];
      final name = user is Map ? user['name']?.toString() : null;
      final role = user is Map ? user['role']?.toString() : null;
      final userId = user is Map ? user['id']?.toString() : null;
      final tokenCandidates = <dynamic>[
        payload['token'],
        payload['accessToken'],
        payload['access_token'],
        payload['jwt'],
        payload['authToken'],
        responseBody['token'],
        responseBody['accessToken'],
        responseBody['access_token'],
        responseBody['jwt'],
        responseBody['authToken'],
        if (user is Map) ...[
          user['token'],
          user['accessToken'],
          user['access_token'],
          user['jwt'],
          user['authToken'],
        ],
      ];
      final token = tokenCandidates
          .map((value) => value?.toString())
          .firstWhere((value) => value != null && value.isNotEmpty, orElse: () => null);

      final clientId = user is Map
          ? (user['client_id'] ?? user['clientId'] ?? (user['client'] is Map ? user['client']['id'] : user['client']))?.toString()
          : null;

      await AuthService.login(
        widget.contactInfo,
        name: name,
        role: role,
        userId: userId,
        token: token,
        clientId: clientId,
      );

      if (!mounted) return;
      final destination = (role?.toString().toLowerCase() == 'worker') ? const EggFarmMainScreen() : const DashboardScreen();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => destination),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  Future<void> _resendOTP() async {
    setState(() => _isResending = true);
    try {
      await ApiService.generateOtp(contact: widget.contactInfo);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('OTP resent successfully!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _isEmail ? Icons.mark_email_read_outlined : Icons.phone_android,
                  size: 40,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Verify it\'s you',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1D26),
                ),
              ),
              const SizedBox(height: 8),
              RichText(
                text: TextSpan(
                  text: 'We\'ve sent a 4-digit OTP to ',
                  style: const TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
                  children: [
                    TextSpan(
                      text: widget.contactInfo,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  4,
                  (index) => SizedBox(
                    width: 65,
                    height: 65,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _otpControllers[index],
                        focusNode: _focusNodes[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: InputDecoration(
                          counterText: "",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: Color(0xFF2575FC),
                              width: 2,
                            ),
                          ),
                        ),
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        onChanged: (value) {
                          if (value.isNotEmpty) {
                            if (index < 3) {
                              _focusNodes[index + 1].requestFocus();
                            } else {
                              _focusNodes[index].unfocus();
                            }
                          } else {
                            if (index > 0) _focusNodes[index - 1].requestFocus();
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 48),
              _isVerifying
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF2575FC)))
                  : CustomButton(text: 'Verify', onPressed: _verifyOTP),
              const SizedBox(height: 32),
              Center(
                child: _isResending
                    ? const CircularProgressIndicator(color: Color(0xFF2575FC))
                    : TextButton(
                        onPressed: _resendOTP,
                        child: const Text(
                          'Resend OTP',
                          style: TextStyle(
                            color: Color(0xFF2575FC),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
