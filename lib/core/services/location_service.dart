import 'package:geolocator/geolocator.dart';
import 'package:dio/dio.dart';

class LocationService {
  static final _dio = Dio();

  static Future<Position> getCurrentPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Servicio de ubicación desactivado.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Permiso de ubicación denegado.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error('Permisos de ubicación denegados permanentemente.');
    }

    return await Geolocator.getCurrentPosition();
  }

  static Future<String> getAddressFromLatLng(double lat, double lng) async {
    try {
      // Nominatim (OpenStreetMap) es gratuito y mucho más rápido que el servicio nativo de Android
      final response = await _dio.get(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: {
          'format': 'jsonv2',
          'lat': lat,
          'lon': lng,
          'zoom': 18,
          'addressdetails': 1,
        },
        options: Options(
          headers: {
            'User-Agent': 'ServiMecaApp/1.0', // Obligatorio para OSM
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        // Obtenemos una dirección formateada y amigable
        final address = response.data['display_name'];
        return address ?? "Dirección no encontrada";
      }
      return "Coordenadas: $lat, $lng";
    } catch (e) {
      return "Ubicación detectada (Lat: ${lat.toStringAsFixed(4)})";
    }
  }
}
