import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/proveedores.dart';

class PantallaRecursos extends ConsumerWidget {
  const PantallaRecursos({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recursos de ayuda')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: ref.read(apiServiceProvider).recursos(),
        builder: (_, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final recursos = snap.data!;
          if (recursos.isEmpty) {
            return const Center(child: Text('No hay recursos disponibles.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: recursos.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final r = recursos[i];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.support_agent, color: Color(0xFF6C63FF)),
                  title: Text(r['titulo'] ?? ''),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (r['descripcion'] != null) Text(r['descripcion']),
                      if (r['telefono'] != null)
                        Text('Tel: ${r['telefono']}',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      if (r['pais'] != null) Text('País: ${r['pais']}'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
