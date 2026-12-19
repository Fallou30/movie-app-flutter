import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class SessionProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  StreamSubscription<User?>? _sub;
  User? _user;
  bool _initialise = false;

  User? get user => _user;
  bool get estConnecte => _user != null;
  bool get initialise => _initialise;

  String get nom {
    final n = _user?.displayName;
    if (n != null && n.trim().isNotEmpty) return n;
    return _user?.email?.split('@').first ?? 'Utilisateur';
  }

  SessionProvider() {
    _sub = _auth.authStateChanges().listen((u) {
      _user = u;
      _initialise = true;
      notifyListeners();
    });
  }

  // Les trois méthodes renvoient un message d'erreur, ou null si tout va bien
  Future<String?> connexion(String email, String mdp) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: mdp);
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    } catch (_) {
      return 'Une erreur est survenue. Réessayez.';
    }
  }

  Future<String?> inscription(String nom, String email, String mdp) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: mdp);
      await cred.user?.updateDisplayName(nom);
      await cred.user?.reload();
      _user = _auth.currentUser;
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    } catch (_) {
      return 'Une erreur est survenue. Réessayez.';
    }
  }

  Future<String?> reinitialiser(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    } catch (_) {
      return 'Une erreur est survenue. Réessayez.';
    }
  }

  Future<void> deconnexion() => _auth.signOut();

  String _message(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'Email ou mot de passe incorrect.';
      case 'email-already-in-use':
        return 'Un compte existe déjà avec cet email.';
      case 'weak-password':
        return 'Mot de passe trop faible (6 caractères minimum).';
      case 'invalid-email':
        return 'Adresse email invalide.';
      case 'network-request-failed':
        return 'Pas de connexion internet.';
      case 'too-many-requests':
        return 'Trop de tentatives. Réessayez plus tard.';
      default:
        return 'Erreur : ${e.code}';
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}