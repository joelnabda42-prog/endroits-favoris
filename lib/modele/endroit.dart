import 'dart:io';
import 'package:uuid/uuid.dart';

// Instance globale de Uuid pour générer des identifiants uniques
const uuid = Uuid();

/// Représente un endroit favori avec son nom, sa photo et sa localisation GPS.
/// Inclut les méthodes toMap() et fromMap() pour la persistance SQLite.
class Endroit {
  // Identifiant unique généré automatiquement
  final String id;

  // Nom de l'endroit saisi par l'utilisateur
  final String nom;

  // Photo prise avec la caméra (stockée comme chemin String dans SQLite)
  final File image;

  // Coordonnées GPS optionnelles
  final double? latitude;
  final double? longitude;

  // Adresse lisible obtenue via geocoding
  final String? adresse;

  /// Constructeur principal — id généré automatiquement via uuid.v4()
  Endroit({
    required this.nom,
    required this.image,
    this.latitude,
    this.longitude,
    this.adresse,
  }) : id = uuid.v4();

  /// Constructeur nommé pour reconstruire un Endroit depuis la base SQLite.
  /// Utilisé dans fromMap() pour restaurer un objet depuis une Map.
  Endroit.fromBd({
    required this.id,
    required this.nom,
    required this.image,
    this.latitude,
    this.longitude,
    this.adresse,
  });

  /// Retourne true si l'endroit possède des coordonnées GPS valides.
  bool get aLocalisation => latitude != null && longitude != null;

  /// Convertit l'objet en Map pour l'insertion dans SQLite.
  /// Le chemin de l'image est stocké comme String (pas le File entier).
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'imagePath': image.path, // On stocke le chemin, pas le fichier
      'latitude': latitude,
      'longitude': longitude,
      'adresse': adresse,
    };
  }

  /// Reconstruit un objet Endroit depuis une Map lue dans SQLite.
  factory Endroit.fromMap(Map<String, dynamic> map) {
    return Endroit.fromBd(
      id: map['id'] as String,
      nom: map['nom'] as String,
      image: File(map['imagePath'] as String), // Recrée le File depuis le chemin
      latitude: map['latitude'] as double?,
      longitude: map['longitude'] as double?,
      adresse: map['adresse'] as String?,
    );
  }
}
