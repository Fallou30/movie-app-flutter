import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/film_provider.dart';
import 'accueil_page.dart';
import 'favoris_page.dart';
import 'regarder_plus_tard_page.dart';
import 'films_telecharges_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _index = 0;

  final List<Widget> _pages = [
    const AccueilPage(),
    const FavorisPage(),
    const RegarderPlusTardPage(),
    const FilmsTelechargesPage(),
  ];

  Widget _icone(IconData icone, int nombre) => Badge(
        isLabelVisible: nombre > 0,
        label: Text('$nombre'),
        child: Icon(icone),
      );

  @override
  Widget build(BuildContext context) {
    final fp = context.watch<FilmProvider>();

    return PopScope(
      // Retour Android : revient d'abord à l'accueil avant de quitter
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _index = 0);
      },
      child: Scaffold(
        // Évite que le clavier pousse la barre du bas vers le haut
        resizeToAvoidBottomInset: false,
        body: IndexedStack(index: _index, children: _pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) {
            FocusScope.of(context).unfocus();
            setState(() => _index = i);
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Accueil',
            ),
            NavigationDestination(
              icon: _icone(Icons.favorite_border, fp.favoris.length),
              selectedIcon: _icone(Icons.favorite, fp.favoris.length),
              label: 'Favoris',
            ),
            NavigationDestination(
              icon: _icone(Icons.watch_later_outlined, fp.regarderPlusTard.length),
              selectedIcon: _icone(Icons.watch_later, fp.regarderPlusTard.length),
              label: 'Plus tard',
            ),
            NavigationDestination(
              icon: _icone(Icons.download_outlined, fp.filmsTelecharges.length),
              selectedIcon: _icone(Icons.download_done, fp.filmsTelecharges.length),
              label: 'Hors ligne',
            ),
          ],
        ),
      ),
    );
  }
}