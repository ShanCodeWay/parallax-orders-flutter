import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/core/network/api_client.dart';

/// Builds a client whose requests are answered by [onRequest] (no network).
ApiClient clientWith(
  void Function(RequestOptions options, RequestInterceptorHandler handler) onRequest,
) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.interceptors.add(InterceptorsWrapper(onRequest: onRequest));
  return ApiClient(dio: dio);
}

ApiClient respondingWith(dynamic body, {int status = 200}) =>
    clientWith((options, handler) {
      handler.resolve(
        Response<dynamic>(requestOptions: options, statusCode: status, data: body),
      );
    });

ApiClient failingWith(DioExceptionType type, {int? status}) =>
    clientWith((options, handler) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: type,
          response: status == null
              ? null
              : Response<dynamic>(requestOptions: options, statusCode: status),
        ),
      );
    });

Matcher failsWith(String message) =>
    throwsA(isA<AppException>().having((e) => e.message, 'message', message));

void main() {
  group('responses', () {
    test('unwraps the data field of the success envelope', () async {
      final api = respondingWith({'success': true, 'data': {'x': 1}});
      expect(await api.get('/x'), {'x': 1});
    });

    test('returns the body as is when there is no envelope', () async {
      final api = respondingWith([1, 2, 3]);
      expect(await api.get('/x'), [1, 2, 3]);
    });

    test('success:false becomes an AppException with the server message', () async {
      final api = respondingWith({'success': false, 'message': 'Nope'});
      await expectLater(api.get('/x'), failsWith('Nope'));
    });

    test('getObject converts the data with fromJson', () async {
      final api = respondingWith({'success': true, 'data': {'name': 'Ann'}});
      final name = await api.getObject('/x', (json) => json['name'] as String);
      expect(name, 'Ann');
    });

    test('getList converts every item with fromJson', () async {
      final api = respondingWith({
        'success': true,
        'data': [
          {'n': 1},
          {'n': 2},
        ],
      });
      final values = await api.getList('/x', (json) => json['n'] as int);
      expect(values, [1, 2]);
    });

    test('data of the wrong shape becomes a friendly error', () async {
      final api = respondingWith({'success': true, 'data': {'x': 1}});
      await expectLater(
        api.getList('/x', (json) => json),
        failsWith('Received unexpected data from the server.'),
      );
    });
  });

  group('error messages', () {
    final cases = <(String, ApiClient, String)>[
      (
        'connection timeout',
        failingWith(DioExceptionType.connectionTimeout),
        'The server is taking too long to respond. Please try again.',
      ),
      (
        'receive timeout',
        failingWith(DioExceptionType.receiveTimeout),
        'The server is taking too long to respond. Please try again.',
      ),
      (
        'no connection',
        failingWith(DioExceptionType.connectionError),
        'No internet connection. Please check your network and try again.',
      ),
      (
        'HTTP 404',
        failingWith(DioExceptionType.badResponse, status: 404),
        'We could not find what you were looking for.',
      ),
      (
        'HTTP 401',
        failingWith(DioExceptionType.badResponse, status: 401),
        'Your session has expired. Please log in again.',
      ),
      (
        'HTTP 500',
        failingWith(DioExceptionType.badResponse, status: 500),
        'The server ran into a problem. Please try again later.',
      ),
      (
        'HTTP 418',
        failingWith(DioExceptionType.badResponse, status: 418),
        'Something went wrong (error 418).',
      ),
    ];

    for (final c in cases) {
      test('maps ${c.$1} to a friendly message', () async {
        await expectLater(c.$2.get('/x'), failsWith(c.$3));
      });
    }
  });
}