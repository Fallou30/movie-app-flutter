import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/film.dart';

class CloudService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _liste(String uid, String nom) =>
      _db.collection('users').doc(uid).collection(nom);

  Stream<List<Film>> flux(String uid, String liste) {
    return _liste(uid, liste)
        .orderBy('ajouteLe', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => Film.fromMap(d.data())).toList());
  }

  void ajouter(String uid, String liste, Film f) {
    _liste(uid, liste).doc('${f.id}').set({
      ...f.toMap(),
      'ajouteLe': FieldValue.serverTimestamp(),
    }).catchError((e) {
      debugPrint('Firestore ajouter: $e');
    });
  }

  void retirer(String uid, String liste, int filmId) {
    _liste(uid, liste).doc('$filmId').delete().catchError((e) {
      debugPrint('Firestore retirer: $e');
    });
  }
}