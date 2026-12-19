class Film {
  final int id; // Assurez-vous que c'est bien un int
  final String titre;
  final String synopsis;
  final String afficheUrl;
  final int anneeSortie;
  final bool estTelecharge;

  Film({
    required this.id,
    required this.titre,
    required this.synopsis,
    required this.afficheUrl,
    required this.anneeSortie,
    required this.estTelecharge,
  });

  // Convertir un Film en Map pour l'insertion dans la base de données
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titre': titre,
      'synopsis': synopsis,
      'afficheUrl': afficheUrl,
      'anneeSortie': anneeSortie,
      'estTelecharge': estTelecharge ? 1 : 0, // Si estTelecharge est un booléen
    };
  }

  // Convertir un Map en Film
  factory Film.fromJson(Map<String, dynamic> json) {
    return Film(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()), // Assurez-vous que c'est un int
      titre: json['title'] ?? 'Titre non disponible',
      synopsis: json['overview'] ?? 'Synopsis non disponible', // Changement de 'synopsis' à 'overview'
      afficheUrl: json['poster_path'] != null
        ? 'https://image.tmdb.org/t/p/w500${json['poster_path']}'
        : '',
      anneeSortie: (json['release_date'] ?? '').toString().length >= 4
        ? int.tryParse(json['release_date'].substring(0, 4)) ?? 0
        : 0,
      estTelecharge: false, // Ajoutez une valeur par défaut si nécessaire
    );
  }

  // Convertir un Map de la base de données en Film
  factory Film.fromMap(Map<String, dynamic> map) {
    return Film(
      id: map['id'],
      titre: map['titre'],
      synopsis: map['synopsis'],
      afficheUrl: map['afficheUrl'],
      anneeSortie: map['anneeSortie'],
      estTelecharge: map['estTelecharge'] == 1, // Convertir int en booléen
    );
  }
  @override
  bool operator ==(Object other) => other is Film && other.id == id;
  @override
  int get hashCode => id.hashCode;
}
