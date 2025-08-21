import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/film_provider.dart';

class RegarderPlusTardPage extends StatelessWidget {
  const RegarderPlusTardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final filmProvider = Provider.of<FilmProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('À Regarder Plus Tard'),
        backgroundColor: const Color.fromARGB(255, 43, 34, 170),
      ),
      body: filmProvider.regarderPlusTard.isEmpty
          ? const Center(
              child: Text(
                'Aucun film à regarder plus tard trouvé.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: filmProvider.regarderPlusTard.length,
              itemBuilder: (context, index) {
                final film = filmProvider.regarderPlusTard[index];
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
                        filmProvider.supprimerRegarderPlusTard(film);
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
