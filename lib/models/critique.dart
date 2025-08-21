class Critique {
  final int id; // Utilisez String si vous préférez les IDs en tant que chaînes
  final int filmId;
  final String contenu; // Renommé de 'critique' à 'contenu'
  final int note;

  Critique({
    required this.id,
    required this.filmId,
    required this.contenu, // Renommé ici aussi
    required this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'filmId': filmId,
      'contenu': contenu, // Renommé ici
      'note': note,
    };
  }

  factory Critique.fromMap(Map<String, dynamic> map) {
    return Critique(
      id: map['id'],
      filmId: map['filmId'],
      contenu: map['contenu'], // Renommé ici
      note: map['note'],
    );
  }
}
