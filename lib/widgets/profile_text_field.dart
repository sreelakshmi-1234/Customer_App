import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ProfileTextField extends StatefulWidget {
  final String label;
  final String? value;
  final String? placeholder;
  final bool isRequired;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final int? maxLines;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final Widget? suffixIcon;
  final IconData? prefixIcon;
  final List<TextInputFormatter>? inputFormatters;

  const ProfileTextField({
    super.key,
    required this.label,
    this.value,
    this.placeholder,
    this.isRequired = false,
    this.controller,
    this.keyboardType,
    this.maxLines = 1,
    this.onChanged,
    this.enabled = true,
    this.suffixIcon,
    this.prefixIcon,
    this.inputFormatters,
  });

  @override
  State<ProfileTextField> createState() => _ProfileTextFieldState();
}

class _ProfileTextFieldState extends State<ProfileTextField> {
  late TextEditingController _controller;
  bool _isControllerCreated = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _controller = TextEditingController(text: widget.value);
      _isControllerCreated = true;
    } else {
      _controller = widget.controller!;
    }
  }

  @override
  void dispose() {
    if (_isControllerCreated) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              widget.label,
              style: AppTextStyles.roboto.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (widget.isRequired) ...[
              const SizedBox(width: 2),
              Text(
                '*',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  color: AppColors.error,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 5),
        TextField(
          controller: _controller,
          keyboardType: widget.keyboardType,
          maxLines: widget.maxLines,
          enabled: widget.enabled,
          inputFormatters: widget.inputFormatters,
          onChanged: widget.onChanged,
          decoration: InputDecoration(
            hintText: widget.placeholder,
            hintStyle: AppTextStyles.roboto.copyWith(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(
              horizontal: widget.prefixIcon != null ? 10 : 10,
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
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border, width: 1),
            ),
            prefixIcon: widget.prefixIcon != null
                ? Icon(
                    widget.prefixIcon,
                    size: 18,
                    color: AppColors.textSecondary,
                  )
                : null,
            prefixIconConstraints: const BoxConstraints(
              minWidth: 35,
              minHeight: 10,
            ),
            suffixIcon: widget.suffixIcon,
          ),
          style: AppTextStyles.roboto.copyWith(
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

final List<Map<String, String>> countries = [
  {'code': 'IN', 'name': 'India'},
  {'code': 'US', 'name': 'United States'},
  {'code': 'GB', 'name': 'United Kingdom'},
  {'code': 'CA', 'name': 'Canada'},
  {'code': 'AU', 'name': 'Australia'},
  {'code': 'DE', 'name': 'Germany'},
  {'code': 'FR', 'name': 'France'},
  {'code': 'IT', 'name': 'Italy'},
  {'code': 'ES', 'name': 'Spain'},
  {'code': 'BR', 'name': 'Brazil'},
  {'code': 'MX', 'name': 'Mexico'},
  {'code': 'JP', 'name': 'Japan'},
  {'code': 'CN', 'name': 'China'},
  {'code': 'KR', 'name': 'South Korea'},
  {'code': 'RU', 'name': 'Russia'},
  {'code': 'AE', 'name': 'United Arab Emirates'},
  {'code': 'SA', 'name': 'Saudi Arabia'},
  {'code': 'PK', 'name': 'Pakistan'},
  {'code': 'BD', 'name': 'Bangladesh'},
  {'code': 'NG', 'name': 'Nigeria'},
  {'code': 'ZA', 'name': 'South Africa'},
  {'code': 'EG', 'name': 'Egypt'},
  {'code': 'TR', 'name': 'Turkey'},
  {'code': 'ID', 'name': 'Indonesia'},
  {'code': 'PH', 'name': 'Philippines'},
  {'code': 'TH', 'name': 'Thailand'},
  {'code': 'VN', 'name': 'Vietnam'},
  {'code': 'MY', 'name': 'Malaysia'},
  {'code': 'SG', 'name': 'Singapore'},
  {'code': 'NZ', 'name': 'New Zealand'},
  {'code': 'IE', 'name': 'Ireland'},
  {'code': 'NL', 'name': 'Netherlands'},
  {'code': 'BE', 'name': 'Belgium'},
  {'code': 'CH', 'name': 'Switzerland'},
  {'code': 'AT', 'name': 'Austria'},
  {'code': 'SE', 'name': 'Sweden'},
  {'code': 'NO', 'name': 'Norway'},
  {'code': 'DK', 'name': 'Denmark'},
  {'code': 'FI', 'name': 'Finland'},
  {'code': 'PL', 'name': 'Poland'},
  {'code': 'PT', 'name': 'Portugal'},
  {'code': 'GR', 'name': 'Greece'},
  {'code': 'IL', 'name': 'Israel'},
  {'code': 'AR', 'name': 'Argentina'},
  {'code': 'CL', 'name': 'Chile'},
  {'code': 'CO', 'name': 'Colombia'},
  {'code': 'PE', 'name': 'Peru'},
  {'code': 'VE', 'name': 'Venezuela'},
];

String getFlagEmoji(String countryCode) {
  final int firstLetter = countryCode.codeUnitAt(0) - 0x41 + 0x1F1E6;
  final int secondLetter = countryCode.codeUnitAt(1) - 0x41 + 0x1F1E6;
  return String.fromCharCode(firstLetter) + String.fromCharCode(secondLetter);
}
