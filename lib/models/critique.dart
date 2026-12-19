import 'package:cloud_firestore/cloud_firestore.dart';

class Critique {
  final String? id;
  final int filmId;
  final String contenu;
  final int note;
  final String? uid;
  final String? auteur;
  final DateTime? date;

  Critique({
    this.id,
    required this.filmId,
    required this.contenu,
    required this.note,
    this.uid,
    this.auteur,
    this.date,
  });

  Map<String, dynamic> toFirestore() => {
        'filmId': filmId,
        'contenu': contenu,
        'note': note,
        'uid': uid,
        'auteur': auteur,
        'date': FieldValue.serverTimestamp(),
      };

  factory Critique.fromFirestore(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Critique(
      id: d.id,
      filmId: (m['filmId'] ?? 0) as int,
      contenu: (m['contenu'] ?? '') as String,
      note: (m['note'] ?? 0) as int,
      uid: m['uid'] as String?,
      auteur: m['auteur'] as String?,
      date: (m['date'] as Timestamp?)?.toDate(),
    );
  }
}