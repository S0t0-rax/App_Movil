import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:movil_app/core/constants/api_constants.dart';
import 'package:logger/logger.dart';

class ApiClient {
  late Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final Logger _logger = Logger();

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        validateStatus: (status) {
          return status != null && status < 400; // Permite 3xx
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: 'jwt_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          _logger.i('REQUEST[${options.method}] => PATH: ${options.path}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          _logger.i('RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}');
          return handler.next(response);
        },
        onError: (DioException e, handler) async {
          final statusCode = e.response?.statusCode;
          final path = e.requestOptions.path;
          final errorType = e.type;
          final errorMessage = e.message;

          _logger.e('ERROR[$statusCode] => PATH: $path');
          _logger.e('TYPE: $errorType');
          _logger.e('MESSAGE: $errorMessage');

          if (e.response?.data != null) {
            _logger.e('RESPONSE BODY: ${e.response?.data}');
          }

          if (statusCode == 401) {
            // Intentar refrescar el token
            _logger.w('Token expirado, intentando refrescar...');
            try {
              final refreshToken = await _storage.read(key: 'refresh_token');
              if (refreshToken != null) {
                final refreshDio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
                final refreshResponse = await refreshDio.post(
                  '/api/v1/auth/refresh',
                  data: {'refresh_token': refreshToken},
                );

                final newToken = refreshResponse.data['access_token'];
                final newRefreshToken = refreshResponse.data['refresh_token'];
                
                await _storage.write(key: 'jwt_token', value: newToken);
                await _storage.write(key: 'refresh_token', value: newRefreshToken);
                
                // Reintentar la petición original con el nuevo token
                final options = e.requestOptions;
                options.headers['Authorization'] = 'Bearer $newToken';
                
                final retryResponse = await _dio.fetch(options);
                return handler.resolve(retryResponse);
              }
            } catch (refreshError) {
              _logger.e('Error refrescando token: $refreshError');
              await _storage.delete(key: 'jwt_token');
              await _storage.delete(key: 'refresh_token');
            }
          }

          return handler.next(e);
        },
      ),
    );
  }

  Dio get dio => _dio;
}
