import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/film.dart';
import '../models/film_details.dart';
import '../providers/database_helper.dart';

const apiKey = String.fromEnvironment('TMDB_KEY');
const lienPopulaire = "https://api.themoviedb.org/3/movie/popular";
const lienFilmCourant = "https://api.themoviedb.org/3/movie/now_playing";
const lientDecouvrir = "https://api.themoviedb.org/3/movie/upcoming";

class ApiService {
  static Future<http.Response> _get(Uri uri) =>
    http.get(uri).timeout(const Duration(seconds: 12));
  static Future<List<Film>> chercherFilms(String query) async {
    final response = await _get(
      Uri.parse('https://api.themoviedb.org/3/search/movie?api_key=$apiKey&query=$query'),
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      final List<dynamic> results = jsonResponse['results'];
      return results.map((movie) => Film.fromJson(movie)).toList();
    } else {
      throw Exception('Échec de la recherche des films');
    }
  }

  static Future<List<Film>> listeFilms() async {
    return await listeFilmsPlayingNow();
  }

  static Future<List<Film>> listeFilmsPlayingNow() async {
    final response = await _get(
      Uri.parse('$lienFilmCourant?api_key=$apiKey'),
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      final List<dynamic> results = jsonResponse['results'];
      return results.map((movie) => Film.fromJson(movie)).toList();
    } else {
      throw Exception('Échec du chargement des films en cours');
    }
  }

  static Future<List<Film>> listeFilmsPopulaires() async {
    final response = await _get(
      Uri.parse('$lienPopulaire?api_key=$apiKey'),
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      final List<dynamic> results = jsonResponse['results'];
      return results.map((movie) => Film.fromJson(movie)).toList();
    } else {
      throw Exception('Échec du chargement des films populaires');
    }
  }

  

  static Future<List<Film>> listeFilmsDecouvrir() async {
    final response = await _get(
      Uri.parse('$lientDecouvrir?api_key=$apiKey'),
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      final List<dynamic> results = jsonResponse['results'];
      return results.map((movie) => Film.fromJson(movie)).toList();
    } else {
      throw Exception('Échec du chargement des films à découvrir');
    }
  }
  static Future<List<String>> recupererTrailersYoutube(int filmId) async {
    final r = await _get(Uri.parse(
        'https://api.themoviedb.org/3/movie/$filmId/videos?api_key=$apiKey'));
    if (r.statusCode != 200) return [];
    final List results = json.decode(r.body)['results'];
    final trailers = results
        .where((v) => v['site'] == 'YouTube' &&
            (v['type'] == 'Trailer' || v['type'] == 'Teaser'))
        .toList();
    // Les "Trailer" en premier
    trailers.sort((a, b) =>
        (a['type'] == 'Trailer' ? 0 : 1).compareTo(b['type'] == 'Trailer' ? 0 : 1));
    return trailers.map<String>((v) => v['key'] as String).toList();
  }
  static Future<FilmDetails> recupererDetails(int id) async {
    final db = DatabaseHelper();
    final cle = 'details_$id';
    try {
      final r = await _get(Uri.parse(
          'https://api.themoviedb.org/3/movie/$id?api_key=$apiKey&language=fr-FR'
          '&append_to_response=videos,credits,similar'
          '&include_video_language=fr,en,null'));
      if (r.statusCode != 200) throw Exception('Détails indisponibles');
      await db.sauverCache(cle, r.body);
      return FilmDetails.fromJson(json.decode(r.body));
    } catch (e) {
      // Hors ligne : on reprend la dernière fiche enregistrée
      final cache = await db.lireCache(cle);
      if (cache != null) return FilmDetails.fromJson(json.decode(cache));
      rethrow;
    }
  }
}
