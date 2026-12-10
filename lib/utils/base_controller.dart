import 'package:atidi_patient/widgets/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BaseController extends FullLifeCycleController {
  RxBool isLoading = false.obs;
  static final share = BaseController();

  void showLoader({bool barrierDismissible = true}) async {
    if (isLoading.value) return;
    if (Get.isSnackbarOpen) {
      Get.back();
    }
    isLoading.value = true;
    await Get.dialog(
      const LoaderWidget(),
      barrierDismissible: barrierDismissible,
    );
    isLoading.value = false;
  }

  void stopLoader() {
    if (Get.isDialogOpen == true) {
      Get.back();
    }
  }

  void showSnackBar(String? title) {
    if (Get.isSnackbarOpen) {
      return;
    }

    Get.rawSnackbar(
      backgroundColor: blackPure(Get.context!),
      margin: const EdgeInsets.symmetric(horizontal: 10),
      padding: const EdgeInsets.all(15),
      borderRadius: 10,
      isDismissible: true,
      duration: const Duration(seconds: 2),
      snackPosition: SnackPosition.TOP,
      messageText: Text(
        title ?? '',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
    );
  }

  void stopSnackBar() {
    if (Get.isSnackbarOpen) {
      Get.back();
    }
  }
}

Color blackPure(BuildContext context) {
  return Theme.of(context).primaryColorDark;
}
