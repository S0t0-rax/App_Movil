class ApiConstants {
  // TODO: Cambia esta IP por la IP local de tu laptop (ej: 192.168.1.15) 
  // para que tu celular físico pueda conectarse al backend.
  static const String baseUrl = 'http://192.168.1.2:8000'; 
  
  static const String login = '/api/v1/auth/login';
  static const String register = '/api/v1/auth/register';
  static const String me = '/api/v1/auth/me';
  static const String changePassword = '/api/v1/auth/change-password';
  static const String cars = '/api/v1/cars/';
}
