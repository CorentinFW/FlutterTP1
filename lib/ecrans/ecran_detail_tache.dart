import 'package:material_ui/material_ui.dart';
import 'package:mes_taches/ecrans/ecran_formulaire_tache.dart';
import 'package:mes_taches/modele/taches.dart';
import 'package:mes_taches/widgets/contenu_detail_tache.dart';

class EcranDetailTache extends StatelessWidget {
  const EcranDetailTache({
    required this.tache,
    required this.aujourdhui,
    required this.genererIdentifiant,
    super.key,
  });

  final Tache tache;
  final DateTime aujourdhui;
  final String Function() genererIdentifiant;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Détail de la tâche')),
      body: ContenuDetailTache(
        tache: tache,
        aujourdhui: aujourdhui,
        onModifier: () => _modifier(context),
        onBasculer: () {
          Navigator.of(context).pop(
            TacheModifieeDepuisDetail(tache.copieAvec(faite: !tache.faite)),
          );
        },
        onSupprimer: () {
          Navigator.of(context).pop(TacheSupprimeeDepuisDetail(tache));
        },
      ),
    );
  }

  Future<void> _modifier(BuildContext context) async {
    final tacheModifiee = await Navigator.of(context).push<Tache>(
      MaterialPageRoute(
        builder: (context) => EcranFormulaireTache(
          tacheInitiale: tache,
          genererIdentifiant: () => tache.id,
        ),
      ),
    );
    if (!context.mounted || tacheModifiee == null) return;

    Navigator.of(context).pop(TacheModifieeDepuisDetail(tacheModifiee));
  }
}

sealed class ResultatDetailTache {
  const ResultatDetailTache();
}

final class TacheModifieeDepuisDetail extends ResultatDetailTache {
  const TacheModifieeDepuisDetail(this.tache);

  final Tache tache;
}

final class TacheSupprimeeDepuisDetail extends ResultatDetailTache {
  const TacheSupprimeeDepuisDetail(this.tache);

  final Tache tache;
}
