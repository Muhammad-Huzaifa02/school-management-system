import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import '../config/app_config.dart';

class ApiResponse<T> {
  final bool success;
  final int statusCode;
  final T? data;
  final String? error;
  final String? errorCode;
  final String? correlationId;

  const ApiResponse({
    required this.success,
    required this.statusCode,
    this.data,
    this.error,
    this.errorCode,
    this.correlationId,
  });
}

class ApiClient {
  static const String defaultBaseUrl = AppConfig.apiBaseUrl;
  static const Uuid _uuid = Uuid();

  String baseUrl;
  String tenantSlug;
  String? _accessToken;
  bool isBackendReachable = false;
  final http.Client _httpClient;

  ApiClient({
    this.baseUrl = defaultBaseUrl,
    this.tenantSlug = AppConfig.defaultTenantSlug,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  String? get accessToken => _accessToken;

  void setToken(String? token) {
    _accessToken = token;
  }

  void setTenantSlug(String slug) {
    final normalized = slug.trim().toLowerCase();
    if (normalized.isNotEmpty) {
      tenantSlug = normalized;
    }
  }

  Map<String, String> buildHeaders({String? correlationId}) => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Tenant-Slug': tenantSlug,
        'X-Correlation-Id': correlationId ?? _uuid.v4(),
        if (_accessToken != null && _accessToken!.isNotEmpty)
          'Authorization': 'Bearer $_accessToken',
      };

  Future<bool> checkHealth() async {
    try {
      final response = await _httpClient
          .get(Uri.parse('$baseUrl/health'), headers: buildHeaders())
          .timeout(const Duration(seconds: 2));
      isBackendReachable =
          response.statusCode >= 200 && response.statusCode < 500;
      return isBackendReachable;
    } catch (_) {
      isBackendReachable = false;
      return false;
    }
  }

  Future<ApiResponse<dynamic>> get(String path) async {
    final corrId = _uuid.v4();
    try {
      final response = await _httpClient
          .get(
            Uri.parse('$baseUrl$path'),
            headers: buildHeaders(correlationId: corrId),
          )
          .timeout(const Duration(seconds: 5));
      isBackendReachable = true;
      return _parseResponse(response, fallbackCorrelationId: corrId);
    } catch (e) {
      isBackendReachable = false;
      return ApiResponse(
        success: false,
        statusCode: 0,
        error: e.toString(),
        correlationId: corrId,
      );
    }
  }

  Future<ApiResponse<dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final corrId = _uuid.v4();
    try {
      final response = await _httpClient
          .post(
            Uri.parse('$baseUrl$path'),
            headers: buildHeaders(correlationId: corrId),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 6));
      isBackendReachable = true;
      return _parseResponse(response, fallbackCorrelationId: corrId);
    } catch (e) {
      isBackendReachable = false;
      return ApiResponse(
        success: false,
        statusCode: 0,
        error: e.toString(),
        correlationId: corrId,
      );
    }
  }

  Future<ApiResponse<dynamic>> patch(
    String path,
    Map<String, dynamic> body,
  ) async {
    final corrId = _uuid.v4();
    try {
      final response = await _httpClient
          .patch(
            Uri.parse('$baseUrl$path'),
            headers: buildHeaders(correlationId: corrId),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 6));
      isBackendReachable = true;
      return _parseResponse(response, fallbackCorrelationId: corrId);
    } catch (e) {
      isBackendReachable = false;
      return ApiResponse(
        success: false,
        statusCode: 0,
        error: e.toString(),
        correlationId: corrId,
      );
    }
  }

  Future<ApiResponse<dynamic>> put(
    String path,
    Map<String, dynamic> body,
  ) async {
    final corrId = _uuid.v4();
    try {
      final response = await _httpClient
          .put(
            Uri.parse('$baseUrl$path'),
            headers: buildHeaders(correlationId: corrId),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 6));
      isBackendReachable = true;
      return _parseResponse(response, fallbackCorrelationId: corrId);
    } catch (e) {
      isBackendReachable = false;
      return ApiResponse(
        success: false,
        statusCode: 0,
        error: e.toString(),
        correlationId: corrId,
      );
    }
  }

  Future<ApiResponse<dynamic>> delete(String path) async {
    final corrId = _uuid.v4();
    try {
      final response = await _httpClient
          .delete(
            Uri.parse('$baseUrl$path'),
            headers: buildHeaders(correlationId: corrId),
          )
          .timeout(const Duration(seconds: 6));
      isBackendReachable = true;
      return _parseResponse(response, fallbackCorrelationId: corrId);
    } catch (e) {
      isBackendReachable = false;
      return ApiResponse(
        success: false,
        statusCode: 0,
        error: e.toString(),
        correlationId: corrId,
      );
    }
  }

  ApiResponse<dynamic> _parseResponse(
    http.Response response, {
    String? fallbackCorrelationId,
  }) {
    final ok = response.statusCode >= 200 && response.statusCode < 300;
    final headerCorr = response.headers['x-correlation-id'];
    dynamic decoded;
    try {
      if (response.body.isNotEmpty) {
        decoded = jsonDecode(response.body);
      }
    } catch (_) {
      decoded = response.body;
    }

    if (ok) {
      return ApiResponse(
        success: true,
        statusCode: response.statusCode,
        data: decoded,
        correlationId: headerCorr ?? fallbackCorrelationId,
      );
    }

    String msg = 'HTTP ${response.statusCode}';
    String? errorCode;
    String? bodyCorr;
    if (decoded is Map) {
      if (decoded['message'] is List) {
        msg = (decoded['message'] as List).join(', ');
      } else if (decoded['message'] != null) {
        msg = decoded['message'].toString();
      }
      if (decoded['errorCode'] != null) {
        errorCode = decoded['errorCode'].toString();
      }
      if (decoded['correlationId'] != null) {
        bodyCorr = decoded['correlationId'].toString();
      }
    }

    return ApiResponse(
      success: false,
      statusCode: response.statusCode,
      error: msg,
      errorCode: errorCode,
      correlationId: bodyCorr ?? headerCorr ?? fallbackCorrelationId,
    );
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});
