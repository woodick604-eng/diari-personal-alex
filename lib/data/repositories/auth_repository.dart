// lib/data/repositories/auth_repository.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_errors.dart';

// Provider de l'estat d'autenticació (Stream de Firebase)
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// Provider de l'usuari actual (sincrona)
final currentUserProvider = Provider<User?>((ref) {
  return FirebaseAuth.instance.currentUser;
});

// Provider del userId (llança si no autenticat)
final userIdProvider = Provider<String>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) throw const AuthFailure('Usuari no autenticat');
  return user.uid;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(FirebaseAuth.instance);
});

class AuthRepository {
  final FirebaseAuth _auth;

  AuthRepository(this._auth);

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<Result<User>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return Success(credential.user!);
    } on FirebaseAuthException catch (e) {
      return Failure(AuthFailure(_mapAuthError(e.code), code: e.code));
    } catch (e) {
      return Failure(AuthFailure('Error inesperat: $e'));
    }
  }

  Future<Result<User>> register({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return Success(credential.user!);
    } on FirebaseAuthException catch (e) {
      return Failure(AuthFailure(_mapAuthError(e.code), code: e.code));
    } catch (e) {
      return Failure(AuthFailure('Error inesperat: $e'));
    }
  }

  Future<Result<void>> signOut() async {
    try {
      await _auth.signOut();
      return const Success(null);
    } catch (e) {
      return Failure(AuthFailure('No s\'ha pogut tancar la sessió: $e'));
    }
  }

  Future<Result<void>> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return const Success(null);
    } on FirebaseAuthException catch (e) {
      return Failure(AuthFailure(_mapAuthError(e.code), code: e.code));
    }
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No existeix cap usuari amb aquest correu.';
      case 'wrong-password':
        return 'Contrasenya incorrecta.';
      case 'invalid-email':
        return 'El format del correu electrònic no és vàlid.';
      case 'user-disabled':
        return 'Aquest compte ha estat desactivat.';
      case 'email-already-in-use':
        return 'Aquest correu ja està en ús.';
      case 'weak-password':
        return 'La contrasenya és massa feble (mínim 6 caràcters).';
      case 'network-request-failed':
        return 'Error de xarxa. Comprova la connexió.';
      case 'too-many-requests':
        return 'Massa intents. Torna-ho a provar més tard.';
      default:
        return 'Error d\'autenticació: $code';
    }
  }
}
