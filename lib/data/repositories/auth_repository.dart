import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:movil_app/core/constants/api_constants.dart';
import 'package:movil_app/core/network/api_client.dart';
import 'package:movil_app/data/models/user_model.dart';

class AuthRepository {
  final ApiClient _apiClient;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  AuthRepository(this._apiClient);

  Future<UserModel?> login(String email, String password) async {
    try {
      final response = await _apiClient.dio.post(
        ApiConstants.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      final String token = response.data['access_token'];
      final String refreshToken = response.data['refresh_token'];
      await _storage.write(key: 'jwt_token', value: token);
      await _storage.write(key: 'refresh_token', value: refreshToken);

      return await getProfile();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> register({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    try {
      await _apiClient.dio.post(
        ApiConstants.register,
        data: {
          'email': email,
          'password': password,
          'full_name': fullName,
          'phone': phone,
          'role_name': 'client', // Forzamos rol de cliente desde la app móvil
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel?> getProfile() async {
    try {
      final response = await _apiClient.dio.get(ApiConstants.me);
      return UserModel.fromJson(response.data);
    } catch (e) {
      return null;
    }
  }

  Future<UserModel> updateProfile({
    String? fullName,
    String? phone,
    String? email,
  }) async {
    try {
      final response = await _apiClient.dio.put(
        ApiConstants.me,
        data: {
          if (fullName != null) 'full_name': fullName,
          if (phone != null) 'phone': phone,
          if (email != null) 'email': email,
        },
      );
      return UserModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    try {
      await _apiClient.dio.put(
        ApiConstants.changePassword,
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'jwt_token');
    await _storage.delete(key: 'refresh_token');
  }

  Future<String?> refreshToken() async {
    try {
      final refreshToken = await _storage.read(key: 'refresh_token');
      if (refreshToken == null) return null;

      final response = await Dio(BaseOptions(baseUrl: ApiConstants.baseUrl)).post(
        '/api/v1/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      final newToken = response.data['access_token'];
      final newRefreshToken = response.data['refresh_token'];
      
      await _storage.write(key: 'jwt_token', value: newToken);
      await _storage.write(key: 'refresh_token', value: newRefreshToken);
      
      return newToken;
    } catch (e) {
      await logout();
      return null;
    }
  }
}
