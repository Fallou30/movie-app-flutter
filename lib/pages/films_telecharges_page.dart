import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/film_provider.dart';


class FilmsTelechargesPage extends StatelessWidget {
  final TextEditingController _searchController = TextEditingController();

  FilmsTelechargesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final filmProvider = Provider.of<FilmProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Films Téléchargés'),
        backgroundColor:const Color.fromARGB(255, 165, 226, 241),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher des films...',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    // La recherche n'est pas nécessaire ici
                  },
                ),
              ),
            ),
          ),
        ),
      ),
      body: filmProvider.filmsTelecharges.isEmpty
          ? const Center(
              child: Text(
                'Aucun film téléchargé.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: filmProvider.filmsTelecharges.length,
              itemBuilder: (context, index) {
                final film = filmProvider.filmsTelecharges[index];
                return Card(
                  elevation: 5,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8.0),
                      child: Image.network(
                        film.afficheUrl,
                        width: 60,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 60,
                            height: 90,
                            color: Colors.grey[300],
                            child: const Icon(Icons.error, color: Colors.red),
                          );
                        },
                      ),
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
