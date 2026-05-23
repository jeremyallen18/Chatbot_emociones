import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/constantes.dart';

/// Maneja la configuración persistente de la app:
///   - URL del backend (host/IP + puerto + esquema).
///   - Clave de API de OpenRouter introducida por el usuario.
class ServicioConfiguracion {
  ServicioConfiguracion._();
  static final ServicioConfiguracion instancia = ServicioConfiguracion._();

  static const _claveHost = 'cfg_host';
  static const _clavePuerto = 'cfg_puerto';
  static const _claveHttps = 'cfg_https';
  static const _claveApi = 'cfg_openrouter_api_key';

  final FlutterSecureStorage _almacen = const FlutterSecureStorage();

  String? _urlCache;

  Future<String> obtenerUrlBase() async {
    if (_urlCache != null) return _urlCache!;

    final host = await _almacen.read(key: _claveHost);
    final puerto = await _almacen.read(key: _clavePuerto);
    final https = (await _almacen.read(key: _claveHttps)) == 'true';

    if (host == null || host.isEmpty) {
      _urlCache = Constantes.urlBaseDefecto;
      return _urlCache!;
    }
    final esquema = https ? 'https' : 'http';
    final sufijoPuerto = (puerto == null || puerto.isEmpty) ? '' : ':$puerto';
    _urlCache = '$esquema://$host$sufijoPuerto';
    return _urlCache!;
  }

  Future<void> guardarConexion({
    required String host,
    required String puerto,
    required bool https,
  }) async {
    await _almacen.write(key: _claveHost, value: host.trim());
    await _almacen.write(key: _clavePuerto, value: puerto.trim());
    await _almacen.write(key: _claveHttps, value: https ? 'true' : 'false');
    _urlCache = null;
  }

  Future<({String host, String puerto, bool https})> leerConexion() async {
    return (
      host: (await _almacen.read(key: _claveHost)) ?? '',
      puerto: (await _almacen.read(key: _clavePuerto)) ?? '8000',
      https: (await _almacen.read(key: _claveHttps)) == 'true',
    );
  }

  Future<String?> obtenerApiKey() async {
    return _almacen.read(key: _claveApi);
  }

  Future<void> guardarApiKey(String apiKey) async {
    await _almacen.write(key: _claveApi, value: apiKey.trim());
  }

  Future<void> borrarApiKey() async {
    await _almacen.delete(key: _claveApi);
  }
}
