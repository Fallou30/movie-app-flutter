import 'package:flutter/foundation.dart';
import '../models/film.dart';
import '../providers/database_helper.dart';
import '../services/api_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class FilmProvider with ChangeNotifier {
  List<Film> _filmsPlayingNow = [];
  List<Film> _filmsPopulaires = [];
  List<Film> _filmsDecouvrir = [];
  List<Film> _filmsTelecharges = []; // Films téléchargés
  List<Film> _regarderPlusTard = [];
  List<Film> _favoris = []; // Films favoris
 
  List<Film> get filmsPlayingNow => _filmsPlayingNow;
  List<Film> get filmsPopulaires => _filmsPopulaires;
  List<Film> get filmsDecouvrir => _filmsDecouvrir;
  List<Film> get filmsTelecharges => _filmsTelecharges; // Films téléchargés
  List<Film> get regarderPlusTard => _regarderPlusTard;
  List<Film> get favoris => _favoris; // Films favoris

  final DatabaseHelper _databaseHelper = DatabaseHelper();

  FilmProvider() {
    chargerFilmsHorsLigne();
    chargerFilms();
  }

  String _rechercheQuery = '';

  String get rechercheQuery => _rechercheQuery;

  void setRechercheQuery(String query) {
    _rechercheQuery = query;
    notifyListeners();
  }

  Future<void> chargerFilmsHorsLigne() async {
  _filmsTelecharges = await _databaseHelper.recupererFilmsTelecharges();
  _favoris = await _databaseHelper.recupererFilmsFavoris(); // Ajoutez une méthode pour récupérer les favoris
  _regarderPlusTard= await _databaseHelper.recupererFilmsRegarderPutard();
  _filmsTelecharges= await _databaseHelper.recupererFilmsTelecharges();
  notifyListeners();
}
void ajouterFilmFavori(Film film) async {
  if (!_favoris.contains(film)) {
    _favoris.add(film);
    await _databaseHelper.ajouterFilm(film); // Assurez-vous d'avoir une méthode pour ajouter aux favoris
    notifyListeners();
  }
}


  Future<void> rechercherFilms(String query) async {
    var connectivityResult = await Connectivity().checkConnectivity();

    // ignore: unrelated_type_equality_checks
    if (connectivityResult == ConnectivityResult.none) {
      // Chargement des films depuis la base de données locale
      _filmsPlayingNow = await _databaseHelper.recupererFilms();
    } else {
      if (query.isNotEmpty) {
        // Recherche dans les films en jouant actuellement
        _filmsPlayingNow = await ApiService.chercherFilms(query);
        _filmsPopulaires = await ApiService.listeFilmsPopulaires(); // Optionnel, pour mise à jour
        _filmsDecouvrir = await ApiService.listeFilmsDecouvrir(); // Optionnel, pour mise à jour
      } else {
        await chargerFilms();
      }
    }
    notifyListeners();
  }

  void ajouterFilmTelecharge(Film film) async {
    try {
      if (!_filmsTelecharges.contains(film)) {
        _filmsTelecharges.add(film);
        await _databaseHelper.stockerFilm(film);
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lors de l\'ajout du film téléchargé: $e');
      }
    }
  }

  Future<void> chargerFilms() async {
  var connectivityResult = await Connectivity().checkConnectivity();

  // ignore: unrelated_type_equality_checks
  if (connectivityResult != ConnectivityResult.none) {
    await Future.wait([
      chargerFilmsPlayingNow(),
      chargerFilmsPopulaires(),
      chargerFilmsDecouvrir(),
    ]);
  } else {
    // Charger les films hors ligne si pas de connexion
    await Future.wait([
      chargerFilmsHorsLigne(),
      chargerFilmsHorsLigne(),
      chargerFilmsHorsLigne(),
    ]);
  }
  notifyListeners();
}

  Future<void> chargerFilmsPlayingNow() async {
    _filmsPlayingNow = await ApiService.listeFilmsPlayingNow();
    for (var film in _filmsPlayingNow) {
      await _databaseHelper.stockerFilm(film);
    }
    notifyListeners();
  }

  Future<void> chargerFilmsPopulaires() async {
    _filmsPopulaires = await ApiService.listeFilmsPopulaires();
    for (var film in _filmsPopulaires) {
      await _databaseHelper.stockerFilm(film);
    }
    notifyListeners();
  }

  Future<void> chargerFilmsDecouvrir() async {
    _filmsDecouvrir = await ApiService.listeFilmsDecouvrir();
    for (var film in _filmsDecouvrir) {
      await _databaseHelper.stockerFilm(film);
    }
    notifyListeners();
  }

  void ajouterRegarderPlusTard(Film film) async {
    if (!_regarderPlusTard.contains(film)) {
      _regarderPlusTard.add(film);
      await _databaseHelper.stockerFilm(film);
      notifyListeners();
    }
  }

  void supprimerFilmTelecharge(Film film) async {
    _filmsTelecharges.remove(film);
    await _databaseHelper.supprimerFilm(film); // Méthode à implémenter
    notifyListeners();
  }

  void supprimerFilmFavori(Film film) async {
    _favoris.remove(film);
    await _databaseHelper.supprimerFilm(film); // Méthode à implémenter
    notifyListeners();
  }

  void supprimerRegarderPlusTard(Film film) async {
    _regarderPlusTard.remove(film);
    notifyListeners();
  }

  void supprimerFilm(Film film) async {
    _filmsPlayingNow.remove(film);
    await _databaseHelper.supprimerFilm(film);
    notifyListeners();
  }
}
