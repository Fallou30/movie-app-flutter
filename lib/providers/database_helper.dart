import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '/models/film.dart';


class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'films.db');
    return openDatabase(
      path,
      version: 2,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('CREATE TABLE films(id INTEGER PRIMARY KEY, titre TEXT, synopsis TEXT, afficheUrl TEXT, anneeSortie INTEGER, estTelecharge INTEGER)');
        await db.execute('CREATE TABLE critiques(id INTEGER PRIMARY KEY AUTOINCREMENT, filmId INTEGER, contenu TEXT, note INTEGER, FOREIGN KEY(filmId) REFERENCES films(id) ON DELETE CASCADE)');
        await db.execute('CREATE TABLE favoris(id INTEGER PRIMARY KEY, filmId INTEGER UNIQUE, FOREIGN KEY(filmId) REFERENCES films(id) ON DELETE CASCADE)');
        await db.execute('CREATE TABLE regarder_plus_tard(id INTEGER PRIMARY KEY, filmId INTEGER UNIQUE, FOREIGN KEY(filmId) REFERENCES films(id) ON DELETE CASCADE)');
        await db.execute('CREATE TABLE cache_json(cle TEXT PRIMARY KEY, valeur TEXT, maj INTEGER)');
      },
      onUpgrade: (db, ancienne, nouvelle) async {
        if (ancienne < 2) {
          await db.execute(
              'CREATE TABLE IF NOT EXISTS cache_json(cle TEXT PRIMARY KEY, valeur TEXT, maj INTEGER)');
        }
      },
    );
  }

  Future<void> ajouterFilm(Film film) async {
    try {
      final db = await database;
      await db.insert('films', film.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (e) {
      // Gérez l'erreur (enregistrement dans un fichier de log, affichage d'un message, etc.)
      // ignore: avoid_print
      print('Erreur lors de l\'ajout du film: $e');
    }
  }


  Future<void> supprimerFilm(Film film) async {
    // Assure-toi que `id` est bien défini dans la classe Film
    final db = await database; // Obtient l'instance de la base de données
    await db.delete(
      'films', // Nom de la table des films
      where: 'id = ?', // Condition de suppression
      whereArgs: [film.id], // Argument de la condition
    );
  }

  Future<void> stockerFilm(Film film) async {
    final db = await database;
    await db.insert(
      'films',
      film.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  Future<void> sauverCache(String cle, String valeur) async {
    final db = await database;
    await db.insert(
      'cache_json',
      {'cle': cle, 'valeur': valeur, 'maj': DateTime.now().millisecondsSinceEpoch},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> lireCache(String cle) async {
    final db = await database;
    final r = await db.query('cache_json',
        where: 'cle = ?', whereArgs: [cle], limit: 1);
    return r.isEmpty ? null : r.first['valeur'] as String;
  }

  Future<List<Film>> recupererFilmsRegarderPutard()async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('regarder_plus_tard');
    return List.generate(maps.length, (i) {
      return Film.fromJson(maps[i]); // Assurez-vous que cette méthode existe dans votre classe Film
    });
  }
   
  // Méthodes pour les films

  Future<void> supprimerFilmById(int id) async {
    final db = await database;
    await db.delete(
      'films',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  Future<void> supprimerBaseDeDonnees() async {
    final path = join(await getDatabasesPath(), 'films.db');
    await deleteDatabase(path); // Appelle la méthode deleteDatabase de sqflite
  }



  // Met un film en cache sans écraser ses indicateurs (ex. estTelecharge)
  Future<void> cacherFilm(Film film) async {
    final db = await database;
    await db.insert('films', film.toMap(), conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<Film>> _filmsLies(String table) async {
    final db = await database;
    final maps = await db.rawQuery(
        'SELECT f.* FROM films f INNER JOIN $table t ON t.filmId = f.id');
    return maps.map(Film.fromMap).toList();
  }

  Future<void> _ajouterLien(String table, Film film) async {
    await cacherFilm(film);
    final db = await database;
    await db.insert(table, {'filmId': film.id}, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> _retirerLien(String table, int filmId) async {
    final db = await database;
    await db.delete(table, where: 'filmId = ?', whereArgs: [filmId]);
  }
  Future<void> ajouterFavori(Film f) => _ajouterLien('favoris', f);
  Future<void> supprimerFavori(int id) => _retirerLien('favoris', id);
  Future<List<Film>> recupererFilmsFavoris() => _filmsLies('favoris');

  Future<void> ajouterRegarderPlusTard(Film f) => _ajouterLien('regarder_plus_tard', f);
  Future<void> supprimerRegarderPlusTard(int id) => _retirerLien('regarder_plus_tard', id);
  Future<List<Film>> recupererFilmsRegarderPlusTard() => _filmsLies('regarder_plus_tard');

  Future<void> marquerTelecharge(Film film, bool valeur) async {
    await cacherFilm(film);
    final db = await database;
    await db.update('films', {'estTelecharge': valeur ? 1 : 0},
        where: 'id = ?', whereArgs: [film.id]);
  }

  Future<List<Film>> recupererFilmsTelecharges() async {
    final db = await database;
    final maps = await db.query('films', where: 'estTelecharge = 1');
    return maps.map(Film.fromMap).toList();
  }

  Future<List<Film>> recupererFilms() async {
    final db = await database;
    return (await db.query('films')).map(Film.fromMap).toList();
  }

  Future<List<Film>> rechercherFilmsLocal(String q) async {
    final db = await database;
    final maps = await db.query('films', where: 'titre LIKE ?', whereArgs: ['%$q%']);
    return maps.map(Film.fromMap).toList();
  }

  Future<void> supprimerCritique(int id) async {
    final db = await database;
    await db.delete('critiques', where: 'id = ?', whereArgs: [id]);
  }


}
