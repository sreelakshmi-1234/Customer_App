import 'package:atidi_patient/models/profile_model/relation_response.dart';
import 'package:atidi_patient/models/userData_model/userData_reponse.dart';
import 'package:atidi_patient/screens/profile_screen/add_edit_profile_screen.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/toast_utils.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:atidi_patient/widgets/confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileScreen extends StatefulWidget {
  final UserData? userData;
  const ProfileScreen({super.key, this.userData});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.userData == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        profileCtrl.getUserData();
      });
    }
  }

  String _getNRIStatus(UserData? userData) {
    if (userData?.isNri == null) return 'No';
    return userData!.isNri == 1 ? 'Yes' : 'No';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          padding: EdgeInsets.only(left: 10),
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Get.back(),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        title: Text(
          'Profile',
          style: AppTextStyles.roboto.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            _buildProfilePictureSection(),
            const SizedBox(height: 15),
            _buildContactInfoCard(),
            const SizedBox(height: 15),
            _buildAddressCard(),
            const SizedBox(height: 15),
            _buildAdditionalDetailsCard(),
            const SizedBox(height: 15),
            _buildMedicalHistorySection(),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  Widget _buildProfilePictureSection() {
    return Obx(() {
      final userData = profileCtrl.userData.value ?? widget.userData;
      final profileImageUrl = userData?.profile;
      final name = userData?.fullName ?? '';
      final relationText = userData?.relation?.trim();
      final relation = (relationText == null || relationText.isEmpty)
          ? 'Self'
          : relationText;
      final gender = userData?.gender?.isNotEmpty == true
          ? '${userData!.gender![0].toUpperCase()}${userData.gender!.substring(1)}'
          : '';
      final dob = (userData?.dob);
      final initial = name.isNotEmpty
          ? name.substring(0, 1).toUpperCase()
          : (relation.isNotEmpty
                ? relation.substring(0, 1).toUpperCase()
                : 'U');
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 75,
              height: 75,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withOpacity(0.1),
              ),
              child: profileImageUrl != null && profileImageUrl.isNotEmpty
                  ? ClipOval(
                      child: Image.network(
                        '${splashCtrl.s3BucketLink.value}$profileImageUrl',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary.withOpacity(0.1),
                            ),
                            child: Center(
                              child: Text(
                                initial,
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    )
                  : Center(
                      child: Text(
                        initial,
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 32,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 12),

            if (name.isNotEmpty)
              Text(
                name,
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            const SizedBox(height: 2),
            Text(
              [
                relation,
                if (gender.isNotEmpty) gender,
                if (dob != null && dob.isNotEmpty) dob,
              ].where((item) => item.isNotEmpty).join(' • '),
              style: AppTextStyles.roboto.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            _buildActionButtons(),
            const SizedBox(height: 10),
            _buildSwitchProfileButton(),
            Obx(() {
              if (profileCtrl.isRelationsExpanded.value) {
                return _buildRelationsList();
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
      );
    });
  }

  Widget _buildActionButtons() {
    return Obx(() {
      final userData = profileCtrl.userData.value ?? widget.userData;
      final relation = userData?.relation?.trim().toLowerCase();
      final shouldShowAddProfile =
          relation == null || relation.isEmpty || relation == 'self';

      return Row(
        children: [
          if (shouldShowAddProfile)
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Get.to(() => const AddEditProfileScreen(isEditMode: false));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primary, width: 0.5),
                  ),
                  child: Center(
                    child: Text(
                      'Add Family',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            const SizedBox.shrink(),
          if (shouldShowAddProfile) const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () {
                final userData = profileCtrl.userData.value ?? widget.userData;
                Get.to(
                  () => AddEditProfileScreen(
                    userData: userData,
                    isEditMode: true,
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    'Edit Profile',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildSwitchProfileButton() {
    return Obx(() {
      return GestureDetector(
        onTap: () {
          profileCtrl.isRelationsExpanded.toggle();

          if (profileCtrl.isRelationsExpanded.value &&
              profileCtrl.relationData.value == null) {
            profileCtrl.getRelationData();
          }
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Switch Profile',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                profileCtrl.isRelationsExpanded.value
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: Colors.white,
                size: 18,
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildRelationsList() {
    return Obx(() {
      final relations = profileCtrl.relationData.value;
      final isLoadingRelations =
          relations == null && profileCtrl.isLoading.value;

      return Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Profile',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            if (isLoadingRelations)
              const Center(
                child: SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else if (relations == null)
              Text(
                'Loading relations...',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              )
            else if (relations.isEmpty)
              Text(
                'No relations found',
                style: AppTextStyles.roboto.copyWith(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              )
            else
              ...relations.map(
                (relation) => Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: _buildRelationItem(context, relation),
                ),
              ),
          ],
        ),
      );
    });
  }

  void _handleRelationSelection(
    BuildContext context,
    Relation relation,
    String displayName,
  ) {
    if (profileCtrl.userData.value?.id == relation.id) {
      warningToast(message: 'Selected user is already active.');
      return;
    }

    ConfirmationDialog.show(
      context: context,
      title: 'Switch User',
      message: 'Switch to $displayName\'s profile?',
      confirmText: 'Switch',
      confirmButtonColor: AppColors.primary,
      onConfirm: () {
        profileCtrl.switchRelationUser(relation);
      },
    );
  }

  Widget _buildRelationItem(BuildContext context, Relation relation) {
    final name = relation.fullName?.trim();
    final relationLabel = relation.relation?.trim();
    final displayName = (name != null && name.isNotEmpty)
        ? name
        : (relationLabel ?? 'Unknown');
    final initialSource = (name != null && name.isNotEmpty)
        ? name
        : (relationLabel ?? 'U');
    final initial = initialSource.substring(0, 1).toUpperCase();
    final profilePath = relation.profile;
    final imageUrl = (profilePath != null && profilePath.isNotEmpty)
        ? '${splashCtrl.s3BucketLink.value}$profilePath'
        : null;
    final isCurrentUser = profileCtrl.userData.value?.id == relation.id;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _handleRelationSelection(context, relation, displayName),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
        decoration: BoxDecoration(
          color: isCurrentUser ? Colors.grey.shade200 : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: imageUrl != null
                  ? Colors.transparent
                  : AppColors.primary,
              backgroundImage: imageUrl != null ? NetworkImage(imageUrl) : null,
              child: imageUrl != null
                  ? null
                  : Text(
                      initial,
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        color: AppColors.surface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (relationLabel != null && relationLabel.isNotEmpty)
                    Text(
                      relationLabel,
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressCard() {
    return Obx(() {
      final data = profileCtrl.userData.value ?? widget.userData;
      if (data == null) {
        return const SizedBox.shrink();
      }

      final currentAddress = data.address ?? '';
      final permanentAddress = data.permanentAddress ?? '';

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Address',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            _buildInfoRow(
              label: 'Current Address',
              value: currentAddress.isEmpty ? '-' : currentAddress,
            ),
            const SizedBox(height: 10),
            _buildInfoRow(
              label: 'Permanent Address',
              value: permanentAddress.isEmpty ? '-' : permanentAddress,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAdditionalDetailsCard() {
    return Obx(() {
      final data = profileCtrl.userData.value ?? widget.userData;
      if (data == null) {
        return const SizedBox.shrink();
      }

      final occupation = data.occupation ?? '';
      final nriStatus = _getNRIStatus(data);
      final originCountry = data.originCountry ?? '';
      final currentCountry = data.country ?? '';
      final bloodGroup = data.bloodGroup ?? '';

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Additional Details',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildInfoRow(
                    label: 'Occupation',
                    value: occupation.isEmpty ? '-' : occupation,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildInfoRow(label: 'NRI', value: nriStatus),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildInfoRow(
                    label: 'Origin Country',
                    value: originCountry.isEmpty ? '-' : originCountry,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildInfoRow(
                    label: 'Current Country',
                    value: currentCountry.isEmpty ? '-' : currentCountry,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              label: 'Blood Group',
              value: bloodGroup.isEmpty ? '-' : bloodGroup,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildContactInfoCard() {
    return Obx(() {
      final data = profileCtrl.userData.value ?? widget.userData;
      if (data == null) {
        return const SizedBox.shrink();
      }

      final phone = data.phoneNumber ?? '';
      final altPhone = data.alternatePhoneNumber ?? '';
      final altPhoneCountryCode = data.alternatePhoneNumberCountryCode ?? '';
      final email = data.email ?? '';

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Contact Info',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 13),
            Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Phone Number',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        phone.isEmpty
                            ? '-'
                            : '${data.phoneNumberCountryCode ?? ''} $phone',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alternative Phone Number',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        altPhone.isEmpty
                            ? '-'
                            : '$altPhoneCountryCode $altPhone',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Email',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              email.isEmpty ? '-' : email,
              style: AppTextStyles.roboto.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildInfoRow({required String label, required String value}) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.roboto.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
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
      final data = profileCtrl.userData.value ?? widget.userData;
      if (data == null) {
        return const SizedBox.shrink();
      }
      return _buildMedicalHistorySectionContent(data);
    });
  }

  Widget _buildMedicalHistorySectionContent(UserData data) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.only(left: 14, right: 14, top: 14, bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Medical History',
            style: AppTextStyles.roboto.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 15),

          if (data.medicalHistory == null || data.medicalHistory!.isEmpty)
            Text(
              'No medical history available',
              style: AppTextStyles.roboto.copyWith(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: data.medicalHistory!.map((medicalHistory) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          medicalHistory.name ?? 'Unknown',
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          softWrap: true,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
