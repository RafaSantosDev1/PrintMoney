import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:print_money/core/config/app_config.dart';
import 'package:print_money/core/errors/api_exception.dart';
import 'package:print_money/core/network/api_client.dart';

void main() {
  final devConfig = AppConfig(
    apiBaseUrl: 'https://api.example.com/api/v1',
    environment: 'development',
    requestTimeout: const Duration(milliseconds: 100),
  );

  group('ApiClient', () {
    test('performs GET with query parameters and decodes JSON', () async {
      late http.Request captured;
      final mockHttp = MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({'success': true, 'data': {'status': 'ok'}}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final client = ApiClient(config: devConfig, httpClient: mockHttp);
      final result = await client.get(
        '/health',
        queryParameters: {'verbose': 'true'},
      );

      expect(captured.method, 'GET');
      expect(
        captured.url.toString(),
        'https://api.example.com/api/v1/health?verbose=true',
      );
      expect(result['success'], isTrue);
    });

    test('supports POST, PUT, PATCH, DELETE with JSON body and auth token', () async {
      final methods = <String>[];
      final authHeaders = <String?>[];
      final mockHttp = MockClient((request) async {
        methods.add(request.method);
        authHeaders.add(request.headers['Authorization']);
        return http.Response(
          jsonEncode({'success': true, 'method': request.method}),
          200,
        );
      });

      final client = ApiClient(
        config: devConfig,
        httpClient: mockHttp,
        tokenProvider: () => 'sample-token',
      );

      await client.post('/items', body: {'name': 'a'});
      await client.put('/items/1', body: {'name': 'b'});
      await client.patch('/items/1', body: {'name': 'c'});
      await client.delete('/items/1');

      expect(methods, ['POST', 'PUT', 'PATCH', 'DELETE']);
      expect(authHeaders, everyElement('Bearer sample-token'));
    });

    test('maps HTTP 400 to ValidationException', () async {
      final mockHttp = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'error': {'code': 'VALIDATION_ERROR', 'message': 'Invalid payload'},
          }),
          400,
        );
      });

      final client = ApiClient(config: devConfig, httpClient: mockHttp);

      expect(
        () => client.post('/health/echo', body: {}),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            'Invalid payload',
          ),
        ),
      );
    });

    test('maps HTTP 401, 403, 404, 500 to typed ApiExceptions', () async {
      Future<void> expectStatus(int status, Matcher matcher) async {
        final mockHttp = MockClient(
          (_) async => http.Response(jsonEncode({'message': 'err'}), status),
        );
        final client = ApiClient(config: devConfig, httpClient: mockHttp);
        await expectLater(client.get('/test'), throwsA(matcher));
      }

      await expectStatus(401, isA<UnauthorizedException>());
      await expectStatus(403, isA<ForbiddenException>());
      await expectStatus(404, isA<NotFoundException>());
      await expectStatus(500, isA<ServerException>());
    });

    test('throws RequestTimeoutException when request exceeds timeout', () async {
      final mockHttp = MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 250));
        return http.Response('{}', 200);
      });

      final client = ApiClient(config: devConfig, httpClient: mockHttp);

      expect(
        () => client.get('/slow'),
        throwsA(isA<RequestTimeoutException>()),
      );
    });
  });
}
