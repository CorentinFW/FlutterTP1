import 'package:flutter/material.dart';
import 'package:mes_taches/ecrans/validation_formulaire_tache.dart';
import 'package:mes_taches/modele/taches.dart';

class EcranFormulaireTache extends StatefulWidget {
  const EcranFormulaireTache({required this.genererIdentifiant, super.key});

  final String Function() genererIdentifiant;

  @override
  State<EcranFormulaireTache> createState() => _EcranFormulaireTacheState();
}

class _EcranFormulaireTacheState extends State<EcranFormulaireTache> {
  final _cleFormulaire = GlobalKey<FormState>();
  final _cleEcheance = GlobalKey<FormFieldState<DateTime?>>();
  final _controleurTitre = TextEditingController();
  final _controleurNote = TextEditingController();
  Priorite _priorite = Priorite.normale;

  @override
  void dispose() {
    _controleurTitre.dispose();
    _controleurNote.dispose();
    super.dispose();
  }

  Future<void> _choisirEcheance() async {
    final maintenant = DateTime.now();
    final premierJour = DateTime(
      maintenant.year,
      maintenant.month,
      maintenant.day,
    );
    final echeanceActuelle = _cleEcheance.currentState?.value;
    final dateInitiale =
        echeanceActuelle != null && !echeanceActuelle.isBefore(premierJour)
        ? echeanceActuelle
        : premierJour;
    final date = await showDatePicker(
      context: context,
      initialDate: dateInitiale,
      firstDate: premierJour,
      lastDate: DateTime(maintenant.year + 10, 12, 31),
    );
    if (!mounted || date == null) return;
    _definirEcheance(date);
  }

  void _definirEcheance(DateTime? date) {
    final etat = _cleEcheance.currentState;
    if (etat == null) {
      throw StateError('Le champ échéance n’est pas encore construit.');
    }
    etat.didChange(date);
  }

  void _enregistrer() {
    final formulaire = _cleFormulaire.currentState;
    if (formulaire == null) {
      throw StateError('Le formulaire n’est pas encore construit.');
    }
    if (!formulaire.validate()) return;

    final date = _cleEcheance.currentState?.value;
    final note = _controleurNote.text.trim();
    final tache = Tache(
      id: widget.genererIdentifiant(),
      titre: _controleurTitre.text.trim(),
      priorite: _priorite,
      echeance: date == null ? const SansEcheance() : EcheanceDate(date),
      note: note.isEmpty ? null : note,
    );
    Navigator.of(context).pop(tache);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle tâche')),
      body: SingleChildScrollView(
        child: Form(
          key: _cleFormulaire,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const ValueKey('champ-titre'),
                  controller: _controleurTitre,
                  decoration: const InputDecoration(
                    labelText: 'Titre',
                    border: OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  validator: validerTitreTache,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<Priorite>(
                  key: const ValueKey('champ-priorite'),
                  initialValue: _priorite,
                  decoration: const InputDecoration(
                    labelText: 'Priorité',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final priorite in Priorite.values)
                      DropdownMenuItem(
                        value: priorite,
                        child: Text(priorite.libelle),
                      ),
                  ],
                  onChanged: (priorite) {
                    if (priorite == null) return;
                    setState(() => _priorite = priorite);
                  },
                ),
                const SizedBox(height: 16),
                FormField<DateTime?>(
                  key: _cleEcheance,
                  validator: (date) =>
                      validerEcheanceTache(date, aujourdhui: DateTime.now()),
                  builder: (etat) {
                    final date = etat.value;
                    return InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Échéance',
                        errorText: etat.errorText,
                        border: const OutlineInputBorder(),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              date == null
                                  ? 'Aucune échéance'
                                  : libelleEcheance(EcheanceDate(date)),
                            ),
                          ),
                          TextButton.icon(
                            key: const ValueKey('choisir-echeance'),
                            onPressed: _choisirEcheance,
                            icon: const Icon(Icons.calendar_today),
                            label: Text(date == null ? 'Choisir' : 'Modifier'),
                          ),
                          if (date != null)
                            IconButton(
                              key: const ValueKey('effacer-echeance'),
                              onPressed: () => _definirEcheance(null),
                              tooltip: 'Effacer l’échéance',
                              icon: const Icon(Icons.clear),
                            ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const ValueKey('champ-note'),
                  controller: _controleurNote,
                  decoration: const InputDecoration(
                    labelText: 'Note (facultative)',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  minLines: 3,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  validator: validerNoteTache,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _enregistrer,
                  child: const Text('Enregistrer'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
