import 'package:flutter/material.dart';
import '../widgets/endroits_list.dart';
import 'ajout_endroit.dart';

/// Écran principal affichant la liste des endroits favoris.
/// La liste est gérée directement dans EndroitsList via ConsumerWidget.
class EndroitsInterface extends StatelessWidget {
  const EndroitsInterface({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes endroits préférés'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (ctx) => const AjoutEndroit(),
                ),
              );
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      // EndroitsList gère lui-même l'écoute du provider AsyncValue
      body: const EndroitsList(),
    );
  }
}
