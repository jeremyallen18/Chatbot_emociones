class Mensaje {
  final int id;
  final String mensajeUsuario;
  final String respuestaIa;
  final String nivelRiesgo;
  final String? emocionDetectada;
  final double puntajeToxicidad;
  final DateTime creadoEn;

  Mensaje({
    required this.id,
    required this.mensajeUsuario,
    required this.respuestaIa,
    required this.nivelRiesgo,
    required this.emocionDetectada,
    required this.puntajeToxicidad,
    required this.creadoEn,
  });

  factory Mensaje.desdeJson(Map<String, dynamic> json) => Mensaje(
        id: json['id'] as int,
        mensajeUsuario: json['mensaje_usuario'] as String,
        respuestaIa: json['respuesta_ia'] as String,
        nivelRiesgo: json['nivel_riesgo'] as String,
        emocionDetectada: json['emocion_detectada'] as String?,
        puntajeToxicidad: (json['puntaje_toxicidad'] as num).toDouble(),
        creadoEn: DateTime.parse(json['creado_en'] as String),
      );
}
