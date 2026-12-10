import 'package:atidi_patient/api_service/api_client.dart';
import 'package:atidi_patient/models/reports_model/report_response.dart';
import 'package:atidi_patient/models/reports_model/treatment_response.dart';
import 'package:atidi_patient/models/reports_model/medication_response.dart';
import 'package:atidi_patient/models/reports_model/files_response.dart';
import 'package:dio/dio.dart' as dio;

class ReportsRepo {
  Future<ReportsResponse?> getAllExaminations(body) async {
    try {
      var response = await apiClient.get(
        '/api/patient/getallexaminations',
        body: body,
      );
      // print('Get All Examinations Response : $body');
      return ReportsResponse.fromJson(response);
    } catch (e) {
      print('Register Error : $e');
      return null;
    }
  }

  Future<TreatmentResponse?> getAllTreatments(body) async {
    try {
      var response = await apiClient.get(
        '/api/patient/getalltreatments',
        body: body,
      );
      return TreatmentResponse.fromJson(response);
    } catch (e) {
      print('Get All Treatments Error : $e');
      return null;
    }
  }

  Future<MedicationsResponse?> getAllMedications(body) async {
    try {
      var response = await apiClient.get(
        '/api/patient/getallmedications',
        body: body,
      );
      return MedicationsResponse.fromJson(response);
    } catch (e) {
      print('Get All Medications Error : $e');
      return null;
    }
  }

  Future<FilesResponse?> getReports(body) async {
    try {
      var response = await apiClient.post('/api/getreports', body);
      return FilesResponse.fromJson(response);
    } catch (e) {
      print('Get Reports Error : $e');
      return null;
    }
  }

  Future<bool?> deleteReport(body) async {
    try {
      var response = await apiClient.post('/api/report/delete', body);
      return response is bool ? response : response['success'] ?? false;
    } catch (e) {
      print('Delete Report Error : $e');
      return false;
    }
  }

  Future<dynamic> sendEmailMedications(body) async {
    final action = body is Map<String, dynamic> ? body['action'] : null;

    try {
      if (action == 'download') {
        final fileBytes = await apiClient.postDownload(
          '/api/patient/sendemail/medications',
          body,
        );
        return fileBytes;
      } else {
        var response = await apiClient.post(
          '/api/patient/sendemail/medications',
          body,
        );
        if (response is bool) {
          return response;
        } else if (response is Map<String, dynamic>) {
          return response['success'] ?? false;
        } else {
          return response != null;
        }
      }
    } catch (e, stackTrace) {
      print('Send Email Medications Error : $e');
      print('Send Email Medications Stack Trace : $stackTrace');
      return action == 'download' ? null : false;
    }
  }

  Future<dynamic> downloadReport(body) async {
    try {
      final fileBytes = await apiClient.postDownload(
        '/api/download-report',
        body,
      );
      return fileBytes;
    } catch (e) {
      print('Download Report Error : $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> uploadReport(
    dio.FormData formData, {
    String? token,
  }) async {
    try {
      // Add Bearer token in headers
      Map<String, dynamic>? headers;
      if (token != null && token.isNotEmpty) {
        headers = {'Authorization': 'Bearer $token'};
      }

      var response = await apiClient.uploadFile(
        '/api/addreports',
        formData,
        headers: headers,
      );
      if (response is Map<String, dynamic>) {
        return response;
      } else {
        return {"success": false, "message": "Unexpected response type"};
      }
    } catch (e) {
      print('Upload Report Error : $e');
      return {"success": false, "message": "Failed to upload report: $e"};
    }
  }
}
