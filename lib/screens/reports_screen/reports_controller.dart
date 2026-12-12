import 'dart:io';

import 'package:atidi_patient/models/reports_model/report_response.dart';
import 'package:atidi_patient/models/reports_model/treatment_response.dart';
import 'package:atidi_patient/models/reports_model/medication_response.dart';
import 'package:atidi_patient/models/reports_model/files_response.dart';
import 'package:atidi_patient/repo/reports_repo.dart';
import 'package:atidi_patient/utils/base_controller.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/toast_utils.dart';
import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:permission_handler/permission_handler.dart';

class ReportsController extends BaseController {
  final RxList<UserExamination> examinationsResponse = <UserExamination>[].obs;
  final RxBool isLoadingReports = false.obs;
  final RxList<Treatment> treatmentsResponse = <Treatment>[].obs;
  final RxBool isLoadingTreatments = false.obs;
  final RxList<MedicationData> medicationsResponse = <MedicationData>[].obs;
  final RxBool isLoadingMedications = false.obs;
  final RxList<FilesData> xRaysResponse = <FilesData>[].obs;
  final RxBool isLoadingXRays = false.obs;
  final RxList<FilesData> documentsResponse = <FilesData>[].obs;
  final RxBool isLoadingDocuments = false.obs;
  final RxMap<String, bool> downloadingMedications = <String, bool>{}.obs;
  final RxMap<String, bool> sendingEmailMedications = <String, bool>{}.obs;
  final RxMap<int, bool> downloadingReports = <int, bool>{}.obs;
  final RxMap<int, bool> viewingReports = <int, bool>{}.obs;

  Future<ReportsResponse?> getAllExaminations({DateTime? date}) async {
    if (isLoadingReports.value) {
      print("Already fetching appointments, skipping duplicate call");
      return null;
    }

    isLoadingReports.value = true;
    ReportsResponse? response;
    var body = <String, dynamic>{"token": splashCtrl.token};
    if (date != null) {
      body["date"] =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    }
    try {
      response = await ReportsRepo().getAllExaminations(body);
      examinationsResponse.value = response?.userExaminations ?? [];
    } catch (e) {
      print(" Error fetching examinations: $e");
      isLoadingReports.value = false;
      return null;
    } finally {
      isLoadingReports.value = false;
    }
    update();
    return response;
  }

  Future<TreatmentResponse?> getAllTreatments({DateTime? date}) async {
    if (isLoadingTreatments.value) {
      print("Already fetching treatments, skipping duplicate call");
      return null;
    }

    isLoadingTreatments.value = true;
    TreatmentResponse? response;
    var body = <String, dynamic>{"token": splashCtrl.token};
    if (date != null) {
      body["date"] =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    }
    try {
      response = await ReportsRepo().getAllTreatments(body);
      if (response?.currentTreatments != null) {
        treatmentsResponse.value = response?.currentTreatments ?? [];
      } else {
        treatmentsResponse.value = <Treatment>[];
      }
    } catch (e) {
      print(" Error fetching treatments: $e");
      isLoadingTreatments.value = false;
      return null;
    } finally {
      isLoadingTreatments.value = false;
    }
    update();
    return response;
  }

  Future<MedicationsResponse?> getAllMedications({DateTime? date}) async {
    if (isLoadingMedications.value) {
      print("Already fetching medications, skipping duplicate call");
      return null;
    }

    isLoadingMedications.value = true;
    MedicationsResponse? response;
    var body = <String, dynamic>{"token": splashCtrl.token};
    if (date != null) {
      body["date"] =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    }
    try {
      response = await ReportsRepo().getAllMedications(body);
      medicationsResponse.value = response?.data ?? [];
    } catch (e) {
      print(" Error fetching medications: $e");
      isLoadingMedications.value = false;
      return null;
    } finally {
      isLoadingMedications.value = false;
    }
    update();
    return response;
  }

  Future<FilesResponse?> getXRays() async {
    if (isLoadingXRays.value) {
      print("Already fetching X-Rays, skipping duplicate call");
      return null;
    }

    isLoadingXRays.value = true;
    FilesResponse? response;
    var body = {"token": splashCtrl.token, "type": "x-ray"};
    try {
      response = await ReportsRepo().getReports(body);
      xRaysResponse.value = response?.data ?? [];
    } catch (e) {
      print(" Error fetching X-Rays: $e");
      isLoadingXRays.value = false;
      return null;
    } finally {
      isLoadingXRays.value = false;
    }
    update();
    return response;
  }

  Future<FilesResponse?> getDocuments() async {
    if (isLoadingDocuments.value) {
      print("Already fetching Documents, skipping duplicate call");
      return null;
    }

    isLoadingDocuments.value = true;
    FilesResponse? response;
    var body = {"token": splashCtrl.token, "type": "file"};
    try {
      response = await ReportsRepo().getReports(body);
      documentsResponse.value = response?.data ?? [];
    } catch (e) {
      print(" Error fetching Documents: $e");
      isLoadingDocuments.value = false;
      return null;
    } finally {
      isLoadingDocuments.value = false;
    }
    update();
    return response;
  }

  Future<bool> deleteReport(int reportId) async {
    var body = {"token": splashCtrl.token, "id": reportId};
    try {
      final success = await ReportsRepo().deleteReport(body);
      if (success == true) {
        documentsResponse.removeWhere((doc) => doc.id == reportId);
        xRaysResponse.removeWhere((xray) => xray.id == reportId);
        update();
        return true;
      }
      return false;
    } catch (e) {
      print(" Error deleting report: $e");
      return false;
    }
  }

  Future<bool> sendEmailMedications({
    required int appointmentId,
    required int? treatmentId,
    required String createdAt,
    required int billGeneratedStatus,
    required String action,
    String? email,
  }) async {
    final compositeKey = '${appointmentId}_$createdAt';

    if (action == 'download') {
      downloadingMedications[compositeKey] = true;
    } else if (action == 'email') {
      sendingEmailMedications[compositeKey] = true;
    }

    try {
      var body = {
        "token": splashCtrl.token,
        "appointment_id": appointmentId,
        "treatment_id": treatmentId ?? 0,
        "created_at": createdAt,
        "bill_generated_status": billGeneratedStatus,
        "action": action,
      };
      if (email != null && email.isNotEmpty) {
        body["email"] = email;
      }
      // print("body1234567: $body");

      final response = await ReportsRepo().sendEmailMedications(body);

      if (action == 'download' && response is List<int>) {
        final success = await _saveFileToDevice(
          response,
          appointmentId,
          showSaveLocation: true,
        );
        downloadingMedications[compositeKey] = false;
        return success;
      }

      if (action == 'download') {
        downloadingMedications[compositeKey] = false;
      } else if (action == 'email') {
        sendingEmailMedications[compositeKey] = false;
      }
      return response == true;
    } catch (e) {
      print(" Error sending email medications: $e");
      if (action == 'download') {
        downloadingMedications[compositeKey] = false;
      } else if (action == 'email') {
        sendingEmailMedications[compositeKey] = false;
      }
      return false;
    }
  }

  String _detectFileType(List<int> fileBytes) {
    if (fileBytes.isEmpty) return 'pdf';

    if (fileBytes.length >= 4) {
      final header = String.fromCharCodes(fileBytes.take(4));
      if (header == '%PDF') {
        return 'pdf';
      }
    }

    if (fileBytes.length >= 3 &&
        fileBytes[0] == 0xFF &&
        fileBytes[1] == 0xD8 &&
        fileBytes[2] == 0xFF) {
      return 'jpg';
    }

    if (fileBytes.length >= 4 &&
        fileBytes[0] == 0x89 &&
        fileBytes[1] == 0x50 &&
        fileBytes[2] == 0x4E &&
        fileBytes[3] == 0x47) {
      return 'png';
    }

    return 'pdf';
  }

