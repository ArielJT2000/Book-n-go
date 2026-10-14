import 'package:firebase_auth/firebase_auth.dart';

String authErrorMessage(FirebaseAuthException error) {
  switch (error.code) {
    case 'invalid-email':
      return 'Ese correo no es válido.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Correo o contraseña incorrectos.';
    case 'email-already-in-use':
      return 'Ese correo ya tiene una cuenta.';
    case 'weak-password':
      return 'La contraseña debe tener al menos 6 caracteres.';
    case 'network-request-failed':
      return 'Sin conexión. Revisa tu internet.';
    case 'operation-not-allowed':
      return 'Activa el ingreso con correo en Firebase para poder crear cuentas.';
    case 'account-exists-with-different-credential':
      return 'Ese correo ya está registrado con otro método de ingreso.';
    case 'too-many-requests':
      return 'Demasiados intentos. Espera un momento e inténtalo de nuevo.';
    default:
      return 'No se pudo completar. Inténtalo de nuevo.';
  }
}
