import 'dart:convert';

import 'package:print_money/core/errors/api_exception.dart';

/// Utilities for safe JSON encoding and decoding.
class JsonUtils {
  const JsonUtils._();

  static dynamic tryDecode(String source) {
    if (source.trim().isEmpty) {
      return null;
    }

    try {
      return jsonDecode(source);
    } on FormatException catch (error) {
      throw ApiException(
        message: 'Failed to parse JSON response from server.',
        code: 'INVALID_JSON',
        details: error.message,
      );
    }
  }

  static Map<String, dynamic> decodeMap(String source) {
    final decoded = tryDecode(source);
    if (decoded == null) {
      return <String, dynamic>{};
    }
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw const ApiException(
      message: 'Expected a JSON object in the server response.',
      code: 'INVALID_JSON_SHAPE',
    );
  }
}
