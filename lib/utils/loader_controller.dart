import 'package:get/get.dart';

class LoaderController extends GetxController {
  var isLoading = false.obs;
  var isSecretLoading = false.obs;
  var isRoomsLoading = false.obs;

  void showLoader() {
    isLoading.value = true;
  }

  void showSecretLoader() {
    isSecretLoading.value = true;
  }

  void hideLoader() {
    isLoading.value = false;
  }

  void hideSecretLoader() {
    isSecretLoading.value = false;
  }
}
