import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:print_money/core/config/app_config.dart';
import 'package:print_money/core/constants/api_constants.dart';
import 'package:print_money/core/errors/api_exception.dart';
import 'package:print_money/core/utils/json_utils.dart';

typedef TokenProvider = FutureOr<String?> Function();

/// Centralized REST API client handling HTTP verbs, JSON serialization,
/// timeouts, auth headers, and typed HTTP error mapping.
class ApiClient {
  ApiClient({
    required AppConfig config,
    http.Client? httpClient,
    TokenProvider? tokenProvider,
  }) : _config = config,
       _httpClient = httpClient ?? http.Client(),
       _ownsClient = httpClient == null,
       _tokenProvider = tokenProvider;

  final AppConfig _config;
  final http.Client _httpClient;
  final bool _ownsClient;
  final TokenProvider? _tokenProvider;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
  }) {
    return _send(
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
      headers: headers,
    );
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
  }) {
    return _send(
      method: 'POST',
      path: path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
    );
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
  }) {
    return _send(
      method: 'PUT',
      path: path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
    );
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
  }) {
    return _send(
      method: 'PATCH',
      path: path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
    );
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Object? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
  }) {
    return _send(
      method: 'DELETE',
      path: path,
      body: body,
      queryParameters: queryParameters,
      headers: headers,
    );
  }

  Future<Map<String, dynamic>> _send({
    required String method,
    required String path,
    Object? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final mergedHeaders = await _buildHeaders(headers);
    final encodedBody = body != null ? jsonEncode(body) : null;

    try {
      final http.Response response;

      switch (method) {
        case 'GET':
          response = await _httpClient
              .get(uri, headers: mergedHeaders)
              .timeout(_config.requestTimeout);
        case 'POST':
          response = await _httpClient
              .post(uri, headers: mergedHeaders, body: encodedBody)
              .timeout(_config.requestTimeout);
        case 'PUT':
          response = await _httpClient
              .put(uri, headers: mergedHeaders, body: encodedBody)
              .timeout(_config.requestTimeout);
        case 'PATCH':
          response = await _httpClient
              .patch(uri, headers: mergedHeaders, body: encodedBody)
              .timeout(_config.requestTimeout);
        case 'DELETE':
          response = await _httpClient
              .delete(uri, headers: mergedHeaders, body: encodedBody)
              .timeout(_config.requestTimeout);
        default:
          throw UnsupportedError('Unsupported HTTP method: $method');
      }

      return _handleResponse(response);
    } on ApiException {
      rethrow;
    } on TimeoutException catch (error) {
      throw RequestTimeoutException(details: error.message);
    } on http.ClientException catch (error) {
      throw NetworkException(details: error.message);
    } catch (error) {
      throw NetworkException(details: error.toString());
    }
  }

  Uri _buildUri(String path, Map<String, String>? queryParameters) {
    final normalizedBase = _config.apiBaseUrl.endsWith('/')
        ? _config.apiBaseUrl.substring(0, _config.apiBaseUrl.length - 1)
        : _config.apiBaseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$normalizedBase$normalizedPath');

    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }

    return uri.replace(
      queryParameters: {
        ...uri.queryParameters,
        ...queryParameters,
      },
    );
  }

  Future<Map<String, String>> _buildHeaders(
    Map<String, String>? customHeaders,
  ) async {
    final headers = <String, String>{
      ...ApiConstants.defaultJsonHeaders,
      ...?customHeaders,
    };

    if (_tokenProvider != null && !headers.containsKey('Authorization')) {
      final token = await _tokenProvider();
      if (token != null && token.trim().isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    final statusCode = response.statusCode;

    if (statusCode >= 200 && statusCode < 300) {
      if (statusCode == 204 || response.body.trim().isEmpty) {
        return <String, dynamic>{};
      }
      return JsonUtils.decodeMap(response.body);
    }

    final errorPayload = _tryExtractErrorPayload(response.body);
    final message = _extractErrorMessage(errorPayload, statusCode);
    final code = _extractErrorCode(errorPayload);
    final details = errorPayload?['error'] is Map<String, dynamic>
        ? (errorPayload!['error'] as Map<String, dynamic>)['details']
        : errorPayload?['details'];

    switch (statusCode) {
      case 400:
      case 422:
        throw ValidationException(
          message: message,
          statusCode: statusCode,
          details: details,
        );
      case 401:
        throw UnauthorizedException(message: message, details: details);
      case 403:
        throw ForbiddenException(message: message, details: details);
      case 404:
        throw NotFoundException(message: message, details: details);
      default:
        if (statusCode >= 500) {
          throw ServerException(
            message: message,
            statusCode: statusCode,
            details: details,
          );
        }
        throw ApiException(
          message: message,
          statusCode: statusCode,
          code: code,
          details: details,
        );
    }
  }

  Map<String, dynamic>? _tryExtractErrorPayload(String body) {
    if (body.trim().isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  String _extractErrorMessage(Map<String, dynamic>? payload, int statusCode) {
    if (payload != null) {
      final errorObj = payload['error'];
      if (errorObj is Map<String, dynamic> && errorObj['message'] is String) {
        return errorObj['message'] as String;
      }
      if (payload['message'] is String) {
        return payload['message'] as String;
      }
    }
    return 'Request failed with status code $statusCode.';
  }

  String? _extractErrorCode(Map<String, dynamic>? payload) {
    if (payload == null) {
      return null;
    }
    final errorObj = payload['error'];
    if (errorObj is Map<String, dynamic> && errorObj['code'] is String) {
      return errorObj['code'] as String;
    }
    if (payload['code'] is String) {
      return payload['code'] as String;
    }
    return null;
  }

  void dispose() {
    if (_ownsClient) {
      _httpClient.close();
    }
  }
}
