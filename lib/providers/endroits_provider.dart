import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../modele/endroit.dart';
import '../database/database_helper.dart';

/// Gestionnaire d'état avec persistance SQLite.
/// Étend AsyncNotifier pour gérer le chargement initial depuis la base.
class EndroitsNotifier extends AsyncNotifier<List<Endroit>> {
  /// Méthode obligatoire de Riverpod v2 — charge les données depuis SQLite.
  /// Retourne un Future car la lecture SQLite est asynchrone.
  @override
  Future<List<Endroit>> build() async {
    // Charge les endroits persistés depuis la base de données locale
    return await DatabaseHelper.instance.lireTousLesEndroits();
  }

  /// Ajoute un nouvel endroit en mémoire ET dans SQLite.
  Future<void> ajouterEndroit({
    required String nom,
    required File image,
    double? latitude,
    double? longitude,
    String? adresse,
  }) async {
    // Crée le nouvel objet Endroit
    final nouvelEndroit = Endroit(
      nom: nom,
      image: image,
      latitude: latitude,
      longitude: longitude,
      adresse: adresse,
    );

    // Sauvegarde dans SQLite pour la persistance
    await DatabaseHelper.instance.insererEndroit(nouvelEndroit);

    // Met à jour l'état en mémoire (ajoute en tête de liste)
    // update() modifie l'état AsyncValue sans recharger depuis la DB
    state = AsyncValue.data([nouvelEndroit, ...state.value ?? []]);
  }

  /// Supprime un endroit en mémoire ET de SQLite.
  Future<void> supprimerEndroit(String id) async {
    // Supprime de la base de données
    await DatabaseHelper.instance.supprimerEndroit(id);

    // Met à jour l'état en mémoire
    state = AsyncValue.data(
      state.value?.where((e) => e.id != id).toList() ?? [],
    );
  }
}

/// Provider global exposant la liste des endroits à toute l'application.
/// Utilise AsyncNotifierProvider car le chargement initial est asynchrone.
final endroitsProvider =
    AsyncNotifierProvider<EndroitsNotifier, List<Endroit>>(
  EndroitsNotifier.new,
);
