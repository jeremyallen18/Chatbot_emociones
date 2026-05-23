import 'package:flutter/material.dart';

class BurbujaMensaje extends StatelessWidget {
  const BurbujaMensaje({
    super.key,
    required this.texto,
    required this.esUsuario,
    this.nivelRiesgo,
  });

  final String texto;
  final bool esUsuario;
  final String? nivelRiesgo;

  Color _colorRiesgo(BuildContext context) {
    switch (nivelRiesgo) {
      case 'CRITICO':
        return Colors.red.shade100;
      case 'ALTO':
        return Colors.orange.shade100;
      case 'MEDIO':
        return Colors.yellow.shade100;
      default:
        return Theme.of(context).colorScheme.surfaceContainerHighest;
    }
  }

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Align(
      alignment: esUsuario ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        decoration: BoxDecoration(
          color: esUsuario ? esquema.primaryContainer : _colorRiesgo(context),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(esUsuario ? 16 : 4),
            bottomRight: Radius.circular(esUsuario ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(texto),
            if (!esUsuario && nivelRiesgo != null && nivelRiesgo != 'BAJO')
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Nivel: $nivelRiesgo',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
