import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DioClient {
  static DioClient? _instance;

  late Dio _dio;

  // Override for the target device, e.g. --dart-define=API_BASE_URL=https://api.example.com
  static const String _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: kDebugMode
        ? 'http://127.0.0.1:8000'
        : 'https://api.atidinricare.com',
  );

  static const Duration _connectTimeout = Duration(seconds: 30);
  static const Duration _receiveTimeout = Duration(seconds: 30);
  static const Duration _sendTimeout = Duration(seconds: 30);

  // Retry configuration
  static const int _maxRetries = 3;
  static const Duration _retryDelay = Duration(seconds: 2);

  // Cache configuration
  static const Duration _cacheDuration = Duration(minutes: 5);

  DioClient._() {
    _initializeDio();
  }

  /// Singleton instance
  static DioClient get instance {
    _instance ??= DioClient._();
    return _instance!;
  }

  /// Get the Dio instance
  Dio get dio => _dio;

  void _initializeDio() {
    _dio = Dio();

    // Base configuration
    _dio.options = BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: _connectTimeout,
      receiveTimeout: _receiveTimeout,
      sendTimeout: _sendTimeout,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      validateStatus: (status) {
        return status != null && status < 500;
      },
    );

    // Add interceptors
    _addInterceptors();
  }

  /// Add all interceptors to Dio
  void _addInterceptors() {
    // Logging interceptor
    // if (kDebugMode) {
    //   _dio.interceptors.add(
    //     LogInterceptor(
    //       requestBody: true,
    //       responseBody: true,
    //       requestHeader: true,
    //       responseHeader: true,
    //       error: true,
    //       logPrint: (obj) => debugPrint('DIO LOG: $obj'),
    //     ),
    //   );
    // }

    // Request interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          await _onRequest(options);
          handler.next(options);
        },
        onResponse: (response, handler) async {
          await _onResponse(response);
          handler.next(response);
        },
        onError: (error, handler) async {
          final result = await _onError(error);
          if (result != null) {
            handler.resolve(result);
          } else {
            handler.next(error);
          }
        },
      ),
    );

    // Retry interceptor
    _dio.interceptors.add(
      RetryInterceptor(
        dio: _dio,
        logPrint: null, // kDebugMode ? debugPrint : null,
        retries: _maxRetries,
        retryDelays: List.generate(
          _maxRetries,
          (index) => _retryDelay * (index + 1),
        ),
      ),
    );
  }

  /// Handle request before sending
  Future<void> _onRequest(RequestOptions options) async {
    final hasExplicitAuthorization = options.headers.keys.any(
      (key) => key.toLowerCase() == 'authorization',
    );
    if (!hasExplicitAuthorization) {
      final token = await _getAuthToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    // Add request ID for tracking
    options.headers['X-Request-ID'] = DateTime.now().millisecondsSinceEpoch
        .toString();

    // Log request details
    if (kDebugMode) {
      debugPrint('REQUEST: ${options.method} ${options.uri}');
    }
  }

  /// Handle response after receiving
  Future<void> _onResponse(Response response) async {
    if (kDebugMode) {
      debugPrint(
        'RESPONSE: ${response.statusCode} ${response.requestOptions.uri}',
      );
      if (response.statusCode != 200) {
        debugPrint('RESPONSE DATA: ${jsonEncode(response.data)}');
      }
    }

    // Cache successful responses
    if (response.statusCode == 200) {
      await _cacheResponse(response);
    }
  }

  /// Handle errors
  Future<Response?> _onError(DioException error) async {
    // if (kDebugMode) {
    //   debugPrint(' ERROR: ${error.type} - ${error.message}');
    //   debugPrint(' URL: ${error.requestOptions.uri}');
    // }

    // Handle specific error types
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return await _handleTimeoutError(error);
      case DioExceptionType.badResponse:
        return await _handleBadResponseError(error);
      case DioExceptionType.cancel:
        debugPrint('Request cancelled');
        break;
      case DioExceptionType.connectionError:
        return await _handleConnectionError(error);
      default:
        debugPrint('Unknown error type: ${error.type}');
        break;
    }
    return null;
  }

  /// Handle timeout errors
  Future<Response?> _handleTimeoutError(DioException error) async {
    if (error.requestOptions.extra['disableCacheFallback'] == true) {
      return null;
    }
    // debugPrint('Timeout error occurred');
    final cachedResponse = await _getCachedResponse(error.requestOptions);
    if (cachedResponse != null) {
      // debugPrint('Returning cached response due to timeout');
      return cachedResponse;
    }
    return null;
  }

  /// Handle bad response errors (4xx, 5xx)
  Future<Response?> _handleBadResponseError(DioException error) async {
    final statusCode = error.response?.statusCode;
    switch (statusCode) {
      case 401:
        await _handleUnauthorizedError();
        break;
      case 403:
        debugPrint('Forbidden: Access denied');
        break;
      case 404:
        debugPrint('Not found: ${error.requestOptions.uri}');
        break;
      case 500:
        debugPrint('Internal server error ${error.response?.data}');
        break;
      default:
        debugPrint('HTTP Error $statusCode');
        break;
    }
    return null;
  }

  /// Handle connection errors
  Future<Response?> _handleConnectionError(DioException error) async {
    if (error.requestOptions.extra['disableCacheFallback'] == true) {
      return null;
    }
    // debugPrint('Connection error: No internet connection');
    final cachedResponse = await _getCachedResponse(error.requestOptions);
    if (cachedResponse != null) {
      // debugPrint('Returning cached response due to connection error');
      return cachedResponse;
    }
    return null;
  }

  /// Handle unauthorized errors
  Future<void> _handleUnauthorizedError() async {
    // debugPrint('Unauthorized: Token expired or invalid');
    await _clearAuthToken();
  }

  /// Get authentication token from storage
  Future<String?> _getAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('auth_token');
    } catch (e) {
      // debugPrint('Error getting auth token: $e');
      return null;
    }
  }

  Future<void> _clearAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
    } catch (e) {
      // debugPrint('Error clearing auth token: $e');
    }
  }

  /// Cache response data
  Future<void> _cacheResponse(Response response) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = _generateCacheKey(response.requestOptions);
      final cacheData = {
        'data': response.data,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'statusCode': response.statusCode,
      };
      await prefs.setString(cacheKey, jsonEncode(cacheData));
    } catch (e) {
      // debugPrint('Error caching response: $e');
    }
  }

  /// Get cached response
  Future<Response?> _getCachedResponse(RequestOptions options) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = _generateCacheKey(options);
      final cachedData = prefs.getString(cacheKey);

      if (cachedData != null) {
        final cache = jsonDecode(cachedData);
        final timestamp = cache['timestamp'] as int;
        final cacheAge = DateTime.now().millisecondsSinceEpoch - timestamp;

        if (cacheAge < _cacheDuration.inMilliseconds) {
          return Response(
            data: cache['data'],
            statusCode: cache['statusCode'],
            requestOptions: options,
          );
        } else {
          // Remove expired cache
          await prefs.remove(cacheKey);
        }
      }
    } catch (e) {
      // debugPrint('Error getting cached response: $e');
    }
    return null;
  }

  String _generateCacheKey(RequestOptions options) {
    final url = options.uri.toString();
    final method = options.method;
    final data = options.data != null ? jsonEncode(options.data) : '';
    return '${method}_${url}_$data'.hashCode.toString();
  }

  /// Clear all cached responses
  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      final cacheKeys = keys.where((key) => key.startsWith('cache_'));
      for (final key in cacheKeys) {
        await prefs.remove(key);
      }
      // debugPrint('Cache cleared');
    } catch (e) {
      // debugPrint('Error clearing cache: $e');
    }
  }

  /// HTTP GET request
  Future<Response<T>> get<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        data: data,
        options: options,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// HTTP GET request with custom base URL
  Future<Response<T>> getWithBaseUrl<T>(
    String baseUrl,
    String path, {
    Map<String, dynamic>? queryParameters,
    dynamic data,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      final tempDio = Dio();
      tempDio.options = _dio.options.copyWith(baseUrl: baseUrl);
      return await tempDio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        data: data,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// HTTP POST request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// HTTP PUT request
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// HTTP PATCH request
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// HTTP DELETE request
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Upload file
  Future<Response<T>> uploadFile<T>(
    String path,
    dynamic formData, {
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: formData,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Download file
  Future<Response> downloadFile(
    String url,
    String savePath, {
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.download(
        url,
        savePath,
        options: options,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Set authentication token
  Future<void> setAuthToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (token.isEmpty) {
        await prefs.remove('auth_token');
      } else {
        await prefs.setString('auth_token', token);
      }
    } catch (e) {
      // debugPrint('Error setting auth token: $e');
    }
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final token = await _getAuthToken();
    return token != null && token.isNotEmpty;
  }

  /// Get current base URL
  String get baseUrl => _dio.options.baseUrl;

  /// Set new base URL
  void setBaseUrl(String newBaseUrl) {
    _dio.options.baseUrl = newBaseUrl;
  }

  /// Update timeout durations
  void updateTimeouts({
    Duration? connectTimeout,
    Duration? receiveTimeout,
    Duration? sendTimeout,
  }) {
    if (connectTimeout != null) _dio.options.connectTimeout = connectTimeout;
    if (receiveTimeout != null) _dio.options.receiveTimeout = receiveTimeout;
    if (sendTimeout != null) _dio.options.sendTimeout = sendTimeout;
    debugPrint('Timeouts updated');
  }

  /// Cancel all pending requests
  void cancelAllRequests() {
    _dio.close(force: true);
    debugPrint('All requests cancelled');
  }
}

/// Custom retry interceptor
class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int retries;
  final List<Duration> retryDelays;
  final void Function(String)? logPrint;

  RetryInterceptor({
    required this.dio,
    this.retries = 3,
    this.retryDelays = const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 3),
    ],
    this.logPrint,
  });

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    var extra = err.requestOptions.extra;
    var retryCount = extra['retryCount'] ?? 0;

    if (_shouldRetry(err) && retryCount < retries) {
      retryCount++;
      extra['retryCount'] = retryCount;
      // logPrint?.call('Retrying request ($retryCount/$retries)');

      await Future.delayed(retryDelays[retryCount - 1]);

      try {
        final response = await dio.request(
          err.requestOptions.path,
          data: err.requestOptions.data,
          queryParameters: err.requestOptions.queryParameters,
          options: Options(
            method: err.requestOptions.method,
            headers: err.requestOptions.headers,
            extra: extra,
          ),
        );
        handler.resolve(response);
      } catch (e) {
        handler.next(err);
      }
    } else {
      handler.next(err);
    }
  }

  bool _shouldRetry(DioException error) {
    if (error.requestOptions.extra['disableRetry'] == true) return false;
    return error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError ||
        (error.type == DioExceptionType.badResponse &&
            error.response?.statusCode != null &&
            error.response!.statusCode! >= 500);
  }
}
