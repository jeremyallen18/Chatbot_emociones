/// Constantes globales de la aplicación SafeMind AI.
class Constantes {
  /// URL base por defecto si el usuario aún no configuró el servidor.
  /// En emulador Android usar 10.0.2.2; en iOS/escritorio localhost.
  static const String urlBaseDefecto = 'http://10.0.2.2:8000';

  static const String claveToken = 'token_acceso';

  static const String nombreApp = 'SafeMind AI';
  static const String lema = 'Apoyo emocional con inteligencia artificial';

  /// Cabecera HTTP usada para enviar al backend la clave de OpenRouter
  /// configurada por el usuario en la app.
  static const String cabeceraApiKey = 'X-OpenRouter-Key';
}
