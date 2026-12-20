import 'package:material_ui/material_ui.dart';
import 'package:mes_taches/modele/taches.dart';

class TuileTache extends StatelessWidget {
  const TuileTache({
    required this.tache,
    required this.aujourdhui,
    required this.onBasculer,
    required this.onOuvrir,
    super.key,
  });

  final Tache tache;
  final DateTime aujourdhui;
  final VoidCallback onBasculer;
  final VoidCallback onOuvrir;

  @override
  Widget build(BuildContext context) {
    final enRetard = estEnRetard(tache, aujourdhui: aujourdhui);
    final couleurPriorite = switch (tache.priorite) {
      Priorite.basse => Colors.green,
      Priorite.normale => Colors.orange,
      Priorite.haute => Colors.red,
    };

    return ListTile(
      leading: Checkbox(value: tache.faite, onChanged: (_) => onBasculer()),
      title: Text(
        tache.titre,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          decoration: tache.faite ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: Text(
        libelleEcheance(tache.echeance),
        style: enRetard
            ? TextStyle(color: Theme.of(context).colorScheme.error)
            : null,
      ),
      trailing: Tooltip(
        message: 'Priorité ${tache.priorite.libelle}',
        child: Icon(Icons.flag, color: couleurPriorite),
      ),
      onTap: onOuvrir,
    );
  }
}
