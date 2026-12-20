import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:mes_taches/donnees/exemples.dart';
import 'package:mes_taches/ecrans/ecran_detail_tache.dart';
import 'package:mes_taches/ecrans/ecran_formulaire_tache.dart';
import 'package:mes_taches/modele/taches.dart';
import 'package:mes_taches/widgets/contenu_detail_tache.dart';
import 'package:mes_taches/widgets/tuile_tache.dart';

class EcranListeTaches extends StatefulWidget {
  const EcranListeTaches({super.key});

  @override
  State<EcranListeTaches> createState() => _EcranListeTachesState();
}

enum _FiltreTaches { toutes, aFaire, faites }

enum _TriTaches { priorite, echeance, titre }

class _EcranListeTachesState extends State<EcranListeTaches> {
  final List<Tache> _taches = _chargerTachesExemple();
  int _prochainIdentifiant = 1;
  _FiltreTaches _filtre = _FiltreTaches.toutes;
  _TriTaches _tri = _TriTaches.priorite;
  String? _identifiantSelectionne;

  int get _nombreAFaire => _taches.where((tache) => !tache.faite).length;

  List<Tache> get _tachesFiltrees => switch (_filtre) {
    _FiltreTaches.toutes => _taches,
    _FiltreTaches.aFaire => _taches.where((tache) => !tache.faite).toList(),
    _FiltreTaches.faites => _taches.where((tache) => tache.faite).toList(),
  };

  String get _messageListeVide => switch (_filtre) {
    _FiltreTaches.toutes => 'Aucune tâche',
    _FiltreTaches.aFaire => 'Aucune tâche à faire',
    _FiltreTaches.faites => 'Aucune tâche faite',
  };

  String _genererIdentifiant() {
    String id;
    do {
      id = 'ajout-${_prochainIdentifiant++}';
    } while (_taches.any((tache) => tache.id == id));
    return id;
  }

  Future<void> _ajouterTache() async {
    final nouvelleTache = await Navigator.of(context).push<Tache>(
      MaterialPageRoute(
        builder: (context) =>
            EcranFormulaireTache(genererIdentifiant: _genererIdentifiant),
      ),
    );
    if (!mounted || nouvelleTache == null) return;

    setState(() {
      _taches.add(nouvelleTache);
    });
  }

  void _basculerEtat(String id) {
    setState(() {
      final index = _taches.indexWhere((tache) => tache.id == id);
      if (index == -1) return;

      final tache = _taches[index];
      _taches[index] = tache.copieAvec(faite: !tache.faite);
      if (!_tachesFiltrees.any((tache) => tache.id == id)) {
        _identifiantSelectionne = null;
      }
    });
  }

  void _mettreAJourTache(Tache tacheModifiee) {
    setState(() {
      final index = _taches.indexWhere((tache) => tache.id == tacheModifiee.id);
      if (index != -1) _taches[index] = tacheModifiee;
    });
  }

  void _supprimerTache(Tache tache) {
    final index = _taches.indexWhere((element) => element.id == tache.id);
    if (index == -1) return;

    setState(() {
      _taches.removeAt(index);
      if (_identifiantSelectionne == tache.id) {
        _identifiantSelectionne = null;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('« ${tache.titre} » supprimée'),
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () {
            setState(() {
              final indexRestauration = index > _taches.length
                  ? _taches.length
                  : index;
              _taches.insert(indexRestauration, tache);
            });
          },
        ),
      ),
    );
  }

  Future<void> _modifierTache(Tache tache) async {
    final tacheModifiee = await Navigator.of(context).push<Tache>(
      MaterialPageRoute(
        builder: (context) => EcranFormulaireTache(
          tacheInitiale: tache,
          genererIdentifiant: _genererIdentifiant,
        ),
      ),
    );
    if (!mounted || tacheModifiee == null) return;
    _mettreAJourTache(tacheModifiee);
  }

  Future<void> _ouvrirTache(String id) async {
    final index = _taches.indexWhere((tache) => tache.id == id);
    if (index == -1) return;
    final tache = _taches[index];

    final resultat = await Navigator.of(context).push<ResultatDetailTache>(
      MaterialPageRoute(
        builder: (context) => EcranDetailTache(
          tache: tache,
          aujourdhui: DateTime.now(),
          genererIdentifiant: _genererIdentifiant,
        ),
      ),
    );
    if (!mounted || resultat == null) return;

    switch (resultat) {
      case TacheModifieeDepuisDetail(:final tache):
        _mettreAJourTache(tache);
      case TacheSupprimeeDepuisDetail(:final tache):
        _supprimerTache(tache);
    }
  }

  int _categorieEcheance(Tache tache, DateTime aujourdhui) {
    if (estEnRetard(tache, aujourdhui: aujourdhui)) return 0;
    return switch (tache.echeance) {
      EcheanceDate() => 1,
      EcheanceHebdomadaire() => 2,
      SansEcheance() => 3,
    };
  }

  List<Tache> _trierTaches(List<Tache> taches, DateTime aujourdhui) {
    final resultat = List<Tache>.of(taches);
    resultat.sort((a, b) {
      final ordre = switch (_tri) {
        _TriTaches.priorite => b.priorite.index.compareTo(a.priorite.index),
        _TriTaches.titre => a.titre.toLowerCase().compareTo(
          b.titre.toLowerCase(),
        ),
        _TriTaches.echeance => _comparerEcheances(a, b, aujourdhui),
      };
      return ordre == 0 ? a.titre.compareTo(b.titre) : ordre;
    });
    return resultat;
  }

