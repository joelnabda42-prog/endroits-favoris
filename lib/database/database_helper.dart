import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
import '../modele/endroit.dart';

/// Classe singleton gérant la base de données SQLite locale.
/// Utilise le pattern singleton pour avoir une seule instance de la DB.
class DatabaseHelper {
  // Instance unique (singleton)
  static final DatabaseHelper instance = DatabaseHelper._init();

  // Référence à la base de données
  static Database? _database;

  // Constructeur privé pour le singleton
  DatabaseHelper._init();

  /// Retourne la base de données, en la créant si elle n'existe pas encore.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('endroits.db');
    return _database!;
  }

  /// Initialise la base de données au chemin donné.
  Future<Database> _initDB(String nomFichier) async {
    // Obtient le répertoire de stockage de l'application
    final dossierBd = await getDatabasesPath();
    final cheminBd = path.join(dossierBd, nomFichier);

    return await openDatabase(
      cheminBd,
      version: 1,
      onCreate: _creerBd, // Appelé uniquement à la première création
    );
  }

  /// Crée la table 'endroits' lors de la première utilisation de l'app.
  Future<void> _creerBd(Database db, int version) async {
    await db.execute('''
      CREATE TABLE endroits (
        id TEXT PRIMARY KEY,
        nom TEXT NOT NULL,
        imagePath TEXT NOT NULL,
        latitude REAL,
        longitude REAL,
        adresse TEXT
      )
    ''');
  }

  /// Insère un nouvel endroit dans la base de données.
  Future<void> insererEndroit(Endroit endroit) async {
    final db = await database;
    await db.insert(
      'endroits',
      endroit.toMap(),
      // Remplace l'entrée si l'id existe déjà (évite les doublons)
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Récupère tous les endroits depuis la base de données.
  Future<List<Endroit>> lireTousLesEndroits() async {
    final db = await database;

    // Récupère toutes les lignes, du plus récent au plus ancien
    final maps = await db.query(
      'endroits',
      orderBy: 'rowid DESC', // Les plus récents en premier
    );

    // Convertit chaque Map en objet Endroit
    return maps.map((map) => Endroit.fromMap(map)).toList();
  }

  /// Supprime un endroit par son identifiant unique.
  Future<void> supprimerEndroit(String id) async {
    final db = await database;
    await db.delete(
      'endroits',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Ferme la connexion à la base de données (bonne pratique).
  Future<void> fermer() async {
    final db = await database;
    db.close();
  }
}
