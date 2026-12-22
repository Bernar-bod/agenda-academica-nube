import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Captura global de errores: base para Crashlytics en una futura publicación.
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Error Flutter: ${details.exception}');
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    debugPrint('Error global: $error');
    return true;
  };

  // Muestra algo de inmediato para que un fallo de arranque no deje la pantalla en blanco.
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: Center(child: CircularProgressIndicator())),
    ),
  );

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).timeout(
      const Duration(seconds: 15),
      onTimeout: () => throw Exception(
        'Firebase.initializeApp tardó demasiado. Revisa la conexión a Internet '
        'y que el proyecto Firebase esté activo.',
      ),
    );

    // Modo local para pruebas: --dart-define=USE_EMULATOR=true
    // Permite ejecutar toda la app con Auth y Firestore emulados, sin credenciales reales.
    if (const bool.fromEnvironment('USE_EMULATOR')) {
      await FirebaseAuth.instance.useAuthEmulator('127.0.0.1', 9099);
      FirebaseFirestore.instance.useFirestoreEmulator('127.0.0.1', 8085);
    }

    // Caché offline y cola de escrituras: la app sigue funcionando en modo avión.
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );

    runApp(const ProviderScope(child: App()));
  } catch (error, stack) {
    debugPrint('Error al iniciar: $error\n$stack');
    runApp(_StartupErrorApp(error: error, stackTrace: stack));
  }
}

class _StartupErrorApp extends StatelessWidget {
  const _StartupErrorApp({required this.error, required this.stackTrace});

  final Object error;
  final StackTrace stackTrace;

  @override
  Widget build(BuildContext context) {
    final message = '$error\n\n$stackTrace';
    return MaterialApp(
      title: 'Agenda Académica - Error',
      home: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.red.shade700,
          foregroundColor: Colors.white,
          title: const Text('Error al iniciar'),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: SelectableText(
                'La app no pudo iniciar.\n\n'
                'Copia este mensaje y envíalo:\n\n$message',
                style: const TextStyle(fontSize: 13, height: 1.4),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
