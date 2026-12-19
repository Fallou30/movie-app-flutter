import 'package:cached_network_image/cached_network_image.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/critique.dart';
import '../models/film.dart';
import '../models/film_details.dart';
import '../providers/critique_provider.dart';
import '../providers/film_provider.dart';
import '../providers/session_provider.dart';
import '../services/api_service.dart';
import 'trailer_page.dart';

class DetailsFilmPage extends StatefulWidget {
  const DetailsFilmPage({super.key});

  @override
  State<DetailsFilmPage> createState() => _DetailsFilmPageState();
}

class _DetailsFilmPageState extends State<DetailsFilmPage> {
  Film? _film;
  FilmDetails? _details;
  bool _chargement = true;
  bool _erreur = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_film == null) {
      _film = ModalRoute.of(context)!.settings.arguments as Film;
      _charger();
    }
  }

  Future<void> _charger() async {
    try {
      final d = await ApiService.recupererDetails(_film!.id);
      if (!mounted) return;
      setState(() {
        _details = d;
        _chargement = false;
        _erreur = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _chargement = false;
        _erreur = true;
      });
    }
  }

  void _reessayer() {
    setState(() {
      _chargement = true;
      _erreur = false;
    });
    _charger();
  }

  Future<void> _lireBandeAnnonce() async {
    final reseau = await Connectivity().checkConnectivity();
    if (!mounted) return;
    if (reseau.contains(ConnectivityResult.none)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Connexion requise pour lire la bande-annonce.')));
      return;
    }
    final keys = _details?.trailerKeys ?? [];
    if (keys.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_details == null
              ? 'Bande-annonce disponible uniquement en ligne'
              : 'Aucune bande-annonce disponible')));
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => TrailerPage(videoKeys: keys, titre: _film!.titre),
    ));
  }

  Widget _image(String url, {BoxFit fit = BoxFit.cover}) {
    if (url.isEmpty) {
      return Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: const Icon(Icons.movie, size: 48, color: Colors.grey),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      placeholder: (_, __) => Container(color: Theme.of(context).colorScheme.surfaceContainerHighest),
      errorWidget: (_, __, ___) => Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: const Icon(Icons.broken_image, color: Colors.grey),
      ),
    );
  }

  String _duree(int minutes) =>
      '${minutes ~/ 60}h${(minutes % 60).toString().padLeft(2, '0')}';

  Widget _titreSection(String texte) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 8),
        child: Text(texte,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
      );

  @override
  Widget build(BuildContext context) {
    final film = _film!;
    final d = _details;
    final fp = context.watch<FilmProvider>();
    final estFavori = fp.favoris.contains(film);
    final estPlusTard = fp.regarderPlusTard.contains(film);
    final estHorsLigne = fp.filmsTelecharges.contains(film);

    final synopsis = (d != null && d.synopsis.isNotEmpty)
        ? d.synopsis
        : film.synopsis;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                film.titre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 16,
                    shadows: [Shadow(blurRadius: 6, color: Colors.black87)]),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  _image(d?.fondUrl ?? film.afficheUrl),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_chargement) const LinearProgressIndicator(),
                  if (_erreur)
                    Card(
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: ListTile(
                        leading: const Icon(Icons.wifi_off),
                        title: const Text('Détails complets indisponibles'),
                        subtitle: const Text('Vérifiez votre connexion.'),
                        trailing: TextButton(
                            onPressed: _reessayer,
                            child: const Text('Réessayer')),
                      ),
                    ),

                  // Année, durée, note
                  Wrap(
                    spacing: 16,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (film.anneeSortie > 0)
                        Text('${film.anneeSortie}',
                            style: const TextStyle(fontSize: 15)),
                      if (d?.dureeMinutes != null && d!.dureeMinutes! > 0)
                        Text(_duree(d.dureeMinutes!),
                            style: const TextStyle(fontSize: 15)),
                      if (d != null && d.nbVotes > 0)
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.star,
                              color: Color(0xFFFFC107), size: 20),
                          const SizedBox(width: 4),
                          Text(
                              '${d.noteMoyenne.toStringAsFixed(1)} / 10 (${d.nbVotes})',
                              style: const TextStyle(fontSize: 15)),
                        ]),
                    ],
                  ),

                  if (d != null && d.genres.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 0,
                      children: d.genres
                          .map((g) => Chip(
                                label: Text(g),
                                visualDensity: VisualDensity.compact,
                              ))
                          .toList(),
                    ),
                  ],

                  if (d?.slogan != null) ...[
                    const SizedBox(height: 8),
                    Text('« ${d!.slogan} »',
                        style: const TextStyle(
                            fontStyle: FontStyle.italic, color: Colors.grey)),
                  ],

                  // Actions
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _lireBandeAnnonce,
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Bande-annonce'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => estFavori
                            ? fp.supprimerFilmFavori(film)
                            : fp.ajouterFilmFavori(film),
                        icon: Icon(
                            estFavori ? Icons.favorite : Icons.favorite_border,
                            color: Colors.red),
                        label: Text(estFavori ? 'Favori' : 'Favoris'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => estPlusTard
                            ? fp.supprimerRegarderPlusTard(film)
                            : fp.ajouterRegarderPlusTard(film),
                        icon: Icon(estPlusTard
                            ? Icons.watch_later
                            : Icons.watch_later_outlined),
                        label: const Text('Plus tard'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => estHorsLigne
                            ? fp.supprimerFilmTelecharge(film)
                            : fp.ajouterFilmTelecharge(film),
                        icon: Icon(estHorsLigne
                            ? Icons.download_done
                            : Icons.download_outlined),
                        label: Text(estHorsLigne ? 'Hors ligne' : 'Sauvegarder'),
                      ),
                    ],
                  ),

                  // Synopsis
                  _titreSection('Synopsis'),
                  Text(synopsis, style: const TextStyle(fontSize: 16, height: 1.5)),

                  if (d?.realisateur != null) ...[
                    const SizedBox(height: 12),
                    Text.rich(TextSpan(children: [
                      const TextSpan(
                          text: 'Réalisateur : ',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      TextSpan(text: d!.realisateur),
                    ])),
                  ],

                  // Distribution
                  if (d != null && d.acteurs.isNotEmpty) ...[
                    _titreSection('Distribution'),
                    SizedBox(
                      height: 150,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: d.acteurs.length,
                        itemBuilder: (_, i) {
                          final a = d.acteurs[i];
                          return Container(
                            width: 92,
                            margin: const EdgeInsets.only(right: 8),
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: 38,
                                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                                  backgroundImage: a.photoUrl != null
                                      ? CachedNetworkImageProvider(a.photoUrl!)
                                      : null,
                                  child: a.photoUrl == null
                                      ? const Icon(Icons.person, size: 36)
                                      : null,
                                ),
                                const SizedBox(height: 6),
                                Text(a.nom,
                                    maxLines: 2,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600)),
                                Text(a.role,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontSize: 11, color: Colors.grey[600])),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  // Films similaires
                  if (d != null && d.similaires.isNotEmpty) ...[
                    _titreSection('Films similaires'),
                    SizedBox(
                      height: 160,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: d.similaires.length,
                        itemBuilder: (_, i) {
                          final f = d.similaires[i];
                          return GestureDetector(
                            onTap: () => Navigator.pushNamed(context, '/details',
                                arguments: f),
                            child: Container(
                              width: 105,
                              margin: const EdgeInsets.only(right: 8),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: _image(f.afficheUrl),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  // Commentaires
                  const Divider(height: 40),
                  _CritiquesSection(filmId: film.id),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class _CritiquesSection extends StatefulWidget {
  final int filmId;
  const _CritiquesSection({required this.filmId});

  @override
  State<_CritiquesSection> createState() => _CritiquesSectionState();
}
class _CritiquesSectionState extends State<_CritiquesSection> {

  
  final _contenuCtrl = TextEditingController();
  int _note = 0; // 0 = aucune étoile choisie

  static const _or = Color(0xFFFFC107);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CritiqueProvider>().chargerCritiquesPourFilm(widget.filmId);
    });
  }

  @override
  void dispose() {
    _contenuCtrl.dispose();
    super.dispose();
  }

  // Affichage des étoiles (lecture seule)
  Widget _etoiles(int note, {double taille = 18}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (i) => Icon(
          i < note ? Icons.star : Icons.star_border,
          color: _or,
          size: taille,
        ),
      ),
    );
  }

  // Sélecteur d'étoiles (on tape pour noter)
  Widget _selecteurEtoiles() {
    return Row(
      children: List.generate(5, (i) {
        final etoile = i + 1;
        return GestureDetector(
          onTap: () => setState(() => _note = etoile),
          child: Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Icon(
              etoile <= _note ? Icons.star : Icons.star_border,
              color: _or,
              size: 36,
            ),
          ),
        );
      }),
    );
  }

  Future<void> _envoyer(CritiqueProvider provider) async {
    final messenger = ScaffoldMessenger.of(context);
    final texte = _contenuCtrl.text.trim();

    if (_note == 0) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Touchez une étoile pour noter.')));
      return;
    }
    if (texte.isEmpty) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Veuillez écrire votre commentaire.')));
      return;
    }

        await provider.ajouterCritique(Critique(
      filmId: widget.filmId,
      contenu: texte,
      note: _note,
    ));
    if (!mounted) return;
    _contenuCtrl.clear();
    FocusScope.of(context).unfocus();
    setState(() => _note = 0);
    messenger.showSnackBar(
        const SnackBar(content: Text('Commentaire ajouté avec succès !')));

  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CritiqueProvider>();
    final commentaires = provider.getCritiquesPourFilm(widget.filmId);
    final monUid = context.read<SessionProvider>().user?.uid;
    final moyenne = commentaires.isEmpty
        ? 0.0
        : commentaires.fold<int>(0, (s, c) => s + c.note) / commentaires.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Commentaires (${commentaires.length})',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        if (commentaires.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(children: [
            _etoiles(moyenne.round(), taille: 20),
            const SizedBox(width: 8),
            Text('${moyenne.toStringAsFixed(1)} / 5 · communauté'),
          ]),
        ],
        const SizedBox(height: 8),
        if (commentaires.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Aucun commentaire pour le moment.',
                style: TextStyle(color: Colors.grey)),
          ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: commentaires.length,
          itemBuilder: (_, i) {
            final c = commentaires[i];
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Row(children: [
                Expanded(
                  child: Text(c.auteur ?? 'Anonyme',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                _etoiles(c.note, taille: 16),
              ]),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(c.contenu),
              ),
              // Seul l'auteur peut supprimer son commentaire
              trailing: c.uid == monUid
                  ? IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => provider.supprimerCritique(c),
                    )
                  : null,
            );
          },
        ),
        const Divider(height: 32),
        const Text('Votre note',
            style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        _selecteurEtoiles(),
        const SizedBox(height: 12),
        TextField(
          controller: _contenuCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Votre commentaire',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: () => _envoyer(provider),
          child: const Text('Ajouter Commentaire'),
        ),
      ],
    );
  }
}