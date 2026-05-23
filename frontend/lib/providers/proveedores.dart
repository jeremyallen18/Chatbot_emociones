import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/mensaje.dart';
import '../services/api_service.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

final historialChatProvider = FutureProvider<List<Mensaje>>((ref) async {
  return ref.read(apiServiceProvider).historial();
});

final sesionProvider = FutureProvider<bool>((ref) async {
  return ref.read(apiServiceProvider).haySesion();
});
