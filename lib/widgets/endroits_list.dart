import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../modele/endroit.dart';
import '../providers/endroits_provider.dart';
import '../vue/endroit_detail.dart';

/// Widget affichant la liste des endroits favoris.
/// Utilise ConsumerWidget pour réagir à l'AsyncValue du provider SQLite.
class EndroitsList extends ConsumerWidget {
  const EndroitsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Écoute le provider — retourne un AsyncValue<List<Endroit>>
    final endroitsAsync = ref.watch(endroitsProvider);

    // Gère les 3 états possibles d'un AsyncValue
    return endroitsAsync.when(
      // État chargement : indicateur de progression
      loading: () => const Center(child: CircularProgressIndicator()),

      // État erreur : message d'erreur
      error: (error, stack) => Center(
        child: Text('Erreur de chargement : $error'),
      ),

      // État données disponibles
      data: (endroits) {
        // Liste vide : message d'invitation
        if (endroits.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.location_off, size: 60, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'Aucun endroit favori pour le moment.',
                  style: TextStyle(color: Colors.grey),
                ),
                Text(
                  'Appuyez sur + pour en ajouter un.',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        // Liste non vide : affichage avec swipe pour supprimer
        return ListView.builder(
          itemCount: endroits.length,
          itemBuilder: (context, index) {
            final endroit = endroits[index];

            // Dismissible permet de supprimer en glissant vers la gauche
            return Dismissible(
              key: ValueKey(endroit.id),
              direction: DismissDirection.endToStart,
              background: Container(
                color: Colors.red,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              // Supprime l'endroit du provider ET de SQLite
              onDismissed: (_) {
                ref
                    .read(endroitsProvider.notifier)
                    .supprimerEndroit(endroit.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${endroit.nom} supprimé')),
                );
              },
              child: ListTile(
                leading: CircleAvatar(
                  backgroundImage: FileImage(endroit.image),
                  radius: 26,
                ),
                title: Text(endroit.nom),
                subtitle: endroit.adresse != null
                    ? Text(
                        endroit.adresse!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                    : null,
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (ctx) => EndroitDetail(endroit: endroit),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
