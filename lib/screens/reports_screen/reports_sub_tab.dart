import 'package:atidi_patient/models/reports_model/files_response.dart';
import 'package:atidi_patient/utils/assets.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/toast_utils.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:atidi_patient/widgets/confirmation_dialog.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class ReportsSubTab extends StatelessWidget {
  ReportsSubTab({super.key});

  final RxInt _selectedSubTab = 0.obs;
  final RxBool _hasInitialized = false.obs;

  @override
  Widget build(BuildContext context) {
    if (!_hasInitialized.value) {
      _hasInitialized.value = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (reportsCtrl.xRaysResponse.isEmpty &&
            !reportsCtrl.isLoadingXRays.value) {
          reportsCtrl.getXRays();
        }
      });
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          child: Obx(
            () => Row(
              children: [
                Expanded(
                  flex: 1,
                  child: GestureDetector(
                    onTap: () {
                      _selectedSubTab.value = 0;
                      if (reportsCtrl.xRaysResponse.isEmpty &&
                          !reportsCtrl.isLoadingXRays.value) {
                        reportsCtrl.getXRays();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 10,
                      ),
                      decoration: BoxDecoration(
                        color: _selectedSubTab.value == 0
                            ? AppColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(
                          color: _selectedSubTab.value == 0
                              ? Colors.transparent
                              : AppColors.textQuaternary,
                          width: 0.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'X-Rays',
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _selectedSubTab.value == 0
                                ? AppColors.surface
                                : AppColors.textQuaternary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  flex: 1,
                  child: GestureDetector(
                    onTap: () {
                      _selectedSubTab.value = 1;
                      if (reportsCtrl.documentsResponse.isEmpty &&
                          !reportsCtrl.isLoadingDocuments.value) {
                        reportsCtrl.getDocuments();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 10,
                      ),
                      decoration: BoxDecoration(
                        color: _selectedSubTab.value == 1
                            ? AppColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(
                          color: _selectedSubTab.value == 1
                              ? Colors.transparent
                              : AppColors.textQuaternary,
                          width: 0.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Documents',
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _selectedSubTab.value == 1
                                ? AppColors.surface
                                : AppColors.textQuaternary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () {
                    _showUploadDialog(context);
                  },
                  child: Container(
                    width: 120,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.file_upload_outlined,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              'Upload File',
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Obx(
          () => Expanded(
            child: _selectedSubTab.value == 0
                ? _buildXRaysContent()
                : _selectedSubTab.value == 1
                ? _buildDocumentsContent()
                : _buildUploadFileContent(),
          ),
        ),
      ],
    );
  }

  Widget _buildXRaysContent() {
    return Obx(() {
      final isLoading = reportsCtrl.isLoadingXRays.value;
      final xRays = reportsCtrl.xRaysResponse;

      if (isLoading && xRays.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (xRays.isEmpty) {
        return Center(
          child: Text(
            'No X-Rays found.',
            style: AppTextStyles.roboto.copyWith(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        );
      }

      return ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: xRays.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final xRay = xRays[index];
          return _ReportCard(
            fileData: xRay,
            test: xRay.title ?? 'X-Ray',
            badgeType: 'X-Ray',
            appointmentId: xRay.aptId ?? '',
            date: xRay.createdAt ?? '',
            doctorName: xRay.doctor?.user?.fullName ?? '-',
          );
        },
      );
    });
  }

  Widget _buildDocumentsContent() {
    return Obx(() {
      final isLoading = reportsCtrl.isLoadingDocuments.value;
      final documents = reportsCtrl.documentsResponse;

      if (isLoading && documents.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (documents.isEmpty) {
        return Center(
          child: Text(
            'No documents found.',
            style: AppTextStyles.roboto.copyWith(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        );
      }

      return ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: documents.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final document = documents[index];
          return _ReportCard(
            fileData: document,
            test: document.title ?? 'Document',
            badgeType: 'Document',
            appointmentId: document.aptId ?? '',
            date: document.createdAt ?? '',
            doctorName: document.doctor?.user?.fullName ?? '-',
          );
        },
      );
    });
  }

  Widget _buildUploadFileContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.upload_file, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'Upload Files',
            style: AppTextStyles.roboto.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Select files to upload',
            style: AppTextStyles.roboto.copyWith(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  void _showUploadDialog(BuildContext context) {
    final TextEditingController fileNameController = TextEditingController();
    final RxString selectedFileName = ''.obs;
    final RxString selectedFilePath = ''.obs;
    final RxString documentType = 'Document'.obs;
    final ImagePicker imagePicker = ImagePicker();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and Close Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Upload File',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(dialogContext).pop(),
                      child: Icon(Icons.close, size: 24, color: Colors.black54),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // File Name Input
                Text(
                  'File Name *',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: fileNameController,
                  decoration: InputDecoration(
                    hintText: 'File Name',
                    hintStyle: AppTextStyles.roboto.copyWith(
                      color: Colors.grey.shade400,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppColors.primary),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Upload File Input
                Text(
                  'Upload File *',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => GestureDetector(
                    onTap: () async {
                      // Show options for image or file picker
                      final source = await showModalBottomSheet<ImageSource>(
                        context: context,
                        builder: (context) => SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  leading: Icon(Icons.photo_library),
                                  title: Text('Choose from Gallery'),
                                  onTap: () => Navigator.pop(
                                    context,
                                    ImageSource.gallery,
                                  ),
                                ),
                                ListTile(
                                  leading: Icon(Icons.folder),
                                  title: Text('Choose File'),
                                  onTap: () => Navigator.pop(
                                    context,
                                    ImageSource.camera,
                                  ),
                                ),
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).padding.bottom *
                                      0.5,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );

                      if (source == ImageSource.gallery) {
                        try {
                          final XFile? image = await imagePicker.pickImage(
                            source: ImageSource.gallery,
                            imageQuality: 85,
                          );
                          if (image != null) {
                            selectedFilePath.value = image.path;
                            selectedFileName.value = image.name;
                          }
                        } catch (e) {
                          print('Error picking image: $e');
                          warningToast(
                            message:
                                'Failed to pick image. Please grant permission and try again.',
                          );
                        }
                      } else if (source == ImageSource.camera) {
                        try {
                          FilePickerResult? result = await FilePicker.platform
                              .pickFiles(
                                type: FileType.custom,
                                allowedExtensions: [
                                  'pdf',
                                  'jpg',
                                  'jpeg',
                                  'png',
                                ],
                                allowMultiple: false,
                              );
                          if (result != null &&
                              result.files.single.path != null) {
                            selectedFilePath.value = result.files.single.path!;
                            selectedFileName.value = result.files.single.name;
                          }
                        } catch (e) {
                          print('Error picking file: $e');
                          warningToast(
                            message: 'Failed to pick file. Please try again.',
                          );
                        }
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          ElevatedButton(
                            onPressed: null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey.shade100,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            child: Text(
                              'Choose File',
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              selectedFileName.value.isEmpty
                                  ? 'No file chosen'
                                  : selectedFileName.value,
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 14,
                                color: selectedFileName.value.isEmpty
                                    ? Colors.grey.shade400
                                    : Colors.black87,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Only PDF, JPG, JPEG, PNG files are allowed.',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 12,
                    color: AppColors.error,
                  ),
                ),
                const SizedBox(height: 20),

                // Document Type Dropdown
                Text(
                  'Document Type',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: documentType.value,
                        isExpanded: true,
                        icon: Icon(Icons.keyboard_arrow_down),
                        items: ['Document', 'X-Ray'].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(
                              value,
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            documentType.value = newValue;
                          }
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: AppColors.border),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: Text(
                        'Cancel',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    ElevatedButton(
                      onPressed: () async {
                        if (fileNameController.text.trim().isEmpty) {
                          warningToast(message: 'Please enter a file name');
                          return;
                        }
                        if (selectedFilePath.value.isEmpty) {
                          warningToast(message: 'Please select a file');
                          return;
                        }

                        // Upload file
                        Navigator.of(dialogContext).pop();
                        loaderController.showLoader();

                        try {
                          final fileType = documentType.value == 'X-Ray'
                              ? 'x-ray'
                              : 'file';
                          final response = await reportsCtrl.uploadReport(
                            title: fileNameController.text.trim(),
                            filePath: selectedFilePath.value,
                            fileType: fileType,
                          );
                          loaderController.hideLoader();

                          if (response != null && response['success'] == true) {
                            successToast(
                              message:
                                  response['message']?.toString() ??
                                  'File uploaded successfully',
                            );
                            // Refresh the appropriate list
                            if (documentType.value == 'X-Ray') {
                              await reportsCtrl.getXRays();
                            } else {
                              await reportsCtrl.getDocuments();
                            }
                            // Switch to the appropriate tab
                            _selectedSubTab.value =
                                documentType.value == 'X-Ray' ? 0 : 1;
                          } else {
                            warningToast(
                              message:
                                  response?['message']?.toString() ??
                                  'Failed to upload file',
                            );
                          }
                        } catch (e) {
                          loaderController.hideLoader();
                          warningToast(message: 'Error uploading file: $e');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Upload',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ReportCard extends StatelessWidget {
  final FilesData? fileData;
  final String test;
  final String badgeType;
  final String appointmentId;
  final String date;
  final String doctorName;

  const _ReportCard({
    this.fileData,
    required this.test,
    required this.badgeType,
    required this.appointmentId,
    required this.date,
    required this.doctorName,
  });

  String _getImageUrl(String? filePath) {
    if (filePath == null || filePath.isEmpty) {
      return '';
    }
    if (filePath.startsWith('http://') || filePath.startsWith('https://')) {
      return filePath;
    }
    return '${splashCtrl.s3BucketLink.value}$filePath';
  }

  void _handleDownload(BuildContext context) async {
    if (fileData?.id == null) {
      warningToast(message: 'Report ID not available');
      return;
    }

    final reportId = fileData!.id!;

    try {
      final success = await reportsCtrl.downloadReport(reportId);

      if (success) {
        successToast(message: 'Report downloaded successfully');
      } else {
        warningToast(message: 'Failed to download report');
      }
    } catch (e) {
      warningToast(message: 'Error downloading report: $e');
    }
  }

  void _showDeleteConfirmation(BuildContext context, int reportId) {
    ConfirmationDialog.show(
      context: context,
      title: 'Delete Document',
      message: 'Are you sure you want to delete this document?',
      confirmText: 'Delete',
      cancelText: 'Cancel',
      confirmButtonColor: AppColors.error,
      onConfirm: () async {
        final success = await reportsCtrl.deleteReport(reportId);
        if (success) {
          successToast(message: 'Document deleted successfully');
        } else {
          warningToast(message: 'Failed to delete document');
        }
      },
    );
  }

  bool _isImageFile(FilesData fileData) {
    final filePath = fileData.filePath ?? '';
    final fileType = fileData.fileType?.toLowerCase() ?? '';
    if (fileType == 'x-ray') {
      return true;
    }

    final lowerPath = filePath.toLowerCase();
    if (lowerPath.endsWith('.jpg') ||
        lowerPath.endsWith('.jpeg') ||
        lowerPath.endsWith('.png')) {
      return true;
    }

    return false;
  }

  Future<void> _handleViewFile(BuildContext context, FilesData fileData) async {
    if (_isImageFile(fileData)) {
      _showImagePopup(context, fileData);
    } else {
      await _downloadAndOpenPdf(context, fileData);
    }
  }

  Future<void> _downloadAndOpenPdf(
    BuildContext context,
    FilesData fileData,
  ) async {
    if (fileData.id == null) {
      warningToast(message: 'Report ID not available');
      return;
    }

    try {
      loaderController.showLoader();
      final success = await reportsCtrl.downloadReport(
        fileData.id!,
        isViewing: true,
      );
      loaderController.hideLoader();

      if (success) {
        successToast(message: 'Document opened successfully');
      } else {
        warningToast(message: 'Failed to open document');
      }
    } catch (e) {
      loaderController.hideLoader();
      warningToast(message: 'Error opening document: $e');
    }
  }

  void _showImagePopup(BuildContext context, FilesData fileData) {
    final imageUrl = _getImageUrl(fileData.filePath);
    if (imageUrl.isEmpty) return;

    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.8),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  width: double.infinity,
                  imageUrl,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(child: CircularProgressIndicator());
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Text(
                        "Failed to load image",
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  },
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 20, color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateForDisplay(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    try {
      final date = DateTime.parse(dateString);
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  String _getFileTypeTag() {
    if (fileData == null) return badgeType == 'X-Ray' ? 'Image' : 'Pdf';
    if (_isImageFile(fileData!)) {
      return 'Image';
    }
    return 'Pdf';
  }

  Color _getIconColor() {
    return badgeType == 'X-Ray' ? AppColors.success : AppColors.primary;
  }

  Color _getViewButtonColor() {
    return badgeType == 'X-Ray'
        ? AppColors.success.withOpacity(0.1)
        : AppColors.primary.withOpacity(0.1);
  }

  Color _getBadgeColor() {
    return badgeType == 'X-Ray'
        ? AppColors.success.withOpacity(0.1)
        : AppColors.primary.withOpacity(0.1);
  }

  Color _getBadgeTextColor() {
    return badgeType == 'X-Ray' ? AppColors.success : AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final isImage = fileData != null && _isImageFile(fileData!);
    final iconColor = _getIconColor();
    final viewButtonColor = _getViewButtonColor();
    final badgeColor = _getBadgeColor();
    final badgeTextColor = _getBadgeTextColor();
    final fileTypeTag = _getFileTypeTag();
    final formattedDate = _formatDateForDisplay(date);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Colored Icon on the left
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isImage ? Icons.image_outlined : Icons.description_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            test.substring(0, 1).toUpperCase() +
                                test.substring(1),
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 14,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                formattedDate,
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        fileTypeTag,
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: badgeTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              if (doctorName.isNotEmpty && doctorName != '-') ...[
                Expanded(
                  child: Row(
                    children: [
                      Image.asset(AppImages.stethoscope, width: 14, height: 14),
                      const SizedBox(width: 4),
                      Text(
                        doctorName,
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (appointmentId.isNotEmpty) ...[
                Text(
                  'ID : ',
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  appointmentId,
                  style: AppTextStyles.roboto.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // View Button
              Obx(() {
                final isViewing =
                    reportsCtrl.viewingReports[fileData?.id ?? 0] ?? false;
                return GestureDetector(
                  onTap: isViewing
                      ? null
                      : () {
                          if (fileData?.filePath != null &&
                              fileData!.filePath!.isNotEmpty) {
                            _handleViewFile(context, fileData!);
                          }
                        },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: viewButtonColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isViewing)
                          SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                iconColor,
                              ),
                            ),
                          )
                        else
                          Icon(
                            Icons.visibility_outlined,
                            size: 16,
                            color: iconColor,
                          ),
                        if (!isViewing) const SizedBox(width: 4),
                        if (!isViewing)
                          Text(
                            'View',
                            style: AppTextStyles.roboto.copyWith(
                              color: iconColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Download Button
                  Obx(() {
                    final isDownloading =
                        reportsCtrl.downloadingReports[fileData?.id ?? 0] ??
                        false;
                    return GestureDetector(
                      onTap: isDownloading
                          ? null
                          : () {
                              _handleDownload(context);
                            },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isDownloading)
                              SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.grey.shade700,
                                  ),
                                ),
                              )
                            else
                              Icon(
                                Icons.file_download_outlined,
                                size: 16,
                                color: Colors.grey.shade700,
                              ),
                            if (!isDownloading) const SizedBox(width: 4),
                            if (!isDownloading)
                              Text(
                                'Download',
                                style: AppTextStyles.roboto.copyWith(
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(width: 8),
                  // Delete Button
                  if (fileData?.uploadedByRoleId == 7)
                    GestureDetector(
                      onTap: () {
                        if (fileData?.id != null) {
                          _showDeleteConfirmation(context, fileData!.id!);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE5E5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.delete_outline,
                              size: 16,
                              color: AppColors.error,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Delete',
                              style: AppTextStyles.roboto.copyWith(
                                color: AppColors.error,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
