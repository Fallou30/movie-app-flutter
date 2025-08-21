// ignore_for_file: equal_keys_in_map

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'providers/film_provider.dart';
import 'pages/accueil_page.dart';
import 'pages/favoris_page.dart';
import 'pages/regarder_plus_tard_page.dart';
import 'pages/films_telecharges_page.dart';
import 'pages/details_film_page.dart';
import 'pages/resultat_recherche_page.dart'; // Assurez-vous que le chemin est correct
import 'providers/critique_provider.dart';
Future<void> supprimerBaseDeDonnees() async {
  final path = join(await getDatabasesPath(), 'films.db');
  await deleteDatabase(path); // Passer le chemin à deleteDatabase
}

void main() async {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FilmProvider()),
        ChangeNotifierProvider(create: (_) => CritiqueProvider()), // Ajoutez ce Provider ici
      ],
      child: MaterialApp(
        title: 'Film App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        debugShowCheckedModeBanner: false,
        home: const AccueilPage(),
        routes: {
          '/favoris': (context) => const FavorisPage(),
          '/regarder-plus-tard': (context) => const RegarderPlusTardPage(),
          '/films-telecharges': (context) => FilmsTelechargesPage(),
          '/details-film': (context) => const DetailsFilmPage(),
          '/resultats-recherche': (context) => const ResultatsRecherchePage(),
          '/details': (context) => const DetailsFilmPage(),
        },
      ),
    );
  }
}