  int _comparerEcheances(Tache a, Tache b, DateTime aujourdhui) {
    final ordreCategorie = _categorieEcheance(
      a,
      aujourdhui,
    ).compareTo(_categorieEcheance(b, aujourdhui));
    if (ordreCategorie != 0) return ordreCategorie;

    return switch ((a.echeance, b.echeance)) {
      (EcheanceDate(date: final dateA), EcheanceDate(date: final dateB)) =>
        dateA.compareTo(dateB),
      (
        EcheanceHebdomadaire(jourSemaine: final jourA),
        EcheanceHebdomadaire(jourSemaine: final jourB),
      ) =>
        jourA.compareTo(jourB),
      _ => 0,
    };
  }

  Widget _construireListe(
    List<Tache> taches,
    DateTime aujourdhui, {
    bool compacte = false,
  }) {
    if (taches.isEmpty) return Center(child: Text(_messageListeVide));

    Widget tuile(Tache tache) => TuileTache(
      key: ValueKey('tache-${tache.id}'),
      tache: tache,
      aujourdhui: aujourdhui,
      onBasculer: () => _basculerEtat(tache.id),
      onOuvrir: compacte
          ? () => setState(() => _identifiantSelectionne = tache.id)
          : () => _ouvrirTache(tache.id),
    );

    if (_tri != _TriTaches.echeance) {
      return ListView.builder(
        itemCount: taches.length,
        itemBuilder: (context, index) => tuile(taches[index]),
      );
    }

    final sections = <int, List<Tache>>{};
    for (final tache in taches) {
      final categorie = _categorieEcheance(tache, aujourdhui);
      sections.putIfAbsent(categorie, () => []).add(tache);
    }
    const libelles = ['En retard', 'Datées', 'Hebdomadaires', 'Sans échéance'];

    return ListView(
      children: [
        for (final section in sections.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              libelles[section.key],
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          for (final tache in section.value) tuile(tache),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final aujourdhui = DateTime.now();
    final tachesVisibles = _trierTaches(_tachesFiltrees, aujourdhui);

    return Scaffold(
      appBar: AppBar(title: const Text('Mes tâches')),
      body: LayoutBuilder(
        builder: (context, contraintes) {
          final afficheEnColonnes = contraintes.maxWidth > 840;
          final tacheSelectionnee = _identifiantSelectionne == null
              ? null
              : tachesVisibles.cast<Tache?>().firstWhere(
                  (tache) => tache?.id == _identifiantSelectionne,
                  orElse: () => null,
                );

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '$_nombreAFaire à faire',
                    key: const ValueKey('compteur-taches'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SegmentedButton<_FiltreTaches>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: _FiltreTaches.toutes,
                      label: Text('Toutes'),
                    ),
                    ButtonSegment(
                      value: _FiltreTaches.aFaire,
                      label: Text('À faire'),
                    ),
                    ButtonSegment(
                      value: _FiltreTaches.faites,
                      label: Text('Faites'),
                    ),
                  ],
                  selected: {_filtre},
                  onSelectionChanged: (selection) {
                    setState(() => _filtre = selection.first);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: DropdownButtonFormField<_TriTaches>(
                  key: const ValueKey('menu-tri'),
                  initialValue: _tri,
                  decoration: const InputDecoration(
                    labelText: 'Trier par',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: _TriTaches.priorite,
                      child: Text('Priorité'),
                    ),
                    DropdownMenuItem(
                      value: _TriTaches.echeance,
                      child: Text('Échéance'),
                    ),
                    DropdownMenuItem(
                      value: _TriTaches.titre,
                      child: Text('Titre'),
                    ),
                  ],
                  onChanged: (tri) {
                    if (tri != null) setState(() => _tri = tri);
                  },
                ),
              ),
              Expanded(
                child: afficheEnColonnes
                    ? Row(
                        children: [
                          SizedBox(
                            width: contraintes.maxWidth * 0.4,
                            child: _construireListe(
                              tachesVisibles,
                              aujourdhui,
                              compacte: true,
                            ),
                          ),
                          const VerticalDivider(width: 1),
                          Expanded(
                            child: tacheSelectionnee == null
                                ? const Center(
                                    child: Text('Sélectionnez une tâche'),
                                  )
                                : ContenuDetailTache(
                                    tache: tacheSelectionnee,
                                    aujourdhui: aujourdhui,
                                    onModifier: () =>
                                        _modifierTache(tacheSelectionnee),
                                    onBasculer: () =>
                                        _basculerEtat(tacheSelectionnee.id),
                                    onSupprimer: () =>
                                        _supprimerTache(tacheSelectionnee),
                                  ),
                          ),
                        ],
                      )
                    : _construireListe(tachesVisibles, aujourdhui),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ajouterTache,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
    );
  }
}

List<Tache> _chargerTachesExemple() {
  final donnees = jsonDecode(tachesExempleJson) as List<dynamic>;
  return donnees
      .map(
        (element) => tacheDepuisJson(Map<String, Object?>.from(element as Map)),
      )
      .toList();
}
