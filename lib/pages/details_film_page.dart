import 'package:filmsmobileapp/models/critique.dart';
import 'package:filmsmobileapp/providers/critique_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/film.dart';
import '../providers/film_provider.dart';

class DetailsFilmPage extends StatelessWidget {
  const DetailsFilmPage({super.key});

  Widget _buildCritiquesSection(BuildContext context, int filmId) {
    final critiqueProvider = Provider.of<CritiqueProvider>(context);
    final critiques = critiqueProvider.getCritiquesPourFilm(filmId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Critiques', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: critiques.length,
          itemBuilder: (context, index) {
            final critique = critiques[index];
            return ListTile(
              title: Text(critique.contenu),
              subtitle: Text('Note: ${critique.note}'),
            );
          },
        ),
        _buildAjouterCritiqueForm(context, filmId),
      ],
    );
  }

  @override
Widget build(BuildContext context) {
  final Film film = ModalRoute.of(context)!.settings.arguments as Film;

  return Scaffold(
    appBar: AppBar(
      title: Text(film.titre),
      backgroundColor: const Color.fromARGB(255, 85, 253, 239),
    ),
    body: SingleChildScrollView(
      child: Column(
        children: [
          // Image du film
          SizedBox(
            height: 300,
            width: double.infinity,
            child: Image.network(
              film.afficheUrl,
              fit: BoxFit.cover, // ou BoxFit.contain, selon vos besoins
            ),
          ),
          // Section du synopsis et des boutons
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Affichage du synopsis
                Text(
                  film.synopsis,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
                const SizedBox(height: 20),
                // Bouton Ajouter aux Favoris
                ElevatedButton(
                  onPressed: () {
                    Provider.of<FilmProvider>(context, listen: false).ajouterFilmFavori(film);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${film.titre} ajouté aux favoris !')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 68, 217, 223),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('Ajouter aux Favoris'),
                ),
                const SizedBox(height: 10),
                // Bouton Regarder plus tard
                ElevatedButton(
                  onPressed: () {
                    Provider.of<FilmProvider>(context, listen: false).ajouterRegarderPlusTard(film);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${film.titre} ajouté à "Regarder plus tard" !')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 105, 243, 225),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('Regarder plus tard'),
                ),
                const SizedBox(height: 10),
                // Bouton Télécharger
                ElevatedButton(
                  onPressed: () {
                    // Logique de téléchargement
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${film.titre} téléchargé !')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 104, 213, 240),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('Télécharger'),
                ),
                const SizedBox(height: 20),
                // Section des critiques
                _buildCritiquesSection(context, film.id),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}


  Widget _buildAjouterCritiqueForm(BuildContext context, int filmId) {
    final formKey = GlobalKey<FormState>();
    String? contenu;
    int? note;

    return Form(
      key: formKey,
      child: Column(
        children: [
          TextFormField(
            decoration: const InputDecoration(labelText: 'Votre critique'),
            onSaved: (value) => contenu = value,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Veuillez entrer votre critique.';
              }
              return null;
            },
          ),
          TextFormField(
            decoration: const InputDecoration(labelText: 'Votre note (1-5)'),
            keyboardType: TextInputType.number,
            onSaved: (value) => note = int.tryParse(value ?? ''),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Veuillez entrer votre note.';
              }
              final parsedValue = double.tryParse(value);
              if (parsedValue == null || parsedValue < 1 || parsedValue > 5) {
                return 'La note doit être comprise entre 1 et 5.';
              }
              return null;
            },
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                formKey.currentState!.save();
                final nouvelleCritique = Critique(
                  id: 0,
                  filmId: filmId,
                  contenu: contenu!,
                  note: note!,
                );
                Provider.of<CritiqueProvider>(context, listen: false).ajouterCritique(nouvelleCritique);
                formKey.currentState!.reset(); // Réinitialise le formulaire après soumission
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Critique ajoutée avec succès !')),
                );
              }
            },
            child: const Text('Ajouter Critique'),
          ),
        ],
      ),
    );
  }
}
