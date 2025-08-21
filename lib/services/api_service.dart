import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/film.dart';

const apiKey = "6d37448ba5e0e5fda924c9b8d2fabbc3";
const lienPopulaire = "https://api.themoviedb.org/3/movie/popular";
const lienFilmCourant = "https://api.themoviedb.org/3/movie/now_playing";
const lientDecouvrir = "https://api.themoviedb.org/3/movie/upcoming";

class ApiService {
  static Future<List<Film>> chercherFilms(String query) async {
    final response = await http.get(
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
    final response = await http.get(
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
    final response = await http.get(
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
    final response = await http.get(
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
}
