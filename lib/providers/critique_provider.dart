import 'package:flutter/material.dart';
import '/models/critique.dart';
import '/providers/database_helper.dart';

class CritiqueProvider with ChangeNotifier {
  final DatabaseHelper _databaseHelper = DatabaseHelper(); // Instance du DatabaseHelper
  List<Critique> _critiques = []; // Liste des critiques

  List<Critique> get critiques => _critiques;

  // Charger les critiques depuis la base de données pour un film spécifique
  Future<void> chargerCritiquesPourFilm(int filmId) async {
    _critiques = await _databaseHelper.recupererCritiquesPourFilm(filmId);
    notifyListeners();
  }

  Future<void> ajouterCritique(Critique critique) async {
    await _databaseHelper.ajouterCritique(critique); // Ajoute la critique à la base de données
    _critiques.add(critique); // Ajoute la critique à la liste locale
    notifyListeners();
  }
  List<Critique> getCritiquesPourFilm(int filmId) {
    // ignore: unrelated_type_equality_checks
    return _critiques.where((critique) => critique.filmId == filmId).toList();
  }
  Future<void> supprimerCritique(Critique critique) async {
    await _databaseHelper.supprimerFilmById(critique.id); // Supprime la critique de la base de données
    _critiques.remove(critique); // Supprime la critique de la liste locale
    notifyListeners();
  }
}
