import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/film_provider.dart';
import '../models/film.dart';
import '../providers/session_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/affiche.dart';

class AccueilPage extends StatefulWidget {
  const AccueilPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _AccueilPageState createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final filmProvider = Provider.of<FilmProvider>(context);
    final session = context.watch<SessionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accueil'),
        actions: [
          PopupMenuButton<ThemeMode>(
            icon: const Icon(Icons.brightness_6),
            tooltip: 'Thème',
            initialValue: context.watch<ThemeProvider>().mode,
            onSelected: context.read<ThemeProvider>().changer,
            itemBuilder: (_) => const [
              PopupMenuItem(value: ThemeMode.system, child: Text('Automatique')),
              PopupMenuItem(value: ThemeMode.light, child: Text('Clair')),
              PopupMenuItem(value: ThemeMode.dark, child: Text('Sombre')),
            ],
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle),
            tooltip: 'Compte',
            onSelected: (v) {
              if (v == 'logout') context.read<SessionProvider>().deconnexion();
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                enabled: false,
                child: Text(session.user?.displayName ?? session.user?.email ?? ''),
              ),
              const PopupMenuItem(value: 'logout', child: Text('Se déconnecter')),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(30),
              ),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Rechercher un film...',
                  icon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            filmProvider.effacerSuggestions();
                            setState(() {});
                          },
                        ),
                ),
                onChanged: (q) {
                  setState(() {});
                  context.read<FilmProvider>().chargerSuggestions(q);
                },
                onSubmitted: (q) async {
                  if (q.trim().isEmpty) return;
                  await context.read<FilmProvider>().rechercherFilms(q.trim());
                  if (!mounted) return;
                  // ignore: use_build_context_synchronously
                  Navigator.pushNamed(context, '/resultats-recherche');
                },
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: (_searchController.text.trim().isNotEmpty &&
                      filmProvider.suggestions.isNotEmpty)
                  ? _buildSuggestions(filmProvider.suggestions)
                  : _buildContenu(filmProvider),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildSuggestions(List<Film> films) {
    return ListView.separated(
      itemCount: films.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final film = films[i];
        return ListTile(
          leading: SizedBox(
            width: 40,
            child: Affiche(url: film.afficheUrl),
          ),
          title: Text(film.titre),
          subtitle: film.anneeSortie > 0 ? Text('${film.anneeSortie}') : null,
          onTap: () {
            FocusScope.of(context).unfocus();
            Navigator.pushNamed(context, '/details', arguments: film);
          },
        );
      },
    );
  }
  Widget _buildContenu(FilmProvider fp) {
    final vide = fp.filmsPlayingNow.isEmpty &&
        fp.filmsPopulaires.isEmpty &&
        fp.filmsDecouvrir.isEmpty;

    if (vide && fp.chargement) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vide) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 64, color: Colors.grey),
              const SizedBox(height: 12),
              const Text('Aucun film enregistré',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              const Text(
                'Connectez-vous à internet pour charger les films. '
                'Ils seront ensuite disponibles hors ligne.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: fp.chargerFilms,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: fp.chargerFilms,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (fp.horsLigne)
            Card(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: ListTile(
                leading: const Icon(Icons.wifi_off),
                title: const Text('Mode hors ligne'),
                subtitle: const Text('Derniers contenus enregistrés.'),
                trailing: TextButton(
                  onPressed: fp.chargerFilms,
                  child: const Text('Réessayer'),
                ),
              ),
            ),
          _buildFilmSection('Films à l\'affiche', fp.filmsPlayingNow),
          _buildFilmSection('Films populaires', fp.filmsPopulaires),
          _buildFilmSection('À découvrir', fp.filmsDecouvrir),
        ],
      ),
    );
  }
  Widget _buildFilmSection(String title, List<Film> films) {
    if (films.isEmpty) return const SizedBox.shrink();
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
                        child: Affiche(url: film.afficheUrl),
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
