import 'dart:convert';
import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../errors/app_exception.dart';

/// Thin wrapper around Dio used by every repository.
/// - Unwraps the mock server's { success, data } envelope.
/// - Converts every failure into an [AppException] with a friendly message.
class ApiClient {
  ApiClient({Dio? dio}) : _dio = dio ?? _createDio();

  /// Logging is on in debug runs and off in release builds.
  static const bool _logEnabled = !bool.fromEnvironment('dart.vm.product');

  static void _log(String message) {
    if (_logEnabled) {
      // ignore: avoid_print
      print('[API] $message');
    }
  }

  static Dio _createDio() {
    final dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      headers: {'Accept': 'application/json'},
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        options.extra['startedAt'] = DateTime.now().millisecondsSinceEpoch;
        _log('${options.method} ${options.uri}');
        handler.next(options);
      },
      onResponse: (response, handler) {
        final started = response.requestOptions.extra['startedAt'] as int?;
        final ms = started == null
            ? ''
            : ' (${DateTime.now().millisecondsSinceEpoch - started} ms)';
        _log('${response.statusCode} ${response.requestOptions.uri}$ms');
        handler.next(response);
      },
      onError: (error, handler) {
        _log('ERROR ${error.response?.statusCode ?? error.type.name} '
            '${error.requestOptions.uri}');
        handler.next(error);
      },
    ));
    return dio;
  }

  /// Shared instance used by the repositories.
  static final ApiClient shared = ApiClient();

  final Dio _dio;

  Future<dynamic> get(String path) => _request(() => _dio.get<dynamic>(path));

  Future<dynamic> post(String path, {Object? body}) =>
      _request(() => _dio.post<dynamic>(path, data: body));

  Future<dynamic> put(String path, {Object? body}) =>
      _request(() => _dio.put<dynamic>(path, data: body));

  /// GET an object and convert it with [fromJson].
  Future<T> getObject<T>(
    String path,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    final data = await get(path);
    return _parse(() => fromJson(data as Map<String, dynamic>));
  }

  /// GET a list and convert every item with [fromJson].
  Future<List<T>> getList<T>(
    String path,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    final data = await get(path);
    return _parse(
      () => (data as List<dynamic>)
          .map((e) => fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// POST a JSON body and convert the returned object with [fromJson].
  Future<T> postObject<T>(
    String path,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    final data = await post(path, body: body);
    return _parse(() => fromJson(data as Map<String, dynamic>));
  }

  Future<dynamic> _request(Future<Response<dynamic>> Function() send) async {
    if (!ApiConstants.isConfigured) {
      throw const AppException(
        'The mock server URL is not set. Update ApiConstants.baseUrl.',
      );
    }
    try {
      final response = await send();
      var body = response.data;
      if (body is String && body.isNotEmpty) body = jsonDecode(body);

      if (body is Map<String, dynamic>) {
        if (body['success'] == false) {
          throw AppException(body['message']?.toString() ?? 'The request failed.');
        }
        return body['data'];
      }
      return body;
    } on DioException catch (e) {
      throw _mapError(e);
    } on FormatException {
      throw const AppException('Received unexpected data from the server.');
    }
  }

  /// Runs a parser and hides low-level cast/format errors behind a friendly message.
  T _parse<T>(T Function() parser) {
    try {
      return parser();
    } catch (_) {
      throw const AppException('Received unexpected data from the server.');
    }
  }

  AppException _mapError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const AppException(
          'The server is taking too long to respond. Please try again.',
        );
      case DioExceptionType.connectionError:
        return const AppException(
          'No internet connection. Please check your network and try again.',
        );
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode ?? 0;
        if (code == 404) {
          return const AppException('We could not find what you were looking for.');
        }
        if (code == 401 || code == 403) {
          return const AppException('Your session has expired. Please log in again.');
        }
        if (code >= 500) {
          return const AppException(
            'The server ran into a problem. Please try again later.',
          );
        }
        return AppException('Something went wrong (error $code).');
      case DioExceptionType.cancel:
        return const AppException('The request was cancelled.');
      default:
        return const AppException('Something went wrong. Please try again.');
    }
  }
}