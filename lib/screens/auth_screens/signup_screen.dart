import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/privacy_policy_screen.dart';
import 'package:atidi_patient/utils/terms&conditions.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:atidi_patient/utils/toast_utils.dart';
import 'package:atidi_patient/screens/login_screen/otp_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../../utils/assets.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    signupCtrl.clearAllFields();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      locationCtrl.fetchCurrentLocation();
    });
  }

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }
    if (value.trim().length < 2) {
      return 'Full name must be at least 2 characters';
    }
    return null;
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!signupCtrl.agreedToTerms.value) {
      warningToast(
        message: 'Please agree to Terms & Conditions and Privacy Policy',
      );
      return;
    }

    if (signupCtrl.selectedOtpType.value.isEmpty) {
      warningToast(message: 'Please select OTP type (Phone or Email)');
      return;
    }

    final fullName = fullNameController.text.trim();
    final email = emailController.text.trim();
    final phoneNumber = signupCtrl.phoneController.text.trim();
    final phoneCountryCode = signupCtrl.phoneNumberCountryCode.value;
    final type = signupCtrl.selectedOtpType.value;

    if (phoneNumber.isEmpty) {
      warningToast(message: 'Please enter a phone number');
      return;
    }

    if (phoneNumber.length < 7) {
      warningToast(message: 'Please enter a valid phone number');
      return;
    }

    try {
      final response = await signupCtrl.register(
        name: fullName,
        email: email,
        phoneNumber: phoneNumber,
        phoneCountry: phoneCountryCode,
        type: type,
      );

      if (response?.success == true) {
        try {
          Get.to(
            () => OtpScreen(
              fullName: fullName,
              email: email,
              phoneNumber: phoneNumber,
              phoneCountryCode: phoneCountryCode,
              type: type,
              isForgotPassword: false,
            ),
          );
        } catch (navError) {
          print('Navigation Error: $navError');
          warningToast(message: 'Failed to navigate to OTP screen');
        }
      } else {
        warningToast(
          message:
              response?.message ?? 'Registration failed. Please try again.',
        );
      }
    } catch (e) {
      print('Register Error in UI: $e');
      warningToast(message: 'An error occurred. Please try again.');
    }
  }

  void _handleSendOtpToPhone() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    signupCtrl.setOtpType("phone_number");
  }

  void _handleSendOtpToEmail() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    signupCtrl.setOtpType("email");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),

                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back),
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),

                Align(
                  alignment: Alignment.center,
                  child: Image.asset(
                    AppImages.logo,
                    width: 160,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 24),

                const Text(
                  'Welcome!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Start a better experience by logging into your account',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),

                TextFormField(
                  controller: fullNameController,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  validator: _validateFullName,
                  decoration: InputDecoration(
                    hintText: 'Full Name',
                    hintStyle: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                      fontWeight: FontWeight.normal,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF3C3CCF)),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.red),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.red, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: _validateEmail,
                  decoration: InputDecoration(
                    hintText: 'Email',
                    hintStyle: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                      fontWeight: FontWeight.normal,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF3C3CCF)),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.red),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.red, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                Obx(() {
                  return IntlPhoneField(
                    key: signupCtrl.phoneFieldKey.value,
                    flagsButtonMargin: const EdgeInsets.only(left: 8),
                    dropdownIconPosition: IconPosition.trailing,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    controller: signupCtrl.phoneController,
                    initialCountryCode: locationCtrl.initialCountryCode.value,
                    dropdownTextStyle: TextStyle(
                      color: AppColors.textSecondary,
                    ),
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColors.textSecondary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Phone Number',
                      hintStyle: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 15,
                        fontWeight: FontWeight.normal,
                      ),
                      isDense: true,
                      filled: true,
                      counterText: '',
                      fillColor: Colors.white,
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                      border: const OutlineInputBorder(
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          width: 1,
                          color: AppColors.primary,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          width: 2,
                          color: Colors.red,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Colors.red),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      disabledBorder: InputBorder.none,
                      labelStyle: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.number.trim().isEmpty) {
                        return 'Phone number is required';
                      }
                      if (value.number.length < 7) {
                        return 'Enter a valid phone number';
                      }
                      return null;
                    },
                    onCountryChanged: (value) {
                      signupCtrl.phoneNumberCountryCode.value =
                          "+${value.dialCode}";
                    },
                    onChanged: (phone) {},
                  );
                }),
                const SizedBox(height: 20),

                Obx(() {
                  final isPhoneSelected =
                      signupCtrl.selectedOtpType.value == "phone_number";
                  final isEmailSelected =
                      signupCtrl.selectedOtpType.value == "email";
                  final isIndia =
                      signupCtrl.phoneNumberCountryCode.value == "+91";

                  return Row(
                    children: [
                      if (isIndia) ...[
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isPhoneSelected
                                    ? const Color(0xFF3C3CCF)
                                    : const Color(0xFFB0B0E6),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: _handleSendOtpToPhone,
                              child: const Text(
                                'Send OTP to Phone',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isEmailSelected
                                  ? const Color(0xFFFF4F00)
                                  : const Color(0xFFFFB380),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: _handleSendOtpToEmail,
                            child: const Text(
                              'Send OTP to Email',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
                const SizedBox(height: 16),

                Obx(
                  () => InkWell(
                    onTap: () {
                      signupCtrl.agreedToTerms.toggle();
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: Checkbox(
                              value: signupCtrl.agreedToTerms.value,
                              onChanged: (value) {
                                signupCtrl.agreedToTerms.value = value ?? false;
                              },
                              activeColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text.rich(
                                TextSpan(
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                  children: [
                                    const TextSpan(text: 'I agree to the '),
                                    WidgetSpan(
                                      alignment: PlaceholderAlignment.baseline,
                                      baseline: TextBaseline.alphabetic,
                                      child: GestureDetector(
                                        onTap: () {
                                          Get.to(
                                            () => const TermsOfServiceScreen(),
                                          );
                                        },
                                        child: Text(
                                          'Terms & Conditions',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w600,
                                            decoration:
                                                TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const TextSpan(text: ' and '),
                                    WidgetSpan(
                                      alignment: PlaceholderAlignment.baseline,
                                      baseline: TextBaseline.alphabetic,
                                      child: GestureDetector(
                                        onTap: () {
                                          Get.to(
                                            () => const PrivacyPolicyScreen(),
                                          );
                                        },
                                        child: Text(
                                          'Privacy Policy',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w600,
                                            decoration:
                                                TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Obx(() {
                  return SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        disabledBackgroundColor: AppColors.textSecondary,
                      ),
                      onPressed: signupCtrl.isLoading.value
                          ? null
                          : _handleRegister,
                      child: signupCtrl.isLoading.value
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
                              'Register',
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
      ),
    );
  }
}
