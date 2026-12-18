import 'package:firebase_auth/firebase_auth.dart';

class AppUser {
  const AppUser({required this.uid, required this.email});

  final String uid;
  final String email;
}

class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();
  Future<AppUser> signIn({required String email, required String password});
  Future<AppUser> signUp({required String email, required String password});
  Future<void> signOut();
}

class FirebaseAuthRepository implements AuthRepository {
  const FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  AppUser _toAppUser(User user) =>
      AppUser(uid: user.uid, email: user.email ?? '');

  @override
  Stream<AppUser?> authStateChanges() =>
      _auth.authStateChanges().map((user) => user == null ? null : _toAppUser(user));

  @override
  Future<AppUser> signIn({required String email, required String password}) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) throw const AuthFailure('No se pudo iniciar sesión');
    return _toAppUser(user);
  }

  @override
  Future<AppUser> signUp({required String email, required String password}) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) throw const AuthFailure('No se pudo crear la cuenta');
    return _toAppUser(user);
  }

  @override
  Future<void> signOut() => _auth.signOut();
}

String friendlyAuthError(Object error) {
  if (error is AuthFailure) return error.message;
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'invalid-email':
        return 'El correo no tiene un formato válido';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Correo o contraseña incorrectos';
      case 'email-already-in-use':
        return 'Ya existe una cuenta con ese correo';
      case 'weak-password':
        return 'La contraseña es demasiado débil';
      case 'network-request-failed':
        return 'Sin conexión: no se pudo validar la cuenta';
      default:
        return 'No se pudo completar la acción (${error.code})';
    }
  }
  return 'Ocurrió un error inesperado. Intenta de nuevo';
}
