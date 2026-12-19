import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'providers/film_provider.dart';
import 'providers/critique_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/session_provider.dart';
import 'pages/main_page.dart';
import 'pages/login_page.dart';
import 'pages/favoris_page.dart';
import 'pages/regarder_plus_tard_page.dart';
import 'pages/films_telecharges_page.dart';
import 'pages/details_film_page.dart';
import 'pages/resultat_recherche_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

ThemeData _theme(Brightness b) => ThemeData(
      useMaterial3: true,
      brightness: b,
      colorSchemeSeed: const Color(0xFF4E22EC),
      appBarTheme: const AppBarTheme(centerTitle: true),
    );

// Affiche la connexion ou l'application selon l'état du compte
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    if (!session.initialise) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return session.estConnecte ? const MainPage() : const LoginPage();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SessionProvider()),
        // FilmProvider suit l'utilisateur connecté
        ChangeNotifierProxyProvider<SessionProvider, FilmProvider>(
          create: (_) => FilmProvider(),
          update: (_, session, film) =>
              film!..definirUtilisateur(session.user?.uid),
        ),
        ChangeNotifierProvider(create: (_) => CritiqueProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) => MaterialApp(
          title: 'Film App',
          debugShowCheckedModeBanner: false,
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          themeMode: theme.mode,
          home: const AuthGate(),
          routes: {
            '/favoris': (context) => const FavorisPage(),
            '/regarder-plus-tard': (context) => const RegarderPlusTardPage(),
            '/films-telecharges': (context) => const FilmsTelechargesPage(),
            '/details-film': (context) => const DetailsFilmPage(),
            '/details': (context) => const DetailsFilmPage(),
            '/resultats-recherche': (context) => const ResultatsRecherchePage(),
          },
        ),
      ),
    );
  }
}