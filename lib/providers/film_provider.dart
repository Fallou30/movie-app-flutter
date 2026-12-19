import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/film.dart';
import '../providers/database_helper.dart';
import '../services/api_service.dart';
import '../services/cloud_service.dart';

class FilmProvider with ChangeNotifier {
  List<Film> _filmsPlayingNow = [];
  List<Film> _filmsPopulaires = [];
  List<Film> _filmsDecouvrir = [];
  List<Film> _filmsTelecharges = [];
  List<Film> _regarderPlusTard = [];
  List<Film> _favoris = [];
  List<Film> _resultats = [];
  String _rechercheQuery = '';
  Timer? _debounce;
  List<Film> _suggestions = [];
  String _derniereSuggestion = '';
  List<Film> get suggestions => _suggestions;
  final CloudService _cloud = CloudService();
  String? _uid;
  StreamSubscription<List<Film>>? _subFavoris;
  StreamSubscription<List<Film>>? _subPlusTard;
  bool _horsLigne = false;
  bool _chargement = true;
  bool get horsLigne => _horsLigne;
  bool get chargement => _chargement;

  void chargerSuggestions(String query) {
    _debounce?.cancel();
    final q = query.trim();
    _derniereSuggestion = q;

    if (q.isEmpty) {
      _suggestions = [];
      notifyListeners();
      return;
    }

    // Attend 300 ms après la dernière lettre pour ne pas spammer l'API
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      List<Film> res;
      try {
        res = await _estEnLigne()
            ? await ApiService.chercherFilms(q)
            : await _db.rechercherFilmsLocal(q);
      } catch (_) {
        res = await _db.rechercherFilmsLocal(q);
      }
      // Ignore la réponse si l'utilisateur a continué à taper entre-temps
      if (q != _derniereSuggestion) return;
      _suggestions = res.take(8).toList();
      notifyListeners();
    });
  }
  // Appelée à chaque connexion / déconnexion
  void definirUtilisateur(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _subFavoris?.cancel();
    _subPlusTard?.cancel();
    _favoris = [];
    _regarderPlusTard = [];

    if (uid == null) {
      scheduleMicrotask(notifyListeners);
      return;
    }
    _subFavoris = _cloud.flux(uid, 'favoris').listen((l) {
      _favoris = l;
      notifyListeners();
    }, onError: (_) {});
    _subPlusTard = _cloud.flux(uid, 'plus_tard').listen((l) {
      _regarderPlusTard = l;
      notifyListeners();
    }, onError: (_) {});
  }
  void effacerSuggestions() {
    _debounce?.cancel();
    _suggestions = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _subFavoris?.cancel();
    _subPlusTard?.cancel();
    super.dispose();
  }
  List<Film> get filmsPlayingNow => _filmsPlayingNow;
  List<Film> get filmsPopulaires => _filmsPopulaires;
  List<Film> get filmsDecouvrir => _filmsDecouvrir;
  List<Film> get filmsTelecharges => _filmsTelecharges;
  List<Film> get regarderPlusTard => _regarderPlusTard;
  List<Film> get favoris => _favoris;
  List<Film> get resultats => _resultats;
  String get rechercheQuery => _rechercheQuery;

  final DatabaseHelper _db = DatabaseHelper();

  FilmProvider() {
    chargerFilms();
  }

  Future<bool> _estEnLigne() async {
    final r = await Connectivity().checkConnectivity();
    return !r.contains(ConnectivityResult.none);
  }

  Future<void> chargerFilmsHorsLigne() async {
    _filmsTelecharges = await _db.recupererFilmsTelecharges();
    notifyListeners();
  }

  Future<void> chargerFilms() async {
    // 1. Affichage immédiat de ce qui est enregistré
    if (_filmsPlayingNow.isEmpty &&
        _filmsPopulaires.isEmpty &&
        _filmsDecouvrir.isEmpty) {
      _filmsPlayingNow = await _lire('cache_playing');
      _filmsPopulaires = await _lire('cache_populaires');
      _filmsDecouvrir = await _lire('cache_decouvrir');
      notifyListeners();
    }
    await chargerFilmsHorsLigne();

    // 2. Rafraîchissement depuis le réseau, liste par liste
    var echec = false;
    Future<List<Film>> essayer(Future<List<Film>> Function() api, String cle,
        List<Film> actuel) async {
      try {
        final liste = await api();
        _sauver(cle, liste);
        return liste;
      } catch (e) {
        echec = true;
        debugPrint('Chargement $cle: $e');
        return actuel; // on garde ce qui est affiché
      }
    }

    final r = await Future.wait([
      essayer(ApiService.listeFilmsPlayingNow, 'cache_playing', _filmsPlayingNow),
      essayer(ApiService.listeFilmsPopulaires, 'cache_populaires', _filmsPopulaires),
      essayer(ApiService.listeFilmsDecouvrir, 'cache_decouvrir', _filmsDecouvrir),
    ]);
    _filmsPlayingNow = r[0];
    _filmsPopulaires = r[1];
    _filmsDecouvrir = r[2];
    _horsLigne = echec;

    // 3. Ancienne base locale si le cache est encore vide
    if (_filmsPlayingNow.isEmpty &&
        _filmsPopulaires.isEmpty &&
        _filmsDecouvrir.isEmpty) {
      _filmsPlayingNow = await _db.recupererFilms();
    }
    _chargement = false;
    notifyListeners();

    // 4. Garde les films en base pour la recherche locale
    if (!echec) {
      for (final f in [...r[0], ...r[1], ...r[2]]) {
        await _db.cacherFilm(f);
      }
    }
  }

  Future<void> rechercherFilms(String query) async {
    _rechercheQuery = query;
    try {
      _resultats = (query.isNotEmpty && await _estEnLigne())
          ? await ApiService.chercherFilms(query)
          : await _db.rechercherFilmsLocal(query);
    } catch (e) {
      _resultats = await _db.rechercherFilmsLocal(query);
    }
    notifyListeners();
  }
  void ajouterFilmFavori(Film f) {
    if (_uid == null || _favoris.contains(f)) return;
    _cloud.ajouter(_uid!, 'favoris', f);
  }

  void supprimerFilmFavori(Film f) {
    if (_uid == null) return;
    _cloud.retirer(_uid!, 'favoris', f.id);
  }

  void ajouterRegarderPlusTard(Film f) {
    if (_uid == null || _regarderPlusTard.contains(f)) return;
    _cloud.ajouter(_uid!, 'plus_tard', f);
  }

  void supprimerRegarderPlusTard(Film f) {
    if (_uid == null) return;
    _cloud.retirer(_uid!, 'plus_tard', f.id);
  }
  Future<void> ajouterFilmTelecharge(Film f) async {
    await _db.marquerTelecharge(f, true);
    _filmsTelecharges = await _db.recupererFilmsTelecharges();
    notifyListeners();
  }

  Future<void> supprimerFilmTelecharge(Film f) async {
    await _db.marquerTelecharge(f, false);
    _filmsTelecharges = await _db.recupererFilmsTelecharges();
    notifyListeners();
  }
  Future<void> _sauver(String cle, List<Film> films) => _db.sauverCache(
    cle, jsonEncode(films.map((f) => f.toMap()).toList()));

  Future<List<Film>> _lire(String cle) async {
    final s = await _db.lireCache(cle);
    if (s == null) return [];
    try {
      return (jsonDecode(s) as List)
          .map((m) => Film.fromMap(Map<String, dynamic>.from(m)))
          .toList();
    } catch (_) {
      return [];
    }
  }
}