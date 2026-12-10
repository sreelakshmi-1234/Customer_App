import 'package:atidi_patient/screens/appointments_screen/appointment_details_controller.dart';
import 'package:atidi_patient/screens/appointments_screen/widgets/common_widgets.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExpandableFormWidget extends StatelessWidget {
  final AppointmentDetailsController controller;
  final String title;
  final String hint;
  final RxBool isExpanded;
  final TextEditingController searchController;
  final List<String> options;
  final RxList<String> selectedItems;
  final Map<int, int>? complaintIdMap;
  final bool isReadOnly;
  final RxString searchQuery;

  const ExpandableFormWidget({
    super.key,
    required this.controller,
    required this.title,
    required this.hint,
    required this.isExpanded,
    required this.searchController,
    required this.options,
    required this.selectedItems,
    this.complaintIdMap,
    this.isReadOnly = false,
    required this.searchQuery,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final filteredOptions = controller.filterOptions(
        options,
        searchQuery.value.toLowerCase(),
      );

      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            _buildHeader(),
            if (isExpanded.value) _buildContent(filteredOptions),
            if (title == 'Chief Complaints' && isExpanded.value && !isReadOnly)
              _buildOthersField(),
            if (title == 'Medical History' && isExpanded.value && !isReadOnly)
              _buildOthersMedicalField(),
          ],
        ),
      );
    });
  }

  Widget _buildHeader() {
    return InkWell(
      onTap: () {
        isExpanded.value = !isExpanded.value;
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Obx(() {
                return TextField(
                  controller: searchController,
                  enabled: isExpanded.value && !isReadOnly,
                  readOnly: isReadOnly,
                  onChanged: isReadOnly
                      ? null
                      : (value) {
                          searchQuery.value = value;
                        },
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    color: isReadOnly ? Colors.grey.shade600 : Colors.black87,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: AppTextStyles.roboto.copyWith(
                      color: Colors.grey.shade400,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                );
              }),
            ),
            Obx(
              () => Icon(
                isExpanded.value
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(List<MapEntry<String, int>> filteredOptions) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 300),
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = filteredOptions.length == 1
                ? constraints.maxWidth
                : (constraints.maxWidth - 16) / 2;

            return Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.start,
              crossAxisAlignment: WrapCrossAlignment.start,
              children: filteredOptions.map((optionData) {
                final option = optionData.key;
                final originalIndex = optionData.value;

                return Obx(() {
                  final isSelected = controller.isOptionSelected(
                    title: title,
                    option: option,
                    originalIndex: originalIndex,
                    complaintIdMap: complaintIdMap,
                    selectedItems: selectedItems,
                  );

                  return SizedBox(
                    width: itemWidth,
                    child: _buildCheckboxItem(
                      option: option,
                      isSelected: isSelected,
                      originalIndex: originalIndex,
                    ),
                  );
                });
              }).toList(),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCheckboxItem({
    required String option,
    required bool isSelected,
    required int originalIndex,
  }) {
    return GestureDetector(
      onTap: isReadOnly
          ? null
          : () {
              controller.handleOptionSelection(
                title: title,
                option: option,
                originalIndex: originalIndex,
                complaintIdMap: complaintIdMap,
                selectedItems: selectedItems,
                isSelected: isSelected,
              );
            },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CheckboxContainer(isSelected: isSelected, isReadOnly: isReadOnly),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                option,
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isReadOnly ? Colors.grey.shade600 : Colors.black87,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.left,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOthersField() {
    return Obx(() {
      final isOthersSelected = selectedItems.any(
        (item) => item.toLowerCase() == 'others',
      );

      if (isOthersSelected) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border, width: 1)),
          ),
          child: FormTextField(
            controller: controller.othersChiefComplaintController,
            hintText: 'Please specify...',
          ),
        );
      }
      return const SizedBox.shrink();
    });
  }

  Widget _buildOthersMedicalField() {
    return Obx(() {
      final isOthersSelected = selectedItems.any(
        (item) => item.toLowerCase() == 'others',
      );

      if (isOthersSelected) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border, width: 1)),
          ),
          child: FormTextField(
            controller: controller.othersMedicalHistoryController,
            hintText: 'Please specify...',
          ),
        );
      }
      return const SizedBox.shrink();
    });
  }
}
