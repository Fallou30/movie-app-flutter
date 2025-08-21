import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/film_provider.dart';

class ResultatsRecherchePage extends StatelessWidget {
  const ResultatsRecherchePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FilmProvider>(
      builder: (context, filmProvider, child) {
        // Récupérer tous les films après la recherche
        final films = [
          ...filmProvider.filmsPlayingNow,
          ...filmProvider.filmsPopulaires,
          ...filmProvider.filmsDecouvrir,
        ];

        // Filtrer les films selon la recherche si nécessaire
        final filteredFilms = films.where((film) => film.titre.toLowerCase().contains(filmProvider.rechercheQuery.toLowerCase())).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Résultats de la Recherche'),
          ),
          body: filteredFilms.isEmpty
              ? const Center(child: Text('Aucun film trouvé'))
              : ListView.builder(
                  itemCount: filteredFilms.length,
                  itemBuilder: (context, index) {
                    final film = filteredFilms[index];
                    return ListTile(
                      leading: Image.network(
                        film.afficheUrl,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.error, color: Colors.red);
                        },
                      ),
                      title: Text(film.titre),
                      subtitle: Text('Sortie : ${film.anneeSortie}'),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/details-film',
                          arguments: film,
                        );
                      },
                    );
                  },
                ),
        );
      },
    );
  }
}
