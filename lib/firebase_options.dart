// Configuración pública de Firebase del proyecto real.
// Los valores de un cliente Firebase NO son secretos: son visibles en la app.
// Pueden sobreescribirse con --dart-define si se usa otro proyecto.
// Nunca pongas aquí claves de cuenta de servicio ni contraseñas.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

const _projectId = 'agenda-academica-yaguard';
const _apiKeyWeb = 'AIzaSyBLgRaoGiPK2Z5WCpbnxTf_fSpvmS0tKFE';
const _apiKeyAndroid = 'AIzaSyCcYUVMySG7c0F4Rk4akTH1vZpIGdYlYoI';
const _apiKeyIos = 'AIzaSyCMyxLoItOMbxd9bMZb7De9rrrXu2VOX0U';
const _appIdWeb = '1:74827531475:web:a83b0e136d3bd070f60026';
const _appIdAndroid = '1:74827531475:android:9d534be6bbf8bc05f60026';
const _appIdIos = '1:74827531475:ios:3cfd936a742f4918f60026';
const _senderId = '74827531475';
const _bucket = 'agenda-academica-yaguard.firebasestorage.app';
const _authDomain = 'agenda-academica-yaguard.firebaseapp.com';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.android:
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: String.fromEnvironment(
      'FIREBASE_ANDROID_API_KEY',
      defaultValue: String.fromEnvironment(
        'FIREBASE_API_KEY',
        defaultValue: _apiKeyAndroid,
      ),
    ),
    appId: String.fromEnvironment('FIREBASE_APP_ID', defaultValue: _appIdAndroid),
    messagingSenderId: String.fromEnvironment(
      'FIREBASE_MESSENGER_SENDER_ID',
      defaultValue: _senderId,
    ),
    projectId: String.fromEnvironment(
      'FIREBASE_PROJECT_ID',
      defaultValue: _projectId,
    ),
    storageBucket: String.fromEnvironment(
      'FIREBASE_STORAGE_BUCKET',
      defaultValue: _bucket,
    ),
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: String.fromEnvironment(
      'FIREBASE_IOS_API_KEY',
      defaultValue: String.fromEnvironment(
        'FIREBASE_API_KEY',
        defaultValue: _apiKeyIos,
      ),
    ),
    appId: String.fromEnvironment('FIREBASE_IOS_APP_ID', defaultValue: _appIdIos),
    messagingSenderId: String.fromEnvironment(
      'FIREBASE_MESSENGER_SENDER_ID',
      defaultValue: _senderId,
    ),
    projectId: String.fromEnvironment(
      'FIREBASE_PROJECT_ID',
      defaultValue: _projectId,
    ),
    storageBucket: String.fromEnvironment(
      'FIREBASE_STORAGE_BUCKET',
      defaultValue: _bucket,
    ),
    iosClientId: String.fromEnvironment('FIREBASE_IOS_CLIENT_ID'),
    iosBundleId: 'com.ejemplo.agendaAcademica',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: String.fromEnvironment('FIREBASE_API_KEY', defaultValue: _apiKeyWeb),
    appId: String.fromEnvironment('FIREBASE_WEB_APP_ID', defaultValue: _appIdWeb),
    messagingSenderId: String.fromEnvironment(
      'FIREBASE_MESSENGER_SENDER_ID',
      defaultValue: _senderId,
    ),
    projectId: String.fromEnvironment(
      'FIREBASE_PROJECT_ID',
      defaultValue: _projectId,
    ),
    storageBucket: String.fromEnvironment(
      'FIREBASE_STORAGE_BUCKET',
      defaultValue: _bucket,
    ),
    authDomain: String.fromEnvironment(
      'FIREBASE_AUTH_DOMAIN',
      defaultValue: _authDomain,
    ),
  );
}
