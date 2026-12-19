import 'film.dart';

class Acteur {
  final String nom;
  final String role;
  final String? photoUrl;
  Acteur({required this.nom, required this.role, this.photoUrl});
}

class FilmDetails {
  final String synopsis;
  final String? slogan;
  final int? dureeMinutes;
  final List<String> genres;
  final double noteMoyenne;
  final int nbVotes;
  final String? realisateur;
  final String? fondUrl;
  final List<Acteur> acteurs;
  final List<Film> similaires;
  final List<String> trailerKeys;

  FilmDetails({
    required this.synopsis,
    this.slogan,
    this.dureeMinutes,
    required this.genres,
    required this.noteMoyenne,
    required this.nbVotes,
    this.realisateur,
    this.fondUrl,
    required this.acteurs,
    required this.similaires,
    required this.trailerKeys,
  });

  factory FilmDetails.fromJson(Map<String, dynamic> j) {
    final credits = (j['credits'] as Map<String, dynamic>?) ?? {};

    final acteurs = ((credits['cast'] as List?) ?? [])
        .take(15)
        .map<Acteur>((c) => Acteur(
              nom: c['name'] ?? '',
              role: c['character'] ?? '',
              photoUrl: c['profile_path'] != null
                  ? 'https://image.tmdb.org/t/p/w185${c['profile_path']}'
                  : null,
            ))
        .toList();

    String? realisateur;
    for (final c in (credits['crew'] as List?) ?? []) {
      if (c['job'] == 'Director') {
        realisateur = c['name'];
        break;
      }
    }

    final videos = ((j['videos']?['results']) as List?) ?? [];
    List<String> cles(String type) => videos
        .where((v) => v['site'] == 'YouTube' && v['type'] == type)
        .map<String>((v) => v['key'] as String)
        .toList();

    final similaires = (((j['similar']?['results']) as List?) ?? [])
        .map<Film>((m) => Film.fromJson(m as Map<String, dynamic>))
        .take(12)
        .toList();

    return FilmDetails(
      synopsis: (j['overview'] ?? '').toString(),
      slogan: (j['tagline'] ?? '').toString().isEmpty ? null : j['tagline'],
      dureeMinutes: j['runtime'] as int?,
      genres: ((j['genres'] as List?) ?? [])
          .map<String>((g) => g['name'].toString())
          .toList(),
      noteMoyenne: ((j['vote_average'] ?? 0) as num).toDouble(),
      nbVotes: (j['vote_count'] ?? 0) as int,
      realisateur: realisateur,
      fondUrl: j['backdrop_path'] != null
          ? 'https://image.tmdb.org/t/p/w780${j['backdrop_path']}'
          : null,
      acteurs: acteurs,
      similaires: similaires,
      trailerKeys: [...cles('Trailer'), ...cles('Teaser')],
    );
  }
}