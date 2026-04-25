class ApiConstants {
  // URL del backend desplegado en Railway (producción).
  // Antes: IP local usada para pruebas en red local.
  static const String baseUrl = 'https://backend-production-a940.up.railway.app';
  
  static const String login = '/api/v1/auth/login';
  static const String register = '/api/v1/auth/register';
  static const String me = '/api/v1/auth/me';
  static const String changePassword = '/api/v1/auth/change-password';
  static const String cars = '/api/v1/cars/';
}
