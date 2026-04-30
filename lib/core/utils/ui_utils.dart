import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class UIUtils {
  static void showErrorSnackBar(BuildContext context, dynamic error) {
    String message = _getFriendlyErrorMessage(error);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.redAccent.shade400,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  static void showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  static String _getFriendlyErrorMessage(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'El servidor está tardando demasiado en responder. Revisa tu conexión.';
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          final data = error.response?.data;
          
          if (statusCode == 401) return 'Credenciales incorrectas o sesión expirada.';
          if (statusCode == 403) return 'No tienes permiso para realizar esta acción.';
          if (statusCode == 404) return 'No se encontró el recurso solicitado.';
          if (statusCode == 409) return data?['detail'] ?? 'Ya existe un registro con esos datos.';
          if (statusCode == 422) return 'Los datos ingresados son inválidos.';
          if (statusCode != null && statusCode >= 500) return 'Error en el servidor. Inténtalo más tarde.';
          
          return data?['detail'] ?? 'Ocurrió un error inesperado (${statusCode ?? '?'})';
        case DioExceptionType.cancel:
          return 'La solicitud fue cancelada.';
        case DioExceptionType.connectionError:
          return 'No se pudo conectar con el servidor. Verifica tu internet o la dirección del servidor.';
        default:
          return 'Error de red: ${error.message ?? 'Desconocido'}';
      }
    }
    
    final errorStr = error.toString();
    if (errorStr.contains('UnauthorizedException')) return 'Credenciales incorrectas.';
    if (errorStr.contains('ConflictException')) {
      final match = RegExp(r"ConflictException: (.*)").firstMatch(errorStr);
      return match?.group(1) ?? 'Conflicto con los datos actuales.';
    }
    
    return 'Algo salió mal. Por favor intenta de nuevo.';
  }
}
