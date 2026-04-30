import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:movil_app/core/network/api_client.dart';
import 'package:movil_app/core/constants/api_constants.dart';
import 'package:logger/logger.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  final Logger _logger = Logger();
  final ApiClient _apiClient = ApiClient();

  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  Future<void> initialize() async {
    // 1. Solicitar permisos (necesario en iOS y Android 13+)
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      _logger.i('Usuario concedió permisos de notificación');
    } else {
      _logger.w('Usuario denegó o no aceptó permisos de notificación');
    }

    // 2. Configurar notificaciones locales para mostrar mientras la app está abierta
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: DarwinInitializationSettings(),
    );

    await _localNotifications.initialize(initializationSettings);

    // 3. Manejar mensajes en primer plano (Foreground)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _logger.i('Mensaje recibido en primer plano: ${message.notification?.title}');
      _showLocalNotification(message);
    });

    // 4. Manejar apertura desde notificación (Background/Terminated)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _logger.i('App abierta desde notificación: ${message.notification?.title}');
      // Aquí podrías navegar a una pantalla específica según message.data
    });

    // 5. Obtener y guardar el token inicial
    await updateTokenOnServer();
  }

  Future<void> updateTokenOnServer() async {
    try {
      String? token = await _fcm.getToken();
      if (token != null) {
        _logger.i('FCM Token: $token');
        
        // Enviamos el token al backend
        await _apiClient.dio.put(
          ApiConstants.me,
          data: {'fcm_token': token},
        );
        _logger.i('Token FCM actualizado en el servidor correctamente');
      }
    } catch (e) {
      _logger.e('Error al actualizar token FCM en el servidor: $e');
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'serv_meca_notifications',
      'Notificaciones de Servicio',
      channelDescription: 'Canal para alertas de solicitudes y mecánicos',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title,
      message.notification?.body,
      notificationDetails,
      payload: message.data.toString(),
    );
  }
}
