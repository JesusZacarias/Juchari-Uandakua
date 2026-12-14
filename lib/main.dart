import 'package:juchari_uandakua/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:juchari_uandakua/core/di/injection_container.dart';
import 'package:juchari_uandakua/core/routes/app_routers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: AppBootstrap()));
}

/// Conserva el Future entre reconstrucciones y permite reintentar un fallo local.
class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key, this.initialize});

  // La prueba puede simular un fallo sin abrir la base de producción.
  final Future<void> Function()? initialize;

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  late Future<void> _initialization;

  @override
  void initState() {
    super.initState();
    _initialization = _startInitialization();
  }

  Future<void> _startInitialization() {
    final future = Future<void>.sync(
      widget.initialize ?? configureDependencies,
    );
    // El fallo puede llegar antes del siguiente frame. Se observa de inmediato;
    // FutureBuilder conserva el mismo Future para dibujar el error y reintentar.
    future.ignore();
    return future;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _initialization,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.done &&
          !snapshot.hasError) {
        return const MainApp();
      }
      return MaterialApp(
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: SafeArea(
            child: Center(
              child: snapshot.hasError
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'No pudimos preparar el diccionario local.',
                          ),
                        ),
                        FilledButton(
                          onPressed: () => setState(() {
                            _initialization = _startInitialization();
                          }),
                          child: const Text('Reintentar'),
                        ),
                      ],
                    )
                  : const CircularProgressIndicator(
                      semanticsLabel: 'Preparando diccionario',
                    ),
            ),
          ),
        ),
      );
    },
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Juchári Uandákua',
    theme: AppTheme.light,
    routerConfig: appRouters,
    debugShowCheckedModeBanner: false,
  );
}
