import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';

class FormLabel extends StatelessWidget {
  final String label;
  final bool isSectionHeader;
  final bool isBlue;

  const FormLabel(
    this.label, {
    super.key,
    this.isSectionHeader = false,
    this.isBlue = false,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTextStyles.roboto.copyWith(
        fontSize: isSectionHeader ? 16 : 14,
        fontWeight: isSectionHeader ? FontWeight.w600 : FontWeight.w500,
        color: isBlue ? AppColors.primary : Colors.black87,
      ),
    );
  }
}

class FormTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? hintText;
  final bool readOnly;
  final Widget? suffixIcon;

  const FormTextField({
    super.key,
    required this.controller,
    this.hintText,
    this.readOnly = false,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      style: AppTextStyles.roboto.copyWith(fontSize: 14, color: Colors.black87),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: AppTextStyles.roboto.copyWith(color: Colors.grey.shade400),
        filled: true,
        fillColor: readOnly ? Colors.grey.shade100 : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        suffixIcon: suffixIcon,
      ),
    );
  }
}

class FormDropdown extends StatelessWidget {
  final String? value;
  final String hint;
  final List<String> items;
  final List<String> disabledItems;
  final ValueChanged<String?> onChanged;
  final bool hasError;

  const FormDropdown({
    super.key,
    required this.value,
    required this.hint,
    required this.items,
    this.disabledItems = const [],
    required this.onChanged,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: super.key,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: hasError ? Colors.red : AppColors.border,
          width: hasError ? 1.5 : 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      child: DropdownButtonFormField<String>(
        value: value,
        hint: Text(
          hint,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        decoration: const InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          isDense: true,
        ),
        style: AppTextStyles.roboto.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
        items: items.map((String item) {
          final isDisabled = disabledItems.contains(item);
          return DropdownMenuItem<String>(
            value: item,
            enabled: !isDisabled,
            child: Text(
              item,
              style: AppTextStyles.roboto.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDisabled
                    ? AppColors.textSecondary
                    : AppColors.textPrimary,
              ),
            ),
          );
        }).toList(),
        onChanged: onChanged,
        icon: const Icon(Icons.arrow_drop_down, color: Colors.black87),
        isExpanded: true,
      ),
    );
  }
}

class LoadingContainer extends StatelessWidget {
  const LoadingContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}

class EmptyStateContainer extends StatelessWidget {
  final String message;

  const EmptyStateContainer(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Text(
          message,
          style: AppTextStyles.roboto.copyWith(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class CheckboxContainer extends StatelessWidget {
  final bool isSelected;
  final bool isReadOnly;

  const CheckboxContainer({
    super.key,
    required this.isSelected,
    this.isReadOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isReadOnly
              ? Colors.grey.shade300
              : isSelected
              ? AppColors.primary
              : AppColors.border,
          width: 1,
        ),
        color: isReadOnly
            ? Colors.grey.shade100
            : isSelected
            ? AppColors.primary
            : AppColors.surface,
      ),
      child: isSelected
          ? Icon(
              Icons.check,
              size: 14,
              color: isReadOnly ? Colors.grey.shade600 : AppColors.surface,
            )
          : null,
    );
  }
}
