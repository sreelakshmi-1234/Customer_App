import 'package:atidi_patient/screens/profile_screen/change_password_screen.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PrivacySettingsScreen extends StatelessWidget {
  const PrivacySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Privacy Settings'),
      ),
      body: ListTile(
        leading: const Icon(Icons.lock_outline, color: AppColors.primary),
        title: const Text('Change Password'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Get.to(() => const ChangePasswordScreen()),
      ),
    );
  }
}
