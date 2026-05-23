import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/constantes.dart';
import 'core/tema.dart';
import 'screens/pantalla_chat.dart';
import 'screens/pantalla_configuracion.dart';
import 'screens/pantalla_login.dart';
import 'screens/pantalla_recursos.dart';
import 'screens/pantalla_registro.dart';
import 'services/api_service.dart';

void main() {
  runApp(const ProviderScope(child: AppSafeMind()));
}

class AppSafeMind extends ConsumerWidget {
  const AppSafeMind({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enrutador = GoRouter(
      initialLocation: '/',
      redirect: (ctx, estado) async {
        // La pantalla de configuración siempre es accesible (incluso sin sesión).
        if (estado.matchedLocation == '/configuracion') return null;

        final logueado = await ApiService().haySesion();
        final yendoLogin = estado.matchedLocation == '/login' ||
            estado.matchedLocation == '/registro';
        if (!logueado && !yendoLogin) return '/login';
        if (logueado && (estado.matchedLocation == '/' || yendoLogin)) return '/chat';
        return null;
      },
      routes: [
        GoRoute(path: '/', redirect: (_, __) => '/login'),
        GoRoute(path: '/login', builder: (_, __) => const PantallaLogin()),
        GoRoute(path: '/registro', builder: (_, __) => const PantallaRegistro()),
        GoRoute(path: '/chat', builder: (_, __) => const PantallaChat()),
        GoRoute(path: '/recursos', builder: (_, __) => const PantallaRecursos()),
        GoRoute(
          path: '/configuracion',
          builder: (_, __) => const PantallaConfiguracion(),
        ),
      ],
    );

    return MaterialApp.router(
      title: Constantes.nombreApp,
      debugShowCheckedModeBanner: false,
      theme: TemaApp.claro,
      darkTheme: TemaApp.oscuro,
      routerConfig: enrutador,
    );
  }
}
