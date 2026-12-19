import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/film.dart';
import '../providers/film_provider.dart';
import '../widgets/affiche.dart';

class FilmsTelechargesPage extends StatefulWidget {
  const FilmsTelechargesPage({super.key});

  @override
  State<FilmsTelechargesPage> createState() => _FilmsTelechargesPageState();
}

class _FilmsTelechargesPageState extends State<FilmsTelechargesPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Minuscules + suppression des accents courants pour comparer
  String _normaliser(String s) {
    const avec = 'àâäáãåçéèêëíìîïñóòôöõúùûüýÿœæ';
    const sans = 'aaaaaaceeeeiiiinooooouuuuyyoa';
    final buffer = StringBuffer();
    for (final c in s.toLowerCase().split('')) {
      final i = avec.indexOf(c);
      buffer.write(i >= 0 ? sans[i] : c);
    }
    return buffer.toString();
  }

  List<Film> _filtrer(List<Film> films) {
    final q = _normaliser(_query.trim());
    if (q.isEmpty) return films;
    return films.where((f) => _normaliser(f.titre).contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filmProvider = context.watch<FilmProvider>();
    final tous = filmProvider.filmsTelecharges;
    final films = _filtrer(tous);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Films Téléchargés'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Rechercher dans mes films...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                filled: true,
                fillColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
        ),
      ),
      body: tous.isEmpty
          ? const Center(
              child: Text(
                'Aucun film téléchargé.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : films.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Aucun résultat pour « ${_query.trim()} ».',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: films.length,
                  itemBuilder: (context, index) {
                    final film = films[index];
                    return Card(
                      elevation: 5,
                      margin: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: Affiche(url: film.afficheUrl, width: 60, height: 90),
                        ),
                        title: Text(
                          film.titre,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Sortie : ${film.anneeSortie}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            filmProvider.supprimerFilmTelecharge(film);
                          },
                        ),
                        onTap: () {
                          FocusScope.of(context).unfocus();
                          Navigator.pushNamed(
                            context,
                            '/details-film',
                            arguments: film,
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}