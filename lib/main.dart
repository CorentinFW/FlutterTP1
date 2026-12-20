// « Mes tâches », un gestionnaire de tâches personnel.
// Point d'entrée : runApp() attache la racine de l'arbre de widgets à l'écran.
// Tout le reste est une composition de widgets.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mes_taches/donnees/exemples.dart';
import 'package:mes_taches/ecrans/ecran_detail_tache.dart';
import 'package:mes_taches/ecrans/ecran_formulaire_tache.dart';
import 'package:mes_taches/modele/taches.dart';
import 'package:mes_taches/widgets/tuile_tache.dart';

void main() => runApp(const MesTachesApp());

class MesTachesApp extends StatelessWidget {
  const MesTachesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mes tâches',
      debugShowCheckedModeBanner: false,
      // Material 3 est le défaut et tout le thème dérive d'une couleur.
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.indigo)),
      home: const EcranListeTaches(),
    );
  }
}

class EcranListeTaches extends StatefulWidget {
  const EcranListeTaches({super.key});

  @override
  State<EcranListeTaches> createState() => _EcranListeTachesState();
}

enum _FiltreTaches { toutes, aFaire, faites }

class _EcranListeTachesState extends State<EcranListeTaches> {
  final List<Tache> _taches = _chargerTachesExemple();
  int _prochainIdentifiant = 1;
  _FiltreTaches _filtre = _FiltreTaches.toutes;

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
    });
  }

  Future<void> _ouvrirTache(String id) async {
    final index = _taches.indexWhere((tache) => tache.id == id);
    if (index == -1) return;
    final tache = _taches[index];

    final tacheModifiee = await Navigator.of(context).push<Tache>(
      MaterialPageRoute(
        builder: (context) =>
            EcranDetailTache(tache: tache, aujourdhui: DateTime.now()),
      ),
    );
    if (!mounted || tacheModifiee == null) return;

    setState(() {
      final indexCourant = _taches.indexWhere(
        (tache) => tache.id == tacheModifiee.id,
      );
      if (indexCourant != -1) {
        _taches[indexCourant] = tacheModifiee;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tachesVisibles = _tachesFiltrees;
    final aujourdhui = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: const Text('Mes tâches')),
      body: Column(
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
          Expanded(
            child: tachesVisibles.isEmpty
                ? Center(child: Text(_messageListeVide))
                : ListView.builder(
                    itemCount: tachesVisibles.length,
                    itemBuilder: (context, index) {
                      final tache = tachesVisibles[index];
                      return TuileTache(
                        key: ValueKey('tache-${tache.id}'),
                        tache: tache,
                        aujourdhui: aujourdhui,
                        onBasculer: () => _basculerEtat(tache.id),
                        onOuvrir: () => _ouvrirTache(tache.id),
                      );
                    },
                  ),
          ),
        ],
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
