import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/critique.dart';

class CritiqueProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final Map<int, List<Critique>> _parFilm = {};
  final Map<int, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
      _abonnements = {};

  CollectionReference<Map<String, dynamic>> _col(int filmId) =>
      _db.collection('films').doc('$filmId').collection('commentaires');

  List<Critique> getCritiquesPourFilm(int filmId) => _parFilm[filmId] ?? [];

  // Écoute en direct les commentaires d'un film (un seul abonnement par film)
  Future<void> chargerCritiquesPourFilm(int filmId) async {
    if (_abonnements.containsKey(filmId)) return;
    _abonnements[filmId] = _col(filmId)
        .orderBy('date', descending: true)
        .snapshots()
        .listen((snap) {
      _parFilm[filmId] = snap.docs.map(Critique.fromFirestore).toList();
      notifyListeners();
    }, onError: (e) => debugPrint('Commentaires: $e'));
  }

  Future<void> ajouterCritique(Critique c) async {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) return;
    final nom = (u.displayName?.trim().isNotEmpty ?? false)
        ? u.displayName!
        : (u.email?.split('@').first ?? 'Utilisateur');

    final complet = Critique(
      filmId: c.filmId,
      contenu: c.contenu,
      note: c.note,
      uid: u.uid,
      auteur: nom,
    );
    // Pas de await : hors ligne, la confirmation n'arrive qu'au retour du réseau
    _col(c.filmId).add(complet.toFirestore()).catchError((e) {
      debugPrint('Ajout commentaire: $e');
      throw e;
    });
  }

  Future<void> supprimerCritique(Critique c) async {
    if (c.id == null) return;
    _col(c.filmId).doc(c.id).delete().catchError((e) {
      debugPrint('Suppression commentaire: $e');
    });
  }

  @override
  void dispose() {
    for (final s in _abonnements.values) {
      s.cancel();
    }
    super.dispose();
  }
}