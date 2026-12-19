import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';
import 'package:propertywala_app/core/services/session_service.dart';

class ApiResponse<T> {
  final bool success;
  final int statusCode;
  final String message;
  final T? data;
  final Map<String, dynamic>? meta;

  ApiResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    this.data,
    this.meta,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json, [
    T Function(dynamic)? fromJsonT,
    int? httpStatusCode,
  ]) {
    final rawData = json['data'];
    T? parsedData;
    if (fromJsonT != null && rawData != null) {
      parsedData = fromJsonT(rawData);
    } else if (rawData is T) {
      parsedData = rawData;
    }

    final int status = httpStatusCode ??
        (json['statusCode'] as int? ??
            (json['status_code'] as int? ?? (json['code'] as int? ?? 200)));
    final bool isHttpSuccess = status >= 200 && status < 300;
    final bool explicitSuccess =
        json['success'] as bool? ?? (json['status'] == 'success');

    // Extract error message from errors object (e.g. Laravel 422 validation bags)
    String msg = json['message'] as String? ?? '';
    if (json['errors'] is Map && (json['errors'] as Map).isNotEmpty) {
      final firstVal = (json['errors'] as Map).values.first;
      if (firstVal is List && firstVal.isNotEmpty) {
        msg = firstVal.first.toString();
      } else if (firstVal is String && firstVal.isNotEmpty) {
        msg = firstVal;
      }
    } else if (msg.isEmpty && json['error'] != null) {
      msg = json['error'].toString();
    }

    return ApiResponse<T>(
      success: explicitSuccess && isHttpSuccess,
      statusCode: status,
      message: msg,
      data: parsedData,
      meta: json['meta'] as Map<String, dynamic>?,
    );
  }
}

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  final HttpClient _httpClient = HttpClient()
    ..connectionTimeout = const Duration(seconds: 15)
    ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;

  Map<String, String> _buildHeaders() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    final token = SessionService.authToken;
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  /// Send GET request
  Future<ApiResponse<dynamic>> get(
    String endpoint, {
    Map<String, String>? queryParams,
  }) async {
    try {
      final uri = _resolveUri(endpoint, queryParams);
      final request = await _httpClient.getUrl(uri);
      _applyHeaders(request);

      final response = await request.close();
      return _handleResponse(response);
    } catch (e) {
      debugPrint("ApiClient GET error [$endpoint]: $e");
      return ApiResponse(
        success: false,
        statusCode: 500,
        message: "Network error: $e",
      );
    }
  }

  /// Send POST request
  Future<ApiResponse<dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final uri = _resolveUri(endpoint);
      final request = await _httpClient.postUrl(uri);
      _applyHeaders(request);

      if (body != null) {
        final bodyBytes = utf8.encode(jsonEncode(body));
        request.add(bodyBytes);
      }

      final response = await request.close();
      return _handleResponse(response);
    } catch (e) {
      debugPrint("ApiClient POST error [$endpoint]: $e");
      return ApiResponse(
        success: false,
        statusCode: 500,
        message: "Network error: $e",
      );
    }
  }

  /// Send PUT request
  Future<ApiResponse<dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final uri = _resolveUri(endpoint);
      final request = await _httpClient.putUrl(uri);
      _applyHeaders(request);

      if (body != null) {
        request.add(utf8.encode(jsonEncode(body)));
      }

      final response = await request.close();
      return _handleResponse(response);
    } catch (e) {
      debugPrint("ApiClient PUT error [$endpoint]: $e");
      return ApiResponse(
        success: false,
        statusCode: 500,
        message: "Network error: $e",
      );
    }
  }

  /// Send PATCH request
  Future<ApiResponse<dynamic>> patch(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final uri = _resolveUri(endpoint);
      final request = await _httpClient.patchUrl(uri);
      _applyHeaders(request);

      if (body != null) {
        request.add(utf8.encode(jsonEncode(body)));
      }

      final response = await request.close();
      return _handleResponse(response);
    } catch (e) {
      debugPrint("ApiClient PATCH error [$endpoint]: $e");
      return ApiResponse(
        success: false,
        statusCode: 500,
        message: "Network error: $e",
      );
    }
  }

  /// Send DELETE request
  Future<ApiResponse<dynamic>> delete(String endpoint) async {
    try {
      final uri = _resolveUri(endpoint);
      final request = await _httpClient.deleteUrl(uri);
      _applyHeaders(request);

      final response = await request.close();
      return _handleResponse(response);
    } catch (e) {
      debugPrint("ApiClient DELETE error [$endpoint]: $e");
      return ApiResponse(
        success: false,
        statusCode: 500,
        message: "Network error: $e",
      );
    }
  }

  Uri _resolveUri(String endpoint, [Map<String, String>? queryParams]) {
    final fullUrl = "${ApiConstants.baseUrl}$endpoint";
    final baseUri = Uri.parse(fullUrl);
    if (queryParams != null && queryParams.isNotEmpty) {
      return baseUri.replace(queryParameters: queryParams);
    }
    return baseUri;
  }

  void _applyHeaders(HttpClientRequest request) {
    _buildHeaders().forEach((key, value) {
      request.headers.set(key, value);
    });
  }

  Future<ApiResponse<dynamic>> _handleResponse(HttpClientResponse response) async {
    final responseBody = await response.transform(utf8.decoder).join();
    try {
      final decoded = jsonDecode(responseBody) as Map<String, dynamic>;
      return ApiResponse.fromJson(decoded, null, response.statusCode);
    } catch (_) {
      return ApiResponse(
        success: response.statusCode >= 200 && response.statusCode < 300,
        statusCode: response.statusCode,
        message: responseBody.isNotEmpty ? responseBody : "Server response ${response.statusCode}",
      );
    }
  }
}

