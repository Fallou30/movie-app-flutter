import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/film_provider.dart';
import '../models/film.dart';

class AccueilPage extends StatefulWidget {
  const AccueilPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _AccueilPageState createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  String searchQuery = ''; // Stocker la requête de recherche

  @override
  void initState() {
    super.initState();
    Provider.of<FilmProvider>(context, listen: false).chargerFilms();
  }

  @override
  Widget build(BuildContext context) {
    final filmProvider = Provider.of<FilmProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accueil', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 78, 34, 236),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              _showPopupMenu(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: TextField(
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Rechercher un film...',
                        icon: Icon(Icons.search),
                      ),
                      onChanged: (query) {
                        setState(() {
                          searchQuery = query; // Mettre à jour la requête
                        });
                      },
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.search), // Bouton de recherche
                  onPressed: () {
                    if (searchQuery.isNotEmpty) {
                      filmProvider.rechercherFilms(searchQuery);
                      Navigator.pushNamed(context,
                          '/resultats-recherche'); // Naviguer vers les résultats
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: [
                  _buildFilmSection(
                      'Films à l\'affiche', filmProvider.filmsPlayingNow),
                  _buildFilmSection(
                      'Films populaires', filmProvider.filmsPopulaires),
                  _buildFilmSection('À découvrir', filmProvider.filmsDecouvrir),
                ],
              ),
            ),
          ],
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 20, 157, 236),
              ),
              child: Text(
                'Menu',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Mes Favoris'),
              onTap: () {
                Navigator.pushNamed(context, '/favoris');
              },
            ),
            ListTile(
              leading: const Icon(Icons.watch_later),
              title: const Text('À regarder plus tard'),
              onTap: () {
                Navigator.pushNamed(context, '/regarder-plus-tard');
              },
            ),
            ListTile(
              leading: const Icon(Icons.download),
              title: const Text('Téléchargements'),
              onTap: () {
                Navigator.pushNamed(context, '/films-telecharges');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showPopupMenu(BuildContext context) {
    showMenu(
      context: context,
      position: const RelativeRect.fromLTRB(100, 100, 0, 0),
      items: [
        PopupMenuItem(
          child: ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text('Mes Favoris'),
            onTap: () {
              Navigator.pushNamed(context, '/favoris');
            },
          ),
        ),
        PopupMenuItem(
          child: ListTile(
            leading: const Icon(Icons.watch_later),
            title: const Text('À regarder plus tard'),
            onTap: () {
              Navigator.pushNamed(context, '/regarder-plus-tard');
            },
          ),
        ),
        PopupMenuItem(
          child: ListTile(
            leading: const Icon(Icons.download),
            title: const Text('Téléchargements'),
            onTap: () {
              Navigator.pushNamed(context, '/films-telecharges');
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilmSection(String title, List<Film> films) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          SizedBox(
            height: 150,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: films.length,
              itemBuilder: (context, index) {
                final film = films[index];
                return Container(
                  width: 100,
                  margin: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      _showFilmOptions(context, film);
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.0),
                      child: Image.network(
                        film.afficheUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.error, color: Colors.red);
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showFilmOptions(BuildContext context, Film film) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Ajouter aux favoris'),
              onTap: () {
                Provider.of<FilmProvider>(context, listen: false)
                    .ajouterFilmFavori(film);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Film ajouté aux favoris')),
                );
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.watch_later),
              title: const Text('À regarder plus tard'),
              onTap: () {
                Provider.of<FilmProvider>(context, listen: false)
                    .ajouterRegarderPlusTard(film);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Film ajouté à regarder plus tard')),
                );
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.download),
              title: const Text('Télécharger'),
              onTap: () {
                Provider.of<FilmProvider>(context, listen: false)
                    .ajouterFilmTelecharge(film);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Film téléchargé')),
                );
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('Voir Détails'),
              onTap: () {
                Navigator.pop(context); // Ferme le modal avant de naviguer
                Navigator.pushNamed(context, '/details', arguments: film);
              },
            ),
          ],
        );
      },
    );
  }
}
