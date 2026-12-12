import 'package:atidi_patient/screens/login_screen/login_screen.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:dio/dio.dart' hide FormData;
import 'package:dio/dio.dart' as dio show FormData;
import 'package:get/get.dart';
import 'dio_client.dart';

/// API Client wrapper for DioClient
/// Provides simplified access to HTTP methods
class ApiClient {
  final DioClient _dioClient = DioClient.instance;

  /// HTTP GET request
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    dynamic body,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dioClient.get<dynamic>(
        path,
        queryParameters: queryParameters,
        data: body,
        options: headers != null ? Options(headers: headers) : null,
      );
      if (response.statusCode == 401 && splashCtrl.isLogin) {
        loginCtrl.logoutAndClearAll();
        splashCtrl.changeLoginStatus(false);
        Get.offAll(LoginScreen());
      }
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// HTTP POST request
  Future<dynamic> post(
    String path,
    dynamic body, {
    Map<String, dynamic>? headers,
    bool disableRetry = false,
    bool disableCacheFallback = false,
    Duration? connectTimeout,
    Duration? sendTimeout,
    Duration? receiveTimeout,
  }) async {
    try {
      final options = Options(
        headers: headers,
        extra: {
          'disableRetry': disableRetry,
          'disableCacheFallback': disableCacheFallback,
        },
        connectTimeout: connectTimeout,
        sendTimeout: sendTimeout,
        receiveTimeout: receiveTimeout,
      );
      final response = await _dioClient.post<dynamic>(
        path,
        data: body,
        options: options,
      );
      if (response.statusCode == 401 && splashCtrl.isLogin) {
        loginCtrl.logoutAndClearAll();
        splashCtrl.changeLoginStatus(false);
        Get.offAll(LoginScreen());
      }
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// HTTP POST request for downloading files (returns bytes)
  Future<List<int>?> postDownload(
    String path,
    dynamic body, {
    Map<String, dynamic>? headers,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      final options = Options(
        headers: headers,
        responseType: ResponseType.bytes,
      );
      final response = await _dioClient.post<List<int>>(
        path,
        data: body,
        options: options,
        onReceiveProgress: onReceiveProgress,
      );
      if (response.statusCode == 401 && splashCtrl.isLogin) {
        loginCtrl.logoutAndClearAll();
        splashCtrl.changeLoginStatus(false);
        Get.offAll(LoginScreen());
      }
      if (response.statusCode == 200 && response.data != null) {
        return response.data;
      }
      return null;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Upload file with multipart form data
  Future<dynamic> uploadFile(
    String path,
    dio.FormData formData, {
    Map<String, dynamic>? headers,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final options = headers != null ? Options(headers: headers) : null;
      final response = await _dioClient.uploadFile<dynamic>(
        path,
        formData,
        options: options,
        onSendProgress: onSendProgress,
      );
      if (response.statusCode == 401 && splashCtrl.isLogin) {
        loginCtrl.logoutAndClearAll();
        splashCtrl.changeLoginStatus(false);
        Get.offAll(LoginScreen());
      }
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// HTTP PUT request
  Future<dynamic> put(String path, dynamic body) async {
    try {
      final response = await _dioClient.put<dynamic>(path, data: body);
      if (response.statusCode == 401 && splashCtrl.isLogin) {
        loginCtrl.logoutAndClearAll();
        splashCtrl.changeLoginStatus(false);
        Get.offAll(LoginScreen());
      }
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// HTTP PATCH request
  Future<dynamic> patch(String path, dynamic body) async {
    try {
      final response = await _dioClient.patch<dynamic>(path, data: body);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// HTTP DELETE request
  Future<dynamic> delete(String path, {dynamic body}) async {
    try {
      final response = await _dioClient.delete<dynamic>(path, data: body);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Handle DioException and return error message
  String _handleError(DioException error) {
    if (error.response != null) {
      final data = error.response?.data;
      if (data is Map && data.containsKey('message')) {
        return data['message'] as String;
      } else if (data is Map && data.containsKey('msg')) {
        return data['msg'] as String;
      } else if (data is Map && data.containsKey('error')) {
        return data['error'] as String;
      }
    }
    switch (error.type) {
      case DioExceptionType.connectionError:
        return 'Could not connect to the server. Check your connection and API URL.';
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The server took too long to respond. Please try again.';
      default:
        break;
    }
    return error.message ?? 'An error occurred';
  }
}

final ApiClient apiClient = ApiClient();
