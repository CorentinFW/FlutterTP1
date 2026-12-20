import 'package:material_ui/material_ui.dart';
import 'package:mes_taches/modele/taches.dart';

class ContenuDetailTache extends StatelessWidget {
  const ContenuDetailTache({
    required this.tache,
    required this.aujourdhui,
    required this.onModifier,
    required this.onBasculer,
    required this.onSupprimer,
    super.key,
  });

  final Tache tache;
  final DateTime aujourdhui;
  final VoidCallback onModifier;
  final VoidCallback onBasculer;
  final VoidCallback onSupprimer;

  @override
  Widget build(BuildContext context) {
    final enRetard = estEnRetard(tache, aujourdhui: aujourdhui);
    final note = tache.note;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(tache.titre, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 24),
        _LigneDetail(libelle: 'Priorité', valeur: tache.priorite.libelle),
        _LigneDetail(
          libelle: 'Échéance',
          valeur: libelleEcheance(tache.echeance),
        ),
        if (enRetard)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              'En retard',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        _LigneDetail(
          libelle: 'Note',
          valeur: note == null || note.isEmpty ? 'Aucune note' : note,
        ),
        _LigneDetail(
          libelle: 'État',
          valeur: tache.faite ? 'Faite' : 'À faire',
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: onBasculer,
              child: Text(
                tache.faite ? 'Marquer à faire' : 'Marquer comme faite',
              ),
            ),
            OutlinedButton.icon(
              onPressed: onModifier,
              icon: const Icon(Icons.edit),
              label: const Text('Modifier'),
            ),
            TextButton.icon(
              onPressed: onSupprimer,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Supprimer'),
            ),
          ],
        ),
      ],
    );
  }
}

class _LigneDetail extends StatelessWidget {
  const _LigneDetail({required this.libelle, required this.valeur});

  final String libelle;
  final String valeur;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(libelle, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(valeur, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
