import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../screens/bottom_bar_screen/bottom_bar_screen.dart';
import '../../screens/login_screen/login_screen.dart';
import '../../utils/assets.dart';
import '../../utils/base_controller.dart';
import '../../utils/index.dart';

class OnboardingPageData {
  final String imagePath;

  OnboardingPageData({required this.imagePath});
}

class OnboardingController extends BaseController {
  final PageController pageController = PageController();
  final RxInt currentPage = 0.obs;

  final List<OnboardingPageData> onboardingPages = [
    OnboardingPageData(imagePath: AppImages.onboarding1),
    OnboardingPageData(imagePath: AppImages.onboarding2),
    OnboardingPageData(imagePath: AppImages.onboarding3),
    OnboardingPageData(imagePath: AppImages.onboarding4),
    OnboardingPageData(imagePath: AppImages.onboarding5),
  ];

  void nextPage() {
    if (currentPage.value < onboardingPages.length - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void previousPage() {
    if (currentPage.value > 0) {
      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void skipOnboarding() {
    _markOnboardingComplete();
    _navigateToNextScreen();
  }

  void completeOnboarding() {
    _markOnboardingComplete();
    _navigateToNextScreen();
  }

  void _markOnboardingComplete() {
    splashCtrl.localStorage.write('onboarding_completed', true);
  }

  void _navigateToNextScreen() {
    if (splashCtrl.isLogin &&
        splashCtrl.token.isNotEmpty &&
        splashCtrl.token != "null") {
      Get.offAll(() => const BottomBarScreen());
    } else {
      Get.offAll(() => const LoginScreen());
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
