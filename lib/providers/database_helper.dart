import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '/models/film.dart';
import '/models/critique.dart';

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
    onCreate: (db, version) {
      db.execute(
        '''
        CREATE TABLE films(
          id INTEGER PRIMARY KEY, 
          titre TEXT, 
          synopsis TEXT, 
          afficheUrl TEXT, 
          anneeSortie INTEGER, 
          estTelecharge INTEGER
        )
        '''
      );

      db.execute(
        '''
       CREATE TABLE critiques (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    filmId INTEGER,
    contenu TEXT, -- Renommé de 'critique' à 'contenu'
    note INTEGER,
    FOREIGN KEY(filmId) REFERENCES films(id) ON DELETE CASCADE
)

        '''
      );

      // Table pour les films favoris
      db.execute(
        '''
        CREATE TABLE favoris(
          id INTEGER PRIMARY KEY, 
          filmId INTEGER UNIQUE, 
          FOREIGN KEY(filmId) REFERENCES films(id) ON DELETE CASCADE
        )
        '''
      );

      // Table pour les films à regarder plus tard
      db.execute(
        '''
        CREATE TABLE regarder_plus_tard(
          id INTEGER PRIMARY KEY, 
          filmId INTEGER UNIQUE, 
          FOREIGN KEY(filmId) REFERENCES films(id) ON DELETE CASCADE
        )
        '''
      );

      db.execute(
        '''
        CREATE TABLE filmTelecharges(
          id INTEGER PRIMARY KEY, 
          filmId INTEGER UNIQUE, 
          FOREIGN KEY(filmId) REFERENCES films(id) ON DELETE CASCADE
        )
        '''
      );
    },
    version: 1,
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
  Future<List<Film>> recupererFilmsFavoris() async {
  final db = await database;
  final List<Map<String, dynamic>> maps = await db.query('favoris');
  return List.generate(maps.length, (i) {
    return Film.fromJson(maps[i]); // Assurez-vous que cette méthode existe dans votre classe Film
  });
}


Future<List<Film>> recupererFilmsRegarderPutard()async {
  final db = await database;
  final List<Map<String, dynamic>> maps = await db.query('regarder_plus_tard');
  return List.generate(maps.length, (i) {
    return Film.fromJson(maps[i]); // Assurez-vous que cette méthode existe dans votre classe Film
  });
}


   

  // Méthodes pour les films
  

  // Méthodes pour les critiques
  Future<void> ajouterCritique(Critique critique) async {
    final db = await database;
    await db.insert('critiques', critique.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Critique>> recupererCritiquesPourFilm(int filmId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('critiques', where: 'filmId = ?', whereArgs: [filmId]);
    return List.generate(maps.length, (i) => Critique.fromMap(maps[i]));
  }

  Future<List<Film>> recupererFilms() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('films');
    return List.generate(maps.length, (i) {
      return Film.fromJson(maps[i]);
    });
  }

  Future<List<Film>> recupererFilmsTelecharges() async {
  final db = await database; // Remplace par ta logique d'accès à la base de données
  final List<Map<String, dynamic>> maps = await db.query(
    'films', 
    where: 'estTelecharge = ?', 
    whereArgs: [1], // Vérifie que 'estTelecharge' est un attribut dans ta base de données
  );

  return List.generate(maps.length, (i) {
    return Film.fromJson(maps[i]); // Assure-toi que cette méthode existe dans ta classe Film
  });
}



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

}
