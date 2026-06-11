import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/constantes.dart';
import '../models/mensaje.dart';
import 'servicio_configuracion.dart';

class ApiService {
  ApiService() : _dio = Dio() {
    _dio.options.connectTimeout = const Duration(seconds: 15);
    _dio.options.receiveTimeout = const Duration(seconds: 30);

    _dio.interceptors.add(InterceptorsWrapper(onRequest: (opciones, manejar) async {
      // URL base dinámica leída desde configuración en cada petición.
      opciones.baseUrl = await _config.obtenerUrlBase();

      final token = await _almacen.read(key: Constantes.claveToken);
      if (token != null && token.isNotEmpty) {
        opciones.headers['Authorization'] = 'Bearer $token';
      }

      // API key del usuario para OpenRouter (solo se envía si existe).
      final apiKey = await _config.obtenerApiKey();
      if (apiKey != null && apiKey.isNotEmpty) {
        opciones.headers[Constantes.cabeceraApiKey] = apiKey;
      }

      // Evita la página de advertencia del túnel ngrok en cuentas gratuitas.
      opciones.headers['ngrok-skip-browser-warning'] = 'true';

      manejar.next(opciones);
    }));
  }

  final Dio _dio;
  final FlutterSecureStorage _almacen = const FlutterSecureStorage();
  final ServicioConfiguracion _config = ServicioConfiguracion.instancia;

  /// Comprueba si el backend responde en la URL configurada.
  Future<bool> probarConexion() async {
    try {
      final r = await _dio.get(
        '/health',
        options: Options(receiveTimeout: const Duration(seconds: 5)),
      );
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<void> registrar({
    required String nombreUsuario,
    required String correo,
    required String contrasena,
  }) async {
    await _dio.post('/auth/register', data: {
      'nombre_usuario': nombreUsuario,
      'correo': correo,
      'contrasena': contrasena,
    });
  }

  Future<String> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    final respuesta = await _dio.post('/auth/login', data: {
      'correo': correo,
      'contrasena': contrasena,
    });
    final token = respuesta.data['access_token'] as String;
    await _almacen.write(key: Constantes.claveToken, value: token);
    return token;
  }

  Future<void> cerrarSesion() async {
    await _almacen.delete(key: Constantes.claveToken);
  }

  Future<bool> haySesion() async {
    final token = await _almacen.read(key: Constantes.claveToken);
    return token != null && token.isNotEmpty;
  }

  Future<Mensaje> enviarMensaje(String texto) async {
    final respuesta = await _dio.post('/chat/send', data: {'mensaje': texto});
    return Mensaje.desdeJson(respuesta.data as Map<String, dynamic>);
  }

  Future<List<Mensaje>> historial() async {
    final respuesta = await _dio.get('/chat/history');
    return (respuesta.data as List)
        .map((e) => Mensaje.desdeJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Map<String, dynamic>>> recursos({String? pais, String? categoria}) async {
    final respuesta = await _dio.get('/resources', queryParameters: {
      if (pais != null) 'pais': pais,
      if (categoria != null) 'categoria': categoria,
    });
    return (respuesta.data as List).cast<Map<String, dynamic>>();
  }
}
