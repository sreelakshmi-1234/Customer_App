import 'dart:io';

import 'dart:async';

import 'package:atidi_patient/models/userData_model/userData_reponse.dart';
import 'package:atidi_patient/utils/country_code.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/toast_utils.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:atidi_patient/widgets/profile_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:pinput/pinput.dart';

class AddEditProfileScreen extends StatefulWidget {
  final UserData? userData;
  final bool isEditMode;

  const AddEditProfileScreen({
    super.key,
    this.userData,
    this.isEditMode = false,
  });

  @override
  State<AddEditProfileScreen> createState() => _AddEditProfileScreenState();
}

class _AddEditProfileScreenState extends State<AddEditProfileScreen> {
  late TextEditingController _fullNameController;
  late TextEditingController _dobController;
  late TextEditingController _phoneNumberController;
  late TextEditingController _alternatePhoneNumberController;
  late TextEditingController _emailController;
  late TextEditingController _occupationController;
  late TextEditingController _originCountryController;
  late TextEditingController _currentCountryController;
  late TextEditingController _permanentAddressController;
  late TextEditingController _currentAddressController;

  final RxString _selectedGender = ''.obs;
  final RxString _selectedBloodGroup = ''.obs;
  final RxInt _selectedNRI = (-1).obs;
  final RxString _selectedRelation = ''.obs;
  final RxString _phoneNumberWithCode = ''.obs;
  final RxString _phoneCountryCode = '+91'.obs;
  final RxString _alternatePhoneNumberWithCode = ''.obs;
  final RxString _alternatePhoneCountryCode = '+91'.obs;
  final RxString _selectedOriginCountry = ''.obs;
  final RxString _selectedCurrentCountry = ''.obs;
  final RxList<int> _selectedMedicalHistoryIds = <int>[].obs;
  final Rx<File?> _selectedProfileImage = Rx<File?>(null);
  final RxBool _profileRemovedAfterDelete = false.obs;
  final Rx<DateTime?> _selectedDate = Rx<DateTime?>(null);
  final RxBool _isGenderExpanded = false.obs;
  final RxBool _isRelationExpanded = false.obs;
  final RxBool _isBloodGroupExpanded = false.obs;
  final ImagePicker _imagePicker = ImagePicker();
  final RxBool _isEmailVerified = false.obs;
  final RxBool _isPhoneVerified = false.obs;
  final RxBool _isVerifyingEmail = false.obs;
  final RxBool _isVerifyingPhone = false.obs;
  final RxString _fieldBeingVerified = ''.obs;
  final RxString _emailError = ''.obs;
  final RxString _phoneError = ''.obs;
  Timer? _emailVerifyTimer;
  Timer? _phoneVerifyTimer;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadMedicalHistory();
    if (locationCtrl.userCountryLocation == null &&
        locationCtrl.userISOCountryCode == null) {
      locationCtrl.fetchCurrentLocation();
    }
    if (widget.isEditMode && !_isEditingCurrentUser()) {
      _isEmailVerified.value = false;
      _isPhoneVerified.value = false;
      _emailError.value = '';
      _phoneError.value = '';
      _isVerifyingEmail.value = false;
      _isVerifyingPhone.value = false;
    }
  }

  void _loadMedicalHistory() {
    if (homeCtrl.medicalList.value == null) {
      homeCtrl.getMedicalList();
    }
  }

  bool _isEditingCurrentUser() {
    if (!widget.isEditMode || widget.userData == null) return false;
    final widgetUserId = widget.userData?.id;
    if (widgetUserId == null) return false;
    final relation = widget.userData?.relation?.toLowerCase();
    if (relation == 'self') {
      return true;
    }
    if (relation != null && relation != 'self') {
      return false;
    }
    final primaryId = splashCtrl.primaryUserId;
    if (primaryId != null && primaryId == widgetUserId) {
      return true;
    }
    final currentUserData = profileCtrl.userData.value;
    if (currentUserData != null && currentUserData.id == widgetUserId) {
      if (primaryId != null && primaryId != widgetUserId) {
        return false;
      }
      final currentRelation = currentUserData.relation?.toLowerCase();
      if (currentRelation == 'self') {
        return true;
      }
      if (currentRelation != null && currentRelation != 'self') {
        return false;
      }
      return true;
    }
    if (primaryId != null && primaryId != widgetUserId) {
      return false;
    }
    return false;
  }

  void _initializeControllers() {
    final userData = widget.userData;
    final isEdit = widget.isEditMode && userData != null;

    _fullNameController = TextEditingController(
      text: isEdit ? userData.fullName : null,
    );

    if (isEdit && userData.dob != null) {
      final parsedDate = _parseDOBToDateTime(userData.dob!);
      _selectedDate.value = parsedDate;

      final dobText = parsedDate != null
          ? _formatDateForDisplay(parsedDate)
          : _formatDOBForInput(userData.dob!);
      _dobController = TextEditingController(text: dobText);
    } else {
      _dobController = TextEditingController();
    }
    _phoneNumberController = TextEditingController();
    _alternatePhoneNumberController = TextEditingController();

    if (isEdit) {
      if (userData.phoneNumber != null && userData.phoneNumber!.isNotEmpty) {
        _phoneNumberWithCode.value = userData.phoneNumber!;
        final phoneWithoutCode = getPhoneNumberWithoutCountryCode(
          userData.phoneNumber!,
        );
        _phoneNumberController.text = phoneWithoutCode;
      }
      if (userData.alternatePhoneNumber != null &&
          userData.alternatePhoneNumber!.isNotEmpty) {
        _alternatePhoneNumberWithCode.value = userData.alternatePhoneNumber!;
        final altPhoneWithoutCode = getPhoneNumberWithoutCountryCode(
          userData.alternatePhoneNumber!,
        );
        _alternatePhoneNumberController.text = altPhoneWithoutCode;
        final altPhoneWithCode = userData.alternatePhoneNumber!;
        if (altPhoneWithCode.startsWith('+')) {
          final commonCodes = [
            '+971',
            '+880',
            '+966',
            '+234',
            '+358',
            '+351',
            '+972',
            '+353',
            '+91',
            '+92',
            '+86',
            '+81',
            '+82',
            '+65',
            '+60',
            '+66',
            '+84',
            '+62',
            '+63',
            '+49',
            '+33',
            '+39',
            '+34',
            '+27',
            '+20',
            '+90',
            '+55',
            '+52',
            '+44',
            '+61',
            '+64',
            '+48',
            '+30',
            '+54',
            '+56',
            '+57',
            '+51',
            '+58',
            '+1',
            '+7',
            '+31',
            '+32',
            '+41',
            '+43',
            '+46',
            '+47',
            '+45',
          ];
          for (var code in commonCodes) {
            if (altPhoneWithCode.startsWith(code)) {
              _alternatePhoneCountryCode.value = code;
              break;
            }
          }
          if (_alternatePhoneCountryCode.value.isEmpty) {
            _alternatePhoneCountryCode.value = '+91';
          }
        }
      }
    }
    _emailController = TextEditingController(
      text: isEdit ? userData.email : null,
    );
    _occupationController = TextEditingController(
      text: isEdit ? userData.occupation : null,
    );
    _originCountryController = TextEditingController(
      text: isEdit ? userData.originCountry : null,
    );
    _currentCountryController = TextEditingController(
      text: isEdit ? userData.country : null,
    );
    _permanentAddressController = TextEditingController(
      text: isEdit ? userData.permanentAddress : null,
    );
    _currentAddressController = TextEditingController(
      text: isEdit ? userData.address : null,
    );

    if (isEdit) {
      _selectedGender.value = userData.gender ?? '';
      _selectedBloodGroup.value = userData.bloodGroup ?? '';
      _selectedOriginCountry.value = userData.originCountry ?? '';
      _selectedCurrentCountry.value = userData.country ?? '';
      _selectedNRI.value = userData.isNri ?? 0;

      if (userData.medicalHistory != null) {
        _selectedMedicalHistoryIds.value = userData.medicalHistory!
            .map((mh) => mh.id)
            .where((id) => id != null)
            .cast<int>()
            .toList();
      }
    }
  }

  String _formatDOBForInput(String dob) {
    final parts = dob.split('-');
    if (parts.length == 2) {
      return '${parts[1]}/${parts[0]}';
    }
    return dob;
  }

  DateTime? _parseDOBToDateTime(String dob) {
    final parts = dob.split('-');
    if (parts.length >= 2) {
      final year = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final day = parts.length == 3 ? int.tryParse(parts[2]) : 1;
      if (year != null && month != null && day != null) {
        return DateTime(year, month, day);
      }
    }
    return null;
  }

  String _formatDateForDisplay(DateTime? date) {
    if (date == null) return '';

    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    final year = date.year.toString().padLeft(4, '0');
    return '$day/$month/$year';
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime firstDate = DateTime(1900, 1, 1);
    final DateTime lastDate = DateTime(now.year, now.month, now.day);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.value ?? DateTime(now.year - 20, 1, 1),
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      _selectedDate.value = picked;

      _dobController.text = _formatDateForDisplay(picked);
      if (widget.isEditMode && _isEditingCurrentUser()) {
        _emailError.value = '';
        _phoneError.value = '';
      }
    }
  }

  @override
  void dispose() {
    _emailVerifyTimer?.cancel();
    _phoneVerifyTimer?.cancel();
    _fullNameController.dispose();
    _dobController.dispose();
    _phoneNumberController.dispose();
    _alternatePhoneNumberController.dispose();
    _emailController.dispose();
    _occupationController.dispose();
    _originCountryController.dispose();
    _currentCountryController.dispose();
    _permanentAddressController.dispose();
    _currentAddressController.dispose();
    super.dispose();
  }

  String _convertDOBToAPIFormat(String? dobInput, {bool isFullDate = false}) {
    if (_selectedDate.value != null) {
      final date = _selectedDate.value!;
      if (isFullDate) {
        final year = date.year.toString();
        final month = date.month.toString().padLeft(2, '0');
        final day = date.day.toString().padLeft(2, '0');
        return '$year-$month-$day';
      } else {
        final year = date.year.toString();
        final month = date.month.toString().padLeft(2, '0');
        return '$year-$month';
      }
    }

    if (dobInput == null || dobInput.isEmpty) return '';

    final yyyyMmDdPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (yyyyMmDdPattern.hasMatch(dobInput)) {
      return dobInput;
    }

    final yyyyMmPattern = RegExp(r'^\d{4}-\d{2}$');
    if (yyyyMmPattern.hasMatch(dobInput)) {
      if (isFullDate) {
        return '$dobInput-01';
      } else {
        return dobInput;
      }
    }

    final ddmmyyyyParts = dobInput.split('/');
    if (ddmmyyyyParts.length == 3) {
      final day = ddmmyyyyParts[0].padLeft(2, '0');
      final month = ddmmyyyyParts[1].padLeft(2, '0');
      final year = ddmmyyyyParts[2];
      final fullYear = year.length == 2 ? '20$year' : year;
      if (isFullDate) {
        return '$fullYear-$month-$day';
      } else {
        return '$fullYear-$month';
      }
    }

    final parts = dobInput.split('/');
    if (parts.length == 2) {
      final month = parts[0].padLeft(2, '0');
      final year = parts[1];

      final fullYear = year.length == 2 ? '20$year' : year;
      if (isFullDate) {
        return '$fullYear-$month-01';
      } else {
        return '$fullYear-$month';
      }
    }
    return dobInput;
  }

  Future<void> _handleSave() async {
    if (_fullNameController.text.trim().isEmpty) {
      warningToast(message: 'Please enter full name');
      return;
    }

    if (_selectedDate.value == null && _dobController.text.trim().isEmpty) {
      warningToast(message: 'Please select date of birth');
      return;
    }

    if (_selectedGender.value.isEmpty) {
      warningToast(message: 'Please select gender');
      return;
    }

    final phoneNumber = _phoneNumberController.text.trim();
    if (phoneNumber.isEmpty) {
      warningToast(message: 'Please enter phone number');
      return;
    }

    final phoneDigits = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    if (phoneDigits.length != 10) {
      warningToast(message: 'Phone number must be 10 digits');
      return;
    }

    if (_emailController.text.trim().isEmpty) {
      warningToast(message: 'Please enter email');
      return;
    }

    // if (_originCountryController.text.trim().isEmpty) {
    //   warningToast(message: 'Please enter origin country');
    //   return;
    // }

    // if (_currentCountryController.text.trim().isEmpty) {
    //   warningToast(message: 'Please enter current country');
    //   return;
    // }

    if (!widget.isEditMode && _selectedRelation.value.isEmpty) {
      warningToast(message: 'Please select relation');
      return;
    }

    if (!widget.isEditMode && _selectedNRI.value == -1) {
      warningToast(message: 'Please select NRI status');
      return;
    }
    if (widget.isEditMode && _isEditingCurrentUser()) {
      if (_emailError.value.isNotEmpty) {
        warningToast(
          message: 'Please fix email errors before updating profile',
        );
        return;
      }
      if (_phoneError.value.isNotEmpty) {
        warningToast(
          message: 'Please fix phone number errors before updating profile',
        );
        return;
      }
    }

    try {
      loaderController.showLoader();
      dynamic response;

      final formattedPhoneNumber = _phoneNumberController.text.trim();

      final formattedAlternatePhoneNumber =
          _alternatePhoneNumberController.text.trim().isEmpty
          ? null
          : _alternatePhoneNumberController.text.trim();

      if (widget.isEditMode) {
        response = await profileCtrl.saveOrUpdateProfile(
          fullName: _fullNameController.text.trim(),
          dob: _convertDOBToAPIFormat(
            _dobController.text.trim(),
            isFullDate: true,
          ),
          gender: _selectedGender.value,
          phoneNumber: formattedPhoneNumber,
          phoneCountryCode: _phoneCountryCode.value.isNotEmpty
              ? _phoneCountryCode.value
              : null,
          alternatePhoneNumber: formattedAlternatePhoneNumber,
          alternatePhoneCountryCode:
              formattedAlternatePhoneNumber != null &&
                  _alternatePhoneCountryCode.value.isNotEmpty
              ? _alternatePhoneCountryCode.value
              : null,
          email: _emailController.text.trim(),
          bloodGroup: _selectedBloodGroup.value.isEmpty
              ? null
              : _selectedBloodGroup.value,
          occupation: _occupationController.text.trim().isEmpty
              ? null
              : _occupationController.text.trim(),
          originCountry: _originCountryController.text.trim(),
          country: _currentCountryController.text.trim(),
          permanentAddress: _permanentAddressController.text.trim().isEmpty
              ? null
              : _permanentAddressController.text.trim(),
          address: _currentAddressController.text.trim().isEmpty
              ? null
              : _currentAddressController.text.trim(),
          isNri: _selectedNRI.value == -1 ? 0 : _selectedNRI.value,
          medicalHistoryIds: _selectedMedicalHistoryIds.toList(),
          profilePhotoPath: _selectedProfileImage.value?.path,
        );
      } else {
        response = await profileCtrl.addProfile(
          fullName: _fullNameController.text.trim(),
          dob: _convertDOBToAPIFormat(
            _dobController.text.trim(),
            isFullDate: true,
          ),
          gender: _selectedGender.value,
          phoneNumber: formattedPhoneNumber,
          phoneCountryCode: _phoneCountryCode.value.isNotEmpty
              ? _phoneCountryCode.value
              : null,
          relation: _selectedRelation.value,
          alternatePhoneNumber: formattedAlternatePhoneNumber,
          alternatePhoneCountryCode:
              formattedAlternatePhoneNumber != null &&
                  _alternatePhoneCountryCode.value.isNotEmpty
              ? _alternatePhoneCountryCode.value
              : null,
          email: _emailController.text.trim(),
          bloodGroup: _selectedBloodGroup.value.isEmpty
              ? null
              : _selectedBloodGroup.value,
          occupation: _occupationController.text.trim().isEmpty
              ? null
              : _occupationController.text.trim(),
          originCountry: _originCountryController.text.trim(),
          country: _currentCountryController.text.trim(),
          permanentAddress: _permanentAddressController.text.trim().isEmpty
              ? null
              : _permanentAddressController.text.trim(),
          currentAddress: _currentAddressController.text.trim().isEmpty
              ? null
              : _currentAddressController.text.trim(),
          isNri: _selectedNRI.value == -1 ? 0 : _selectedNRI.value,
          profilePhotoPath: _selectedProfileImage.value?.path,
        );
      }

      loaderController.hideLoader();

      await profileCtrl.getUserData();
      homeCtrl.getMedicalList();
      await profileCtrl.getRelationData();
      successToast(
        message: widget.isEditMode
            ? '${response?.message}'
            : response?.message ?? 'Profile saved successfully',
      );
      Get.back();
    } catch (e) {
      loaderController.hideLoader();
      warningToast(message: 'An error occurred: $e');
    }
  }

  Future<void> _pickProfileImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (image != null) {
        _selectedProfileImage.value = File(image.path);
      }
    } catch (e) {
      warningToast(message: 'Failed to pick image: $e');
    }
  }

  void _onEmailChanged(String value) {
    if (!widget.isEditMode || !_isEditingCurrentUser()) {
      return;
    }
    _isEmailVerified.value = false;
    _emailError.value = '';
    _emailVerifyTimer?.cancel();
    if (value.trim().isEmpty) {
      return;
    }
    _emailVerifyTimer = Timer(const Duration(milliseconds: 1500), () {
      final currentValue = _emailController.text.trim();
      if (mounted &&
          value.trim() == currentValue &&
          widget.isEditMode &&
          _isEditingCurrentUser()) {
        _verifyField('email', value);
      }
    });
  }

  void _onPhoneChanged(String value) {
    if (!widget.isEditMode || !_isEditingCurrentUser()) {
      return;
    }
    _isPhoneVerified.value = false;
    _phoneError.value = '';
    _phoneVerifyTimer?.cancel();
    if (value.trim().isEmpty) {
      return;
    }

    final phoneNumber = value.trim().replaceAll(RegExp(r'[^\d]'), '');
    if (phoneNumber.length != 10) {
      if (phoneNumber.length < 10) {
        return;
      }
      _phoneError.value = 'Phone number must be exactly 10 digits';
      return;
    }
    _phoneVerifyTimer = Timer(const Duration(milliseconds: 1500), () {
      final currentPhone = _phoneNumberController.text.trim().replaceAll(
        RegExp(r'[^\d]'),
        '',
      );
      if (mounted &&
          phoneNumber == currentPhone &&
          currentPhone.length == 10 &&
          widget.isEditMode &&
          _isEditingCurrentUser()) {
        _verifyField('phone_number', phoneNumber);
      }
    });
  }

  Future<void> _verifyField(String type, String value) async {
    if (!widget.isEditMode || !_isEditingCurrentUser()) {
      return;
    }
    if (!mounted) {
      return;
    }

    if (value.trim().isEmpty) {
      return;
    }

    if (type == 'phone_number') {
      final phoneNumber = value.trim().replaceAll(RegExp(r'[^\d]'), '');
      if (phoneNumber.length != 10) {
        if (type == 'phone_number') {
          _isVerifyingPhone.value = false;
          _isPhoneVerified.value = false;
          _phoneError.value = 'Phone number must be exactly 10 digits';
        }
        return;
      }
    }
    final token = splashCtrl.token;
    if (token.isEmpty || token == "null") {
      if (type == 'email') {
        _isVerifyingEmail.value = false;
        _isEmailVerified.value = false;
        _emailError.value =
            'Please wait, authentication is being initialized...';
      } else {
        _isVerifyingPhone.value = false;
        _isPhoneVerified.value = false;
        _phoneError.value =
            'Please wait, authentication is being initialized...';
      }
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted &&
            splashCtrl.token.isNotEmpty &&
            splashCtrl.token != "null") {
          _verifyField(type, value);
        }
      });
      return;
    }
    try {
      if (type == 'email') {
        _isVerifyingEmail.value = true;
        _emailError.value = '';
      } else {
        _isVerifyingPhone.value = true;
        _phoneError.value = '';
      }
      final valueToVerify = type == 'phone_number'
          ? value.trim().replaceAll(RegExp(r'[^\d]'), '')
          : value.trim();

      if (!mounted) {
        return;
      }
      final response = await profileCtrl.verify(
        type,
        valueToVerify,
        phoneCountryCode: type == 'phone_number'
            ? _phoneCountryCode.value
            : null,
      );
      if (!mounted) {
        return;
      }
      final successValue = response["success"];
      final isValid =
          successValue == true ||
          successValue.toString().toLowerCase() == "true";
      // final errorMessage = response["message"] ?? "";
      if (type == 'email') {
        _isVerifyingEmail.value = false;
      } else {
        _isVerifyingPhone.value = false;
      }

      if (isValid) {
        if (type == 'email') {
          _isEmailVerified.value = true;
          _emailError.value = '';
        } else {
          _isPhoneVerified.value = true;
          _phoneError.value = '';
        }
      } else {
        if (type == 'email') {
          _isEmailVerified.value = false;
          _emailError.value = '';
        } else {
          _isPhoneVerified.value = false;
          _phoneError.value = '';
        }
      }
    } catch (e, stackTrace) {
      print('Verification exception for $stackTrace: $e');
      if (!mounted) return;

      if (type == 'email') {
        _isVerifyingEmail.value = false;
        _isEmailVerified.value = false;
        _emailError.value = 'Verification failed. Please try again.';
      } else {
        _isVerifyingPhone.value = false;
        _isPhoneVerified.value = false;
        _phoneError.value = 'Verification failed. Please try again.';
      }
    }
  }

  Future<void> _handleUpdate(String type, String value) async {
    if (!widget.isEditMode || !_isEditingCurrentUser()) {
      warningToast(message: 'You can only update your own profile');
      return;
    }
    if (value.trim().isEmpty) {
      warningToast(
        message: type == 'email'
            ? 'Please enter email'
            : 'Please enter phone number',
      );
      return;
    }
    final isVerified = type == 'email'
        ? _isEmailVerified.value
        : _isPhoneVerified.value;
    final hasError = type == 'email'
        ? _emailError.value.isNotEmpty
        : _phoneError.value.isNotEmpty;

    if (!isVerified || hasError) {
      warningToast(
        message:
            'Please verify ${type == 'email' ? 'email' : 'phone number'} first',
      );
      return;
    }
    try {
      loaderController.showLoader();
      _fieldBeingVerified.value = type;

      final otpSent = type == 'email'
          ? await profileCtrl.sendOTPToUpdate(email: value.trim(), phone: null)
          : await profileCtrl.sendOTPToUpdate(email: null, phone: value.trim());

      loaderController.hideLoader();
      if (otpSent) {
        _showOTPDialog(type, value.trim());
      } else {
        warningToast(message: 'Failed to send OTP. Please try again.');
      }
    } catch (e) {
      loaderController.hideLoader();
      warningToast(message: 'Failed to send OTP. Please try again.');
    }
  }

  void _showOTPDialog(String type, String value) {
    final TextEditingController otpController = TextEditingController();
    final FocusNode otpFocusNode = FocusNode();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final defaultPinTheme = PinTheme(
          width: 60,
          height: 60,
          textStyle: AppTextStyles.roboto.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE0E0E0)),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 4),
        );

        final focusedPinTheme = defaultPinTheme.copyDecorationWith(
          border: Border.all(color: AppColors.primary, width: 1),
        );

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              title: const Text('Enter OTP'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Enter the verification code sent to your ${type == 'email' ? 'email' : 'phone number'}',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Pinput(
                    length: 4,
                    controller: otpController,
                    focusNode: otpFocusNode,
                    defaultPinTheme: defaultPinTheme,
                    focusedPinTheme: focusedPinTheme,
                    submittedPinTheme: focusedPinTheme,
                    pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                    showCursor: true,
                    keyboardType: TextInputType.number,
                    hapticFeedbackType: HapticFeedbackType.lightImpact,
                    mainAxisAlignment: MainAxisAlignment.center,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    otpController.dispose();
                    otpFocusNode.dispose();
                    Get.back();
                  },
                  child: const Text('Cancel'),
                ),
                Obx(
                  () => TextButton(
                    onPressed: profileCtrl.isLoading.value
                        ? null
                        : () async {
                            if (otpController.text.length != 4) {
                              warningToast(
                                message: 'Please enter a valid 4-digit OTP',
                              );
                              return;
                            }

                            try {
                              profileCtrl.isLoading.value = true;
                              final response = await profileCtrl
                                  .verifyOTPToUpdate(otpController.text);
                              profileCtrl.isLoading.value = false;

                              if (response["success"] == true) {
                                otpController.dispose();
                                otpFocusNode.dispose();
                                Get.back();

                                await _updateFieldAfterOTPVerification(
                                  type,
                                  value,
                                );
                              } else {
                                final errorMessage =
                                    response["message"]?.isNotEmpty == true
                                    ? response["message"]
                                    : 'Invalid OTP. Please try again.';
                                warningToast(message: errorMessage);
                              }
                            } catch (e) {
                              profileCtrl.isLoading.value = false;
                              warningToast(
                                message:
                                    'OTP verification failed. Please try again.',
                              );
                            }
                          },
                    child: profileCtrl.isLoading.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Verify'),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _updateFieldAfterOTPVerification(
    String type,
    String value,
  ) async {
    try {
      loaderController.showLoader();

      final formattedPhoneNumber = _phoneNumberController.text.trim();

      final formattedAlternatePhoneNumber =
          _alternatePhoneNumberController.text.trim().isEmpty
          ? null
          : _alternatePhoneNumberController.text.trim();

      await profileCtrl.saveOrUpdateProfile(
        fullName: _fullNameController.text.trim(),
        dob: _convertDOBToAPIFormat(
          _dobController.text.trim(),
          isFullDate: true,
        ),
        gender: _selectedGender.value,
        phoneNumber: formattedPhoneNumber,
        phoneCountryCode: _phoneCountryCode.value.isNotEmpty
            ? _phoneCountryCode.value
            : null,
        alternatePhoneNumber: formattedAlternatePhoneNumber,
        alternatePhoneCountryCode:
            formattedAlternatePhoneNumber != null &&
                _alternatePhoneCountryCode.value.isNotEmpty
            ? _alternatePhoneCountryCode.value
            : null,
        email: type == 'email' ? value : _emailController.text.trim(),
        bloodGroup: _selectedBloodGroup.value.isEmpty
            ? null
            : _selectedBloodGroup.value,
        occupation: _occupationController.text.trim().isEmpty
            ? null
            : _occupationController.text.trim(),
        originCountry: _originCountryController.text.trim(),
        country: _currentCountryController.text.trim(),
        permanentAddress: _permanentAddressController.text.trim().isEmpty
            ? null
            : _permanentAddressController.text.trim(),
        address: _currentAddressController.text.trim().isEmpty
            ? null
            : _currentAddressController.text.trim(),
        isNri: _selectedNRI.value == -1 ? 0 : _selectedNRI.value,
        medicalHistoryIds: _selectedMedicalHistoryIds.toList(),
        profilePhotoPath: _selectedProfileImage.value?.path,
      );

      loaderController.hideLoader();

      await profileCtrl.getUserData();
      homeCtrl.getMedicalList();
      await profileCtrl.getRelationData();

      if (type == 'email') {
        _isEmailVerified.value = false;
        _emailController.text = value;
      } else {
        _isPhoneVerified.value = false;
        _phoneNumberController.text = value;
      }

      successToast(
        message:
            '${type == 'email' ? 'Email' : 'Phone number'} updated successfully',
      );
      _fieldBeingVerified.value = '';
    } catch (e) {
      loaderController.hideLoader();
      warningToast(message: 'Failed to update. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: Offset(0, 1),
              ),
            ],
          ),
        ),
        leading: IconButton(
          padding: const EdgeInsets.only(left: 10),
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Get.back(),
        ),
        title: Text(
          widget.isEditMode ? 'Edit Profile' : 'Add Profile',
          style: AppTextStyles.roboto.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: false,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            _buildProfilePictureSection(),
            const SizedBox(height: 20),
            _buildFormFields(),
            const SizedBox(height: 24),
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  void _showProfileImageOptions() {
    final userData = widget.userData;
    final profileImageUrl = userData?.profile;
    final hasExistingImage =
        profileImageUrl != null &&
        profileImageUrl.isNotEmpty &&
        !_profileRemovedAfterDelete.value;

    if (hasExistingImage) {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (context) => SafeArea(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Profile Photo',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    _pickProfileImage();
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardLightBlue,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.primary.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.add_photo_alternate_outlined,
                            color: AppColors.primary,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Upload Photo',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    _removeProfileImage();
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cardLightRed.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.error.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.error,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Remove Photo',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
              ],
            ),
          ),
        ),
      );
    } else {
      _pickProfileImage();
    }
  }

  Future<void> _removeProfileImage() async {
    final userData = widget.userData;
    final profileImageUrl = userData?.profile;
    final userId = userData?.id;

    if (profileImageUrl == null || profileImageUrl.isEmpty || userId == null) {
      warningToast(message: 'No profile image to remove');
      return;
    }

    loaderController.showLoader();
    try {
      final result = await profileCtrl.deleteProfileImage(
        imagePath: profileImageUrl,
        userId: userId,
      );
      loaderController.hideLoader();

      final isSuccess = result['success'] == true;
      if (isSuccess) {
        _profileRemovedAfterDelete.value = true;
        _selectedProfileImage.value = null;
        await profileCtrl.getUserData();
        await profileCtrl.getRelationData();
        successToast(
          message: result['message'] ?? 'Photo removed successfully',
        );
      } else {
        warningToast(message: result['message'] ?? 'Failed to remove photo');
      }
    } catch (e) {
      loaderController.hideLoader();
      warningToast(message: 'An error occurred: $e');
    }
  }

  Widget _buildProfilePictureSection() {
    final userData = widget.userData;
    final profileImageUrl = userData?.profile;

    return Obx(() {
      final hasExistingImage =
          profileImageUrl != null &&
          profileImageUrl.isNotEmpty &&
          !_profileRemovedAfterDelete.value;
      return Center(
        child: GestureDetector(
          onTap: _showProfileImageOptions,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[300],
                ),
                child: _selectedProfileImage.value != null
                    ? ClipOval(
                        child: Image.file(
                          _selectedProfileImage.value!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : hasExistingImage
                    ? ClipOval(
                        child: Image.network(
                          '${splashCtrl.s3BucketLink.value}$profileImageUrl',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Image.asset(
                              'assets/logo.png',
                              fit: BoxFit.contain,
                              width: 80,
                              height: 80,
                            );
                          },
                        ),
                      )
                    : Image.asset(
                        'assets/logo.png',
                        fit: BoxFit.contain,
                        width: 80,
                        height: 80,
                      ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildDatePickerField() {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Date of Birth',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 2),
              Text(
                '*',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 13,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          GestureDetector(
            onTap: () => _selectDate(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _selectedDate.value != null
                          ? _formatDateForDisplay(_selectedDate.value)
                          : _dobController.text.isNotEmpty
                          ? _dobController.text
                          : 'MM/YY',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        color:
                            _selectedDate.value != null ||
                                _dobController.text.isNotEmpty
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Icon(
                    Icons.keyboard_arrow_down_outlined,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandableGenderField() {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Gender',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 2),
              Text(
                '*',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 13,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          GestureDetector(
            onTap: () {
              _isGenderExpanded.value = !_isGenderExpanded.value;
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.person_outline_outlined,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _selectedGender.value.isEmpty
                          ? 'Select Gender'
                          : _selectedGender.value
                                    .substring(0, 1)
                                    .toUpperCase() +
                                _selectedGender.value.substring(1),
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        color: _selectedGender.value.isEmpty
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Icon(
                    _isGenderExpanded.value
                        ? Icons.keyboard_arrow_up_outlined
                        : Icons.keyboard_arrow_down_outlined,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (_isGenderExpanded.value) ...[
            const SizedBox(height: 5),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Column(
                children: ['Male', 'Female', 'Other'].map((gender) {
                  final genderValue = gender.toLowerCase();
                  final isSelected = _selectedGender.value == genderValue;
                  return GestureDetector(
                    onTap: () {
                      _selectedGender.value = genderValue;
                      _isGenderExpanded.value = false;
                      if (widget.isEditMode && _isEditingCurrentUser()) {
                        _emailError.value = '';
                        _phoneError.value = '';
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColors.border, width: 1),
                        ),
                      ),
                      child: Row(
                        children: [
                          if (isSelected) ...[
                            const Icon(
                              Icons.check,
                              size: 18,
                              color: AppColors.textPrimary,
                            ),
                            const SizedBox(width: 8),
                          ] else
                            const SizedBox(width: 26),
                          Text(
                            gender,
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildExpandableRelationField() {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Relation',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 2),
              Text(
                '*',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 13,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          GestureDetector(
            onTap: () {
              _isRelationExpanded.value = !_isRelationExpanded.value;
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _selectedRelation.value.isEmpty
                          ? 'Select Relation'
                          : _selectedRelation.value
                                    .substring(0, 1)
                                    .toUpperCase() +
                                _selectedRelation.value.substring(1),
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        color: _selectedRelation.value.isEmpty
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Icon(
                    _isRelationExpanded.value
                        ? Icons.keyboard_arrow_up_outlined
                        : Icons.keyboard_arrow_down_outlined,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (_isRelationExpanded.value) ...[
            const SizedBox(height: 5),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Column(
                children:
                    [
                      'Father',
                      'Mother',
                      'Son',
                      'Daughter',
                      'Spouse',
                      'Others',
                    ].map((relation) {
                      final relationValue = relation.toLowerCase();
                      final isSelected =
                          _selectedRelation.value == relationValue;
                      return GestureDetector(
                        onTap: () {
                          _selectedRelation.value = relationValue;
                          _isRelationExpanded.value = false;
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: AppColors.border,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              if (isSelected) ...[
                                const Icon(
                                  Icons.check,
                                  size: 18,
                                  color: AppColors.textPrimary,
                                ),
                                const SizedBox(width: 8),
                              ] else
                                const SizedBox(width: 26),
                              Text(
                                relation,
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildExpandableBloodGroupField() {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Blood Group',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          GestureDetector(
            onTap: () {
              _isBloodGroupExpanded.value = !_isBloodGroupExpanded.value;
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.bloodtype_outlined,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _selectedBloodGroup.value.isEmpty
                          ? 'Select Blood Group'
                          : _selectedBloodGroup.value,
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        color: _selectedBloodGroup.value.isEmpty
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Icon(
                    _isBloodGroupExpanded.value
                        ? Icons.keyboard_arrow_up_outlined
                        : Icons.keyboard_arrow_down_outlined,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (_isBloodGroupExpanded.value) ...[
            const SizedBox(height: 5),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Column(
                children: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-']
                    .map((bloodGroup) {
                      final isSelected =
                          _selectedBloodGroup.value == bloodGroup;
                      return GestureDetector(
                        onTap: () {
                          _selectedBloodGroup.value = bloodGroup;
                          _isBloodGroupExpanded.value = false;
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: AppColors.border,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              if (isSelected) ...[
                                const Icon(
                                  Icons.check,
                                  size: 18,
                                  color: AppColors.textPrimary,
                                ),
                                const SizedBox(width: 8),
                              ] else
                                const SizedBox(width: 26),
                              Text(
                                bloodGroup,
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    })
                    .toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEditablePhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Phone Number',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 2),
            Text(
              '*',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 13,
                color: AppColors.error,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Obx(() {
          final isIndia = _phoneCountryCode.value == '+91';
          return IntlPhoneField(
            controller: _phoneNumberController,
            initialCountryCode: 'IN',
            enabled: true,
            disableLengthCheck: true,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(isIndia ? 10 : 20),
            ],
            showCountryFlag: true,
            dropdownIconPosition: IconPosition.leading,
            onChanged: (phone) {
              _phoneNumberWithCode.value = phone.completeNumber;
              _phoneCountryCode.value = phone.countryCode;
              _onPhoneChanged(phone.number);
            },
            onCountryChanged: (country) {
              _phoneCountryCode.value = '+${country.dialCode}';
            },
            decoration: InputDecoration(
              hintText: 'Enter phone number',
              hintStyle: AppTextStyles.roboto.copyWith(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
              filled: true,
              fillColor: Colors.white,
              counterText: '',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              suffixIcon: Obx(() {
                final phoneNumber = _phoneNumberController.text
                    .trim()
                    .replaceAll(RegExp(r'[^\d]'), '');
                final isValidLength = phoneNumber.length == 10;

                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_isVerifyingPhone.value)
                      const Padding(
                        padding: EdgeInsets.all(12.0),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    else if (_isPhoneVerified.value && isValidLength)
                      IconButton(
                        icon: const Icon(
                          Icons.check_circle,
                          color: AppColors.success,
                        ),
                        onPressed: null,
                      )
                    else if (phoneNumber.isNotEmpty && !isValidLength)
                      IconButton(
                        icon: const Icon(
                          Icons.error_outline,
                          color: AppColors.error,
                        ),
                        onPressed: null,
                      ),
                  ],
                );
              }),
            ),
            style: AppTextStyles.roboto.copyWith(
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
          );
        }),
        Obx(
          () => _phoneError.value.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    _phoneError.value,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 12,
                      color: AppColors.error,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        Obx(() {
          if (!widget.isEditMode || !_isEditingCurrentUser()) {
            return const SizedBox.shrink();
          }
          final phoneNumber = _phoneNumberController.text.trim().replaceAll(
            RegExp(r'[^\d]'),
            '',
          );
          final isValidLength = phoneNumber.length == 10;
          return _isPhoneVerified.value &&
                  isValidLength &&
                  _phoneError.value.isEmpty
              ? Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () =>
                          _handleUpdate('phone_number', phoneNumber),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Update'),
                    ),
                  ),
                )
              : const SizedBox.shrink();
        }),
      ],
    );
  }

  Widget _buildEditableEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Email',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 2),
            Text(
              '*',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 13,
                color: AppColors.error,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          enabled: true,
          onChanged: (value) {
            _onEmailChanged(value);
          },
          onEditingComplete: () {
            if (widget.isEditMode && _isEditingCurrentUser()) {
              final email = _emailController.text.trim();
              if (email.isNotEmpty) {
                _emailVerifyTimer?.cancel();
                _verifyField('email', email);
              }
            }
          },
          decoration: InputDecoration(
            hintText: 'Select email address',
            hintStyle: AppTextStyles.roboto.copyWith(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary, width: 1),
            ),
            prefixIcon: Icon(
              Icons.email_outlined,
              size: 18,
              color: AppColors.textSecondary,
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 35,
              minHeight: 20,
            ),
            suffixIcon: Obx(
              () => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isVerifyingEmail.value)
                    const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else if (_isEmailVerified.value)
                    IconButton(
                      icon: const Icon(
                        Icons.check_circle,
                        color: AppColors.success,
                      ),
                      onPressed: null,
                    ),
                ],
              ),
            ),
          ),
          style: AppTextStyles.roboto.copyWith(
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
        ),
        Obx(
          () => _emailError.value.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    _emailError.value,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 12,
                      color: AppColors.error,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        Obx(() {
          if (!widget.isEditMode || !_isEditingCurrentUser()) {
            return const SizedBox.shrink();
          }
          return _isEmailVerified.value && _emailError.value.isEmpty
              ? Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () =>
                          _handleUpdate('email', _emailController.text),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Update'),
                    ),
                  ),
                )
              : const SizedBox.shrink();
        }),
      ],
    );
  }

  static final List<TextInputFormatter> _nameInputFormatters = [
    LengthLimitingTextInputFormatter(50),
    TextInputFormatter.withFunction((oldValue, newValue) {
      var text = newValue.text;
      while (text.isNotEmpty &&
          (text.startsWith(' ') || text.startsWith('.'))) {
        text = text.substring(1);
      }
      final buffer = StringBuffer();
      for (var i = 0; i < text.length; i++) {
        final char = text[i];
        final code = text.codeUnitAt(i);
        if (code >= 0x1F300 && code <= 0x1F9FF) continue;
        if (code >= 0x2600 && code <= 0x27BF) continue;
        if (code >= 0xFE00 && code <= 0xFE0F) continue;
        if (RegExp(r"[a-zA-Z0-9\s\-\.',]").hasMatch(char) ||
            (code >= 0x00C0 && code <= 0x024F)) {
          buffer.write(char);
        }
      }
      final result = buffer.toString();
      final newOffset = result.length < newValue.selection.end
          ? result.length
          : newValue.selection.end;
      return TextEditingValue(
        text: result,
        selection: TextSelection.collapsed(offset: newOffset),
      );
    }),
  ];

  Widget _buildFormFields() {
    return Column(
      children: [
        ProfileTextField(
          label: 'Full Name',
          controller: _fullNameController,
          placeholder: 'Enter full name',
          isRequired: true,
          prefixIcon: Icons.person_outline_outlined,
          inputFormatters: _nameInputFormatters,
          onChanged: (value) {
            if (widget.isEditMode && _isEditingCurrentUser()) {
              _emailError.value = '';
              _phoneError.value = '';
            }
          },
        ),
        const SizedBox(height: 20),
        _buildDatePickerField(),
        const SizedBox(height: 20),
        _buildExpandableGenderField(),
        const SizedBox(height: 20),
        widget.isEditMode && _isEditingCurrentUser()
            ? _buildEditablePhoneField()
            : _buildPhoneNumberField(
                label: 'Phone Number',
                controller: _phoneNumberController,
                placeholder: 'Enter phone number',
                isRequired: true,
                phoneNumberWithCode: _phoneNumberWithCode,
                phoneCountryCode: _phoneCountryCode,
              ),
        const SizedBox(height: 20),
        _buildPhoneNumberField(
          label: 'Alternative Phone Number',
          controller: _alternatePhoneNumberController,
          placeholder: 'Enter alternative phone number',
          isRequired: false,
          phoneNumberWithCode: _alternatePhoneNumberWithCode,
          phoneCountryCode: _alternatePhoneCountryCode,
        ),
        const SizedBox(height: 20),
        widget.isEditMode && _isEditingCurrentUser()
            ? _buildEditableEmailField()
            : ProfileTextField(
                label: 'Email',
                controller: _emailController,
                placeholder: 'Select email address',
                isRequired: true,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_outlined,
              ),
        if (!widget.isEditMode) ...[
          const SizedBox(height: 20),
          _buildExpandableRelationField(),
        ],
        const SizedBox(height: 20),
        _buildExpandableBloodGroupField(),
        const SizedBox(height: 20),
        ProfileTextField(
          label: 'Occupation',
          controller: _occupationController,
          placeholder: 'Enter your Occupation',
          isRequired: false,
          prefixIcon: Icons.work_outline,
        ),
        const SizedBox(height: 20),
        _buildCountryDropdownField(
          label: 'Origin Country',
          controller: _originCountryController,
          placeholder: 'Select origin country',
          isRequired: false,
          selectedCountry: _selectedOriginCountry,
          prefixIcon: Icons.flag_outlined,
        ),
        const SizedBox(height: 20),
        _buildCountryDropdownField(
          label: 'Current Country',
          controller: _currentCountryController,
          placeholder: 'Select current country',
          isRequired: false,
          selectedCountry: _selectedCurrentCountry,
          prefixIcon: Icons.public_outlined,
        ),
        const SizedBox(height: 20),
        ProfileTextField(
          label: 'Permanent Address',
          controller: _permanentAddressController,
          placeholder: 'Enter permanent address',
          isRequired: false,
          maxLines: 1,
          prefixIcon: Icons.home_outlined,
        ),
        const SizedBox(height: 20),
        ProfileTextField(
          label: 'Current Address',
          controller: _currentAddressController,
          placeholder: 'Enter current address',
          isRequired: false,
          maxLines: 1,
          prefixIcon: Icons.location_on_outlined,
        ),
        const SizedBox(height: 20),
        _buildNRISection(),
        const SizedBox(height: 20),
        if (widget.isEditMode) ...[_buildMedicalHistorySection()],
      ],
    );
  }

  Widget _buildPhoneNumberField({
    required String label,
    required TextEditingController controller,
    required String placeholder,
    required bool isRequired,
    required RxString phoneNumberWithCode,
    required RxString phoneCountryCode,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: AppTextStyles.roboto.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (isRequired) ...[
              const SizedBox(width: 2),
              Text(
                '*',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 13,
                  color: AppColors.error,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 5),
        Obx(() {
          final isIndia = phoneCountryCode.value == '+91';
          return IntlPhoneField(
            controller: controller,
            initialCountryCode: 'IN',
            disableLengthCheck: true,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(isIndia ? 10 : 20),
            ],
            showCountryFlag: true,
            dropdownIconPosition: IconPosition.leading,
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: AppTextStyles.roboto.copyWith(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
              filled: true,
              fillColor: Colors.white,
              counterText: '',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
            ),
            style: AppTextStyles.roboto.copyWith(
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
            onChanged: (phone) {
              phoneNumberWithCode.value = phone.completeNumber;
              phoneCountryCode.value = phone.countryCode;
            },
            onCountryChanged: (country) {
              phoneCountryCode.value = '+${country.dialCode}';
            },
          );
        }),
      ],
    );
  }

  String? _resolveCountryCode(String countryName) {
    if (countryName.isEmpty) return null;
    final nameLower = countryName.trim().toLowerCase();
    try {
      final match = countries.firstWhere(
        (c) => (c['name'] ?? '').toLowerCase() == nameLower,
        orElse: () => <String, String>{},
      );
      return match.isNotEmpty ? match['code'] : null;
    } catch (_) {
      return null;
    }
  }

  String? _resolveCountryName(String countryCode) {
    if (countryCode.isEmpty) return null;
    try {
      final match = countries.firstWhere(
        (c) => (c['code'] ?? '').toUpperCase() == countryCode.toUpperCase(),
        orElse: () => <String, String>{},
      );
      return match.isNotEmpty ? match['name'] : null;
    } catch (_) {
      return null;
    }
  }

  Widget _buildCountryDropdownField({
    required String label,
    required TextEditingController controller,
    required String placeholder,
    required bool isRequired,
    required RxString selectedCountry,
    required IconData prefixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: AppTextStyles.roboto.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (isRequired) ...[
              const SizedBox(width: 2),
              Text(
                '*',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 13,
                  color: AppColors.error,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 5),
        Obx(() {
          final selectedName = selectedCountry.value;
          final currentValue = selectedName.isEmpty
              ? null
              : _resolveCountryCode(selectedName);

          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border, width: 1),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: currentValue,
                isExpanded: true,
                hint: Row(
                  children: [
                    Icon(prefixIcon, size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: 10),
                    Text(
                      placeholder,
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                icon: const Icon(
                  Icons.arrow_drop_down,
                  color: AppColors.textSecondary,
                ),
                dropdownColor: Colors.white,
                selectedItemBuilder: (BuildContext context) {
                  return countries.map((country) {
                    final countryName = country['name']!;
                    final countryCode = country['code']!;
                    final flagEmoji = getFlagEmoji(countryCode);
                    return Row(
                      children: [
                        Icon(
                          prefixIcon,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 10),
                        Text(flagEmoji, style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            countryName,
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    );
                  }).toList();
                },
                items: countries.map((country) {
                  final countryName = country['name']!;
                  final countryCode = country['code']!;
                  final flagEmoji = getFlagEmoji(countryCode);
                  return DropdownMenuItem<String>(
                    value: countryCode,
                    child: Row(
                      children: [
                        Text(flagEmoji, style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            countryName,
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (String? newCode) {
                  if (newCode != null) {
                    final countryName = _resolveCountryName(newCode);
                    if (countryName != null) {
                      selectedCountry.value = countryName;
                      controller.text = countryName;
                    }
                  }
                },
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildNRISection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'NRI',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 2),
            Text(
              '*',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 13,
                color: AppColors.error,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Obx(
            () => Row(
              children: [
                _buildRadioButton(1, 'Yes', _selectedNRI.value),
                const SizedBox(width: 24),
                _buildRadioButton(0, 'No', _selectedNRI.value),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRadioButton(int value, String label, int selectedValue) {
    final isSelected = selectedValue == value;
    return GestureDetector(
      onTap: () {
        _selectedNRI.value = value;
      },
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                width: 1,
              ),
              color: isSelected ? AppColors.primary : Colors.transparent,
            ),
            child: isSelected
                ? const Icon(Icons.check, size: 15, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: AppTextStyles.roboto.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicalHistorySection() {
    return Obx(() {
      final medicalList = homeCtrl.medicalList.value ?? [];
      final selectedIds = _selectedMedicalHistoryIds.toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Medical History',
            style: AppTextStyles.roboto.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (medicalList.isEmpty)
                  Text(
                    'Loading medical history options...',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final itemWidth = (constraints.maxWidth - 8) / 2;
                      return Wrap(
                        spacing: 8,
                        runSpacing: 2,
                        children: medicalList
                            .where((option) => option.id != null)
                            .map((option) {
                              final isSelected = selectedIds.contains(
                                option.id,
                              );
                              return SizedBox(
                                width: itemWidth,
                                child: _buildMedicalHistoryCheckbox(
                                  option.name ?? 'Unknown',
                                  isSelected,
                                  option.id!,
                                ),
                              );
                            })
                            .toList(),
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildMedicalHistoryCheckbox(
    String label,
    bool isSelected,
    int medicalHistoryId,
  ) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (isSelected) {
          _selectedMedicalHistoryIds.remove(medicalHistoryId);
        } else {
          _selectedMedicalHistoryIds.add(medicalHistoryId);
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  width: 2,
                ),
                color: isSelected ? AppColors.primary : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    final isEditingPrimaryUser = _isEditingCurrentUser();
    if (!widget.isEditMode || !isEditingPrimaryUser) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _handleSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            widget.isEditMode ? 'Update Profile' : 'Save Profile',
            style: AppTextStyles.roboto.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      );
    }
    return Obx(() {
      final emailVerified = _isEmailVerified.value;
      final phoneVerified = _isPhoneVerified.value;
      final emailError = _emailError.value.isNotEmpty;
      final phoneError = _phoneError.value.isNotEmpty;

      final hasPendingUpdate = emailVerified || phoneVerified;
      final hasErrors = emailError || phoneError;

      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: (hasPendingUpdate || hasErrors) ? null : _handleSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: (hasPendingUpdate || hasErrors)
                ? AppColors.textSecondary
                : AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            disabledBackgroundColor: AppColors.textSecondary,
          ),
          child: Text(
            'Update Profile',
            style: AppTextStyles.roboto.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      );
    });
  }
}
