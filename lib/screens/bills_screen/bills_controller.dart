import 'dart:io';

import 'package:atidi_patient/models/bills_model/bills_response.dart';
import 'package:atidi_patient/models/bills_model/clinics_response.dart';
import 'package:atidi_patient/models/bills_model/detailed_bill_view_response.dart';
import 'package:atidi_patient/models/bills_model/payment_response.dart';
import 'package:atidi_patient/repo/bills_repo.dart';
import 'package:atidi_patient/utils/base_controller.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:permission_handler/permission_handler.dart';

class BillsController extends BaseController {
  final RxBool isLoadingBills = false.obs;
  final RxBool isLoadingDetailedBill = false.obs;
  final Rx<BillsResponse?> billsResponse = Rx<BillsResponse?>(null);
  final Rx<DetailedBillViewResponse?> detailedBillResponse =
      Rx<DetailedBillViewResponse?>(null);
  final RxBool isLoadingCreateOrderCashfree = false.obs;
  final Rx<PaymentResponse?> createOrderCashfreeResponse = Rx<PaymentResponse?>(
    null,
  );
  final RxString selectedPaymentType = 'full'.obs;
  final RxDouble partialAmount = 0.0.obs;
  final RxBool isLoadingPayment = false.obs;
  final RxDouble currentPaymentAmount = 0.0.obs;
  final RxList<Clinic> clinicsList = <Clinic>[].obs;
  final RxBool isLoadingClinics = false.obs;
  final RxMap<int, bool> downloadingBills = <int, bool>{}.obs;

  Future<BillsResponse?> getAllBills() async {
    isLoadingBills.value = true;
    BillsResponse? response;
    var body = {"token": splashCtrl.token};
    try {
      response = await BillsRepo().getAllBills(body);
      billsResponse.value = response;
    } catch (e) {
      print(" Error fetching all bills: $e");
      isLoadingBills.value = false;
      return null;
    } finally {
      isLoadingBills.value = false;
    }
    update();
    return response;
  }

  Future<DetailedBillViewResponse?> getDetailedBillView(int billId) async {
    isLoadingDetailedBill.value = true;
    DetailedBillViewResponse? response;
    var body = {"token": splashCtrl.token, "bill_id": billId};

    try {
      response = await BillsRepo().getDetailedBillView(body);
      detailedBillResponse.value = response;
    } catch (e) {
      print(" Error fetching detailed bill view: $e");
      isLoadingDetailedBill.value = false;
      return null;
    } finally {
      isLoadingDetailedBill.value = false;
    }
    update();
    return response;
  }

  Future<PaymentResponse?> createOrderCashfree({
    required int billId,
    required double amount,
    required int clinicId,
    String currency = 'INR',
  }) async {
    isLoadingCreateOrderCashfree.value = true;
    currentPaymentAmount.value = amount;
    PaymentResponse? response;
    var body = {
      "token": splashCtrl.token,
      "bill_id": billId,
      "amount": amount,
      "currency": currency,
      "clinic_id": clinicId,
    };

    try {
      response = await BillsRepo().createOrderCashfree(body);
      createOrderCashfreeResponse.value = response;
    } catch (e) {
      print(" Error creating order cashfree: $e");
      isLoadingCreateOrderCashfree.value = false;
      return null;
    } finally {
      isLoadingCreateOrderCashfree.value = false;
    }
    update();
    return response;
  }

  void initializePaymentModal({
    required double dueAmount,
    required double totalAmount,
  }) {
    selectedPaymentType.value = 'full';
    partialAmount.value = dueAmount / 2;
    if (partialAmount.value <= 0) {
      partialAmount.value = totalAmount / 2;
    }
  }

  void selectPaymentType(String type) {
    selectedPaymentType.value = type;
  }

  void resetPaymentModal() {
    selectedPaymentType.value = 'full';
    partialAmount.value = 0.0;
  }

  Future<Map<String, dynamic>?> verifyPayment({
    required String orderId,
    required String cfOrderId,
    required double amount,
    String paymentType = 'online',
  }) async {
    var body = {
      "token": splashCtrl.token,
      "order_id": orderId,
      "cf_order_id": cfOrderId,
      "payment_type": paymentType,
      "amount": amount,
    };

    try {
      final response = await BillsRepo().verifyPayment(body);

      return response;
    } catch (e) {
      print(" Error verifying payment: $e");
      return null;
    }
  }

  Future<ClinicsResponse?> getClinics() async {
    if (!splashCtrl.isLogin ||
        splashCtrl.token.isEmpty ||
        splashCtrl.token == "null") {
      return null;
    }
    isLoadingClinics.value = true;
    ClinicsResponse? response;
    var body = {"token": splashCtrl.token};
    try {
      response = await BillsRepo().getClinics(body);
      if (response != null && response.clinics != null) {
        clinicsList.value = response.clinics!;
      }
    } catch (e) {
      print(" Error fetching clinics: $e");
      isLoadingClinics.value = false;
      return null;
    } finally {
      isLoadingClinics.value = false;
    }
    update();
    return response;
  }

  Future<bool> downloadBill(int billId) async {
    downloadingBills[billId] = true;

    try {
      var body = {
        "token": splashCtrl.token,
        "bill_id": billId,
        "type": "download",
      };

      final response = await BillsRepo().getBillItems(body);

      if (response is List<int>) {
        final success = await _saveFileToDevice(response, billId);
        downloadingBills[billId] = false;
        return success;
      } else if (response is String) {
        downloadingBills[billId] = false;
        return true;
      } else {
        downloadingBills[billId] = false;
        return false;
      }
    } catch (e) {
      print(" Error downloading bill: $e");
      downloadingBills[billId] = false;
      return false;
    }
  }