  Future<bool> _saveFileToDevice(
    List<int> fileBytes,
    int appointmentId, {
    required bool showSaveLocation,
  }) async {
    try {
      final fileType = _detectFileType(fileBytes);
      final isImage = fileType == 'jpg' || fileType == 'png';

      Directory? directory;

      if (Platform.isAndroid) {
        if (isImage) {
          try {
            final picturesDir = Directory('/storage/emulated/0/Pictures');
            if (await picturesDir.exists() ||
                await Permission.storage.isGranted ||
                await Permission.manageExternalStorage.isGranted) {
              directory = picturesDir;
              if (!await directory.exists()) {
                await directory.create(recursive: true);
              }
              print(" Using public Pictures directory (Gallery)");
            } else {
              final storageStatus = await Permission.storage.status;
              if (storageStatus.isDenied || storageStatus.isPermanentlyDenied) {
                final status = await Permission.storage.request();
                if (status.isGranted) {
                  directory = picturesDir;
                  if (!await directory.exists()) {
                    await directory.create(recursive: true);
                  }
                  print(
                    " Using public Pictures directory after permission grant",
                  );
                }
              }
            }
          } catch (e) {
            print(" Error accessing public Pictures: $e");
          }

          if (directory == null) {
            try {
              directory = await getExternalStorageDirectory();
              if (directory != null) {
                directory = Directory('${directory.path}/Pictures');
                if (!await directory.exists()) {
                  await directory.create(recursive: true);
                }
                print(" Using app-specific Pictures directory");
              } else {
                directory = await getApplicationDocumentsDirectory();
                print(" Using app documents directory for images");
              }
            } catch (e) {
              print(" Error accessing external storage for images: $e");
              directory = await getApplicationDocumentsDirectory();
            }
          }
        } else {
          try {
            directory = await getExternalStorageDirectory();
            if (directory != null) {
              directory = Directory('${directory.path}/Download');
              if (!await directory.exists()) {
                await directory.create(recursive: true);
              }
              print(" Using app-specific Downloads directory");
            }
          } catch (e) {
            print("Error accessing app external storage: $e");
          }
          if (directory == null) {
            try {
              final storageStatus = await Permission.storage.status;
              PermissionStatus permissionStatus = storageStatus;

              if (storageStatus.isDenied) {
                permissionStatus = await Permission.storage.request();
              }

              if (permissionStatus.isGranted ||
                  await Permission.manageExternalStorage.isGranted) {
                final downloadsDir = Directory('/storage/emulated/0/Download');
                if (await downloadsDir.exists()) {
                  directory = downloadsDir;
                  print(" Using public Downloads directory");
                } else {
                  // Try to create it
                  try {
                    await downloadsDir.create(recursive: true);
                    directory = downloadsDir;
                    print("Created and using public Downloads directory");
                  } catch (createError) {
                    print("Could not create public Downloads: $createError");
                  }
                }
              }
            } catch (e) {
              print("Error accessing public Downloads: $e");
            }
          }

          // Final fallback: Use app documents directory
          if (directory == null) {
            try {
              directory = await getApplicationDocumentsDirectory();
              print("Using app documents directory");
            } catch (e) {
              print("Error accessing documents directory: $e");
            }
          }
        }
      } else if (Platform.isIOS) {
        directory = await getApplicationDocumentsDirectory();
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      if (directory == null) {
        print(" No directory available for saving file");
        return false;
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = isImage
          ? 'prescription_${appointmentId}_$timestamp.$fileType'
          : 'prescription_${appointmentId}_$timestamp.pdf';
      String filePath = '${directory.path}/$fileName';

      try {
        final file = File(filePath);
        await file.writeAsBytes(fileBytes);
        print(" File saved to: $filePath");
      } catch (writeError) {
        print(" Error writing file: $writeError");
        try {
          final fallbackDir = await getApplicationDocumentsDirectory();
          filePath = '${fallbackDir.path}/$fileName';
          final fallbackFile = File(filePath);
          await fallbackFile.writeAsBytes(fileBytes);
          print("File saved to fallback location: $filePath");
        } catch (fallbackError) {
          print(" Fallback save also failed: $fallbackError");
          return false;
        }
      }

      final file = File(filePath);

      if (await file.exists()) {
        var openFailed = false;
        try {
          final result = await OpenFile.open(filePath);
          if (result.type != ResultType.done) {
            print("Could not open file: ${result.message}");
            openFailed = true;
          } else {
            print("File opened successfully");
          }
        } catch (e) {
          print(" Error opening file: $e");
          openFailed = true;
        }

        if (showSaveLocation) {
          successToast(
            message: isImage
                ? 'Image saved to Gallery'
                : 'File downloaded successfully',
          );
        } else if (openFailed) {
          Get.snackbar(
            isImage ? 'Image Saved to Gallery' : 'File Downloaded',
            isImage ? 'Image saved to gallery' : 'File saved to: $filePath',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 3),
          );
        }
      } else {
        print(" File does not exist after saving");
        return false;
      }

      return true;
    } catch (e) {
      print(" Error saving file to device: $e");
      return false;
    }
  }

  Future<bool> downloadReport(int reportId, {bool isViewing = false}) async {
    if (isViewing) {
      viewingReports[reportId] = true;
    } else {
      downloadingReports[reportId] = true;
    }

    try {
      var body = {"token": splashCtrl.token, "id": reportId};
      // print("Download Report Body: $body");

      final response = await ReportsRepo().downloadReport(body);
      // print("Download Report Response type: ${response.runtimeType}");

      if (response is List<int>) {
        final success = await _saveFileToDevice(
          response,
          reportId,
          showSaveLocation: !isViewing,
        );
        if (isViewing) {
          viewingReports[reportId] = false;
        } else {
          downloadingReports[reportId] = false;
        }
        return success;
      } else if (response is String) {
        if (isViewing) {
          viewingReports[reportId] = false;
        } else {
          downloadingReports[reportId] = false;
        }
        return true;
      } else {
        if (isViewing) {
          viewingReports[reportId] = false;
        } else {
          downloadingReports[reportId] = false;
        }
        return false;
      }
    } catch (e) {
      print(" Error downloading report: $e");
      if (isViewing) {
        viewingReports[reportId] = false;
      } else {
        downloadingReports[reportId] = false;
      }
      return false;
    }
  }

  Future<Map<String, dynamic>?> uploadReport({
    required String title,
    required String filePath,
    String fileType = "file",
  }) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return {"success": false, "message": "File not found"};
      }

      final formData = dio.FormData.fromMap({
        "title": title,
        "file_type": fileType,
        "file": await dio.MultipartFile.fromFile(
          filePath,
          filename: file.path.split('/').last,
        ),
      });

      // print(
      //   " Upload Report FormData keys: ${formData.fields.map((e) => e.key)}",
      // );

      final response = await ReportsRepo().uploadReport(
        formData,
        token: splashCtrl.token,
      );
      return response;
    } catch (e) {
      print(" Error uploading report: $e");
      return {"success": false, "message": "Failed to upload report: $e"};
    }
  }
}
