import 'package:atidi_patient/screens/login_screen/password_screen.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:atidi_patient/utils/toast_utils.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';

class OtpScreen extends StatefulWidget {
  final String? fullName;
  final String email;
  final String? phoneNumber;
  final String? phoneCountryCode;
  final String? type;
  final bool isForgotPassword;

  const OtpScreen({
    super.key,
    this.fullName,
    required this.email,
    this.phoneNumber,
    this.phoneCountryCode,
    this.type,
    this.isForgotPassword = false,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _otpFocusNode = FocusNode();

  @override
  void dispose() {
    _otpController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  Future<void> _handleVerifyOtp(String otp) async {
    if (otp.length != 4) {
      warningToast(message: 'Please enter a valid 4-digit OTP');
      return;
    }

    try {
      if (widget.isForgotPassword) {
        // Forgot password flow - verify email and OTP
        final response = await loginCtrl.verifyEmailAndOtp(widget.email, otp);
        if (response?.success == true) {
          Get.offAll(
            () => PasswordScreen(email: widget.email, isForgotPassword: true),
          );
        } else {
          warningToast(
            message:
                response?.message ??
                'OTP verification failed. Please try again.',
          );
        }
      } else {
        // Regular signup flow
        final response = await signupCtrl.sendOtp(
          name: widget.fullName ?? "",
          email: widget.email,
          phoneNumber: widget.phoneNumber ?? "",
          phoneCountry: widget.phoneCountryCode ?? "",
          type: widget.type ?? "",
          otp: int.parse(otp),
        );

        if (response?.success == true) {
          splashCtrl.changeEmail(response?.email ?? "");
          splashCtrl.changeName(response?.fullName ?? "");
          Get.offAll(() => const PasswordScreen());
        } else {
          warningToast(
            message:
                response?.message ??
                'OTP verification failed. Please try again.',
          );
        }
      }
    } catch (e) {
      warningToast(message: 'An error occurred. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 60,
      height: 60,
      textStyle: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F6),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 8),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: AppColors.primary, width: 1),
    );

    final submittedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: AppColors.primary, width: 1),
    );

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Back button at top
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            // Centered content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Title
                    const Text(
                      'Enter OTP',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Instructional text
                    Text(
                      widget.isForgotPassword
                          ? "Enter the verification code we've sent to your email."
                          : widget.type == "email"
                          ? "Enter the verification code we've sent to your email."
                          : "Enter the verification code we've sent to your mobile.",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 48),
                    // OTP Input Fields using Pinput with gaps
                    Center(
                      child: Pinput(
                        length: 4,
                        controller: _otpController,
                        focusNode: _otpFocusNode,
                        defaultPinTheme: defaultPinTheme,
                        focusedPinTheme: focusedPinTheme,
                        submittedPinTheme: submittedPinTheme,
                        pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                        showCursor: true,
                        keyboardType: TextInputType.number,
                        hapticFeedbackType: HapticFeedbackType.lightImpact,
                        mainAxisAlignment: MainAxisAlignment.center,
                        onCompleted: (pin) {
                          _handleVerifyOtp(pin);
                        },
                      ),
                    ),
                    const SizedBox(height: 48),
                    // Verify button
                    Obx(() {
                      return SizedBox(
                        height: 48,
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            disabledBackgroundColor: AppColors.textSecondary,
                          ),
                          onPressed:
                              (widget.isForgotPassword
                                  ? loginCtrl.isLoading.value
                                  : signupCtrl.isLoading.value)
                              ? null
                              : () {
                                  if (_otpController.text.length == 4) {
                                    _handleVerifyOtp(_otpController.text);
                                  } else {
                                    warningToast(
                                      message: 'Please enter a valid OTP',
                                    );
                                  }
                                },
                          child:
                              (widget.isForgotPassword
                                  ? loginCtrl.isLoading.value
                                  : signupCtrl.isLoading.value)
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : const Text(
                                  'Verify',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      );
                    }),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