  Future<bool> _saveFileToDevice(List<int> fileBytes, int billId) async {
    try {
      Directory? directory;

      if (Platform.isAndroid) {
        final storageStatus = await Permission.storage.status;
        if (storageStatus.isDenied || storageStatus.isPermanentlyDenied) {
          final status = await Permission.storage.request();
          if (!status.isGranted) {
            print(
              " Storage permission not granted, will use app-specific directory",
            );
          }
        }
        try {
          final manageStorageStatus =
              await Permission.manageExternalStorage.status;
          if (manageStorageStatus.isDenied) {
            await Permission.manageExternalStorage.request();
          }
        } catch (e) {
          print(" manageExternalStorage not available: $e");
        }
        try {
          directory = await getExternalStorageDirectory();
          if (directory != null) {
            directory = Directory('${directory.path}/Download');
            if (!await directory.exists()) {
              await directory.create(recursive: true);
            }
            print(" Using app-specific Downloads directory");
          } else {
            directory = await getApplicationDocumentsDirectory();
            print(" Using app documents directory");
          }
        } catch (e) {
          print("Error accessing external storage: $e");
          directory = await getApplicationDocumentsDirectory();
        }
      } else if (Platform.isIOS) {
        directory = await getApplicationDocumentsDirectory();
      } else {
        directory = await getApplicationDocumentsDirectory();
      }
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'bill_${billId}_$timestamp.pdf';
      final filePath = '${directory.path}/$fileName';

      final file = File(filePath);
      await file.writeAsBytes(fileBytes);

      print("File saved to: $filePath");

      if (await file.exists()) {
        try {
          final result = await OpenFile.open(filePath);
          if (result.type != ResultType.done) {
            print("Could not open file: ${result.message}");
          }
        } catch (e) {
          print("Error opening file: $e");
        }
      }

      return true;
    } catch (e) {
      print(" Error saving file to device: $e");
      return false;
    }
  }

  Future<Map<String, dynamic>?> emailBill(int billId, String email) async {
    var body = {
      "token": splashCtrl.token,
      "bill_id": billId,
      "type": "email",
      "email": email,
    };

    try {
      final response = await BillsRepo().getBillItems(body);

      if (response is String) {
        return {
          "success": true,
          "message": "Bill sent via email successfully",
          "data": response,
        };
      } else if (response is Map<String, dynamic>) {
        return response;
      } else {
        return {"success": false, "message": "Unexpected response type"};
      }
    } catch (e) {
      print(" Error emailing bill: $e");
      return null;
    }
  }

  Future<DetailedBillViewResponse?> getBillForPrint(int billId) async {
    isLoadingDetailedBill.value = true;
    DetailedBillViewResponse? response;
    var body = {
      "token": splashCtrl.token,
      "bill_id": billId,
      "type": "download",
    };

    try {
      response = await BillsRepo().getDetailedBillViewForPrint(body);
      detailedBillResponse.value = response;
    } catch (e) {
      print(" Error fetching bill for print: $e");
      isLoadingDetailedBill.value = false;
      return null;
    } finally {
      isLoadingDetailedBill.value = false;
    }
    update();
    return response;
  }

  Future<Map<String, dynamic>?> previewInvoice({
    required int billId,
    required int paymentId,
    required String type,
    String? email,
  }) async {
    var body = {
      "token": splashCtrl.token,
      "bill_id": billId,
      "payment_id": paymentId,
      "type": type,
    };
    if (email != null && email.isNotEmpty) {
      body["email"] = email;
    }

    try {
      final response = await BillsRepo().previewInvoice(body);
      if (response == null) {
        return {
          "success": false,
          "message": type == "email"
              ? "Failed to send invoice via email. Please check if the endpoint is available."
              : "Failed to process invoice request. Please try again later.",
        };
      }
      if (response is String) {
        return {
          "success": true,
          "message": type == "download"
              ? "Invoice downloaded successfully"
              : type == "email"
              ? "Invoice sent via email successfully"
              : "Invoice preview loaded successfully",
          "data": response,
        };
      } else if (response is Map<String, dynamic>) {
        if (response.containsKey('error') || response.containsKey('message')) {
          return {
            "success": false,
            "message":
                response['error']?.toString() ??
                response['message']?.toString() ??
                "Failed to process invoice request",
          };
        }
        return response;
      } else {
        return {"success": false, "message": "Unexpected response type"};
      }
    } catch (e) {
      print(" Error previewing invoice: $e");
      return {
        "success": false,
        "message": type == "email"
            ? "Failed to send invoice via email: ${e.toString()}"
            : "Failed to process invoice request: ${e.toString()}",
      };
    }
  }

  Future<bool> previewInvoiceDownload({
    required int billId,
    required int paymentId,
  }) async {
    downloadingBills[billId] = true;

    try {
      var body = {
        "token": splashCtrl.token,
        "bill_id": billId,
        "payment_id": paymentId,
        "type": "download",
      };

      final response = await BillsRepo().previewInvoice(body);
      if (response is List<int>) {
        final success = await _saveFileToDevice(response, billId);
        downloadingBills[billId] = false;
        return success;
      } else if (response is String) {
        downloadingBills[billId] = false;
        return true;
      } else {
        downloadingBills[billId] = false;
        return false;
      }
    } catch (e) {
      print(" Error downloading invoice: $e");
      downloadingBills[billId] = false;
      return false;
    }
  }
}
