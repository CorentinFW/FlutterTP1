/// Priorités disponibles, dans l'ordre de la moins urgente à la plus urgente.
enum Priorite {
  basse('Basse'),
  normale('Normale'),
  haute('Haute');

  const Priorite(this.libelle);

  final String libelle;
}

/// Une échéance est soit absente, soit datée, soit hebdomadaire.
sealed class Echeance {
  const Echeance();
}

final class SansEcheance extends Echeance {
  const SansEcheance();
}

final class EcheanceDate extends Echeance {
  EcheanceDate(DateTime date)
    : date = DateTime(date.year, date.month, date.day);

  final DateTime date;
}

final class EcheanceHebdomadaire extends Echeance {
  EcheanceHebdomadaire(this.jourSemaine) {
    if (jourSemaine < DateTime.monday || jourSemaine > DateTime.sunday) {
      throw ArgumentError.value(
        jourSemaine,
        'jourSemaine',
        'Le jour doit être compris entre lundi (1) et dimanche (7).',
      );
    }
  }

  final int jourSemaine;
}

/// Tâche immuable. Toute modification crée une nouvelle instance.
final class Tache {
  Tache({
    required this.id,
    required this.titre,
    this.priorite = Priorite.normale,
    this.echeance = const SansEcheance(),
    this.note,
    this.faite = false,
  }) {
    if (id.isEmpty) {
      throw ArgumentError.value(
        id,
        'id',
        'L’identifiant ne peut pas être vide.',
      );
    }
    if (titre.isEmpty) {
      throw ArgumentError.value(
        titre,
        'titre',
        'Le titre ne peut pas être vide.',
      );
    }
  }

  final String id;
  final String titre;
  final Priorite priorite;
  final Echeance echeance;
  final String? note;
  final bool faite;

  /// Retourne une tâche distincte en conservant l'identifiant.
  ///
  /// Utiliser [effacerNote] pour retirer une note existante.
  Tache copieAvec({
    String? titre,
    Priorite? priorite,
    Echeance? echeance,
    String? note,
    bool effacerNote = false,
    bool? faite,
  }) {
    if (effacerNote && note != null) {
      throw ArgumentError(
        'Une note ne peut pas être définie et effacée à la fois.',
      );
    }

    return Tache(
      id: id,
      titre: titre ?? this.titre,
      priorite: priorite ?? this.priorite,
      echeance: echeance ?? this.echeance,
      note: effacerNote ? null : note ?? this.note,
      faite: faite ?? this.faite,
    );
  }
}

/// Convertit un code JSON en priorité. Les codes sont sensibles à la casse.
Priorite? prioriteDepuisCode(String code) => switch (code) {
  'low' => Priorite.basse,
  'normal' => Priorite.normale,
  'high' => Priorite.haute,
  _ => null,
};

/// Construit une tâche depuis un objet JSON déjà décodé.
Tache tacheDepuisJson(Map<String, Object?> json) {
  final id = json['id'];
  final titre = json['title'];
  final codePriorite = json['priority'];
  final etat = json['done'];

  if (id is! String || id.isEmpty) {
    throw const FormatException('"id" doit être une chaîne non vide.');
  }
  if (titre is! String || titre.isEmpty) {
    throw const FormatException('"title" doit être une chaîne non vide.');
  }
  if (codePriorite is! String) {
    throw const FormatException('"priority" doit être une chaîne reconnue.');
  }
  final priorite = prioriteDepuisCode(codePriorite);
  if (priorite == null) {
    throw FormatException('Priorité inconnue : "$codePriorite".');
  }
  if (etat is! bool) {
    throw const FormatException('"done" doit être un booléen.');
  }

  final valeurEcheance = json['due'];
  final Echeance echeance;
  if (valeurEcheance == null) {
    echeance = const SansEcheance();
  } else if (valeurEcheance is String) {
    echeance = EcheanceDate(_dateDepuisCode(valeurEcheance));
  } else {
    throw const FormatException('"due" doit être une date ou null.');
  }

  final valeurNote = json['note'];
  final String? note;
  if (valeurNote == null) {
    note = null;
  } else if (valeurNote is String) {
    note = valeurNote;
  } else {
    throw const FormatException('"note" doit être une chaîne ou null.');
  }

  return Tache(
    id: id,
    titre: titre,
    priorite: priorite,
    echeance: echeance,
    note: note,
    faite: etat,
  );
}

DateTime _dateDepuisCode(String code) {
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(code)) {
    throw FormatException('Date invalide : "$code".');
  }

  final date = DateTime.tryParse(code);
  if (date == null ||
      '${date.year.toString().padLeft(4, '0')}-'
              '${date.month.toString().padLeft(2, '0')}-'
              '${date.day.toString().padLeft(2, '0')}' !=
          code) {
    throw FormatException('Date invalide : "$code".');
  }
  return date;
}

/// Produit le libellé affichable d'une échéance.
String libelleEcheance(Echeance echeance) => switch (echeance) {
  SansEcheance() => 'sans échéance',
  EcheanceDate(:final date) => 'pour le ${date.day}/${date.month}',
  EcheanceHebdomadaire(:final jourSemaine) =>
    'chaque ${_joursSemaine[jourSemaine - 1]}',
};

const _joursSemaine = [
  'lundi',
  'mardi',
  'mercredi',
  'jeudi',
  'vendredi',
  'samedi',
  'dimanche',
];

/// Indique si une tâche non faite est échue avant le jour donné.
bool estEnRetard(Tache tache, {required DateTime aujourdhui}) {
  if (tache.faite) return false;

  return switch (tache.echeance) {
    SansEcheance() => false,
    EcheanceDate(:final date) => date.isBefore(
      DateTime(aujourdhui.year, aujourdhui.month, aujourdhui.day),
    ),
    EcheanceHebdomadaire() => false,
  };
}

/// Compte les tâches faites et le nombre total de tâches.
({int faites, int total}) bilan(Iterable<Tache> taches) {
  var faites = 0;
  var total = 0;
  for (final tache in taches) {
    total++;
    if (tache.faite) faites++;
  }
  return (faites: faites, total: total);
}

/// Renvoie les tâches ouvertes au seuil de priorité demandé, triées.
List<Tache> aFaire(
  Iterable<Tache> taches, {
  Priorite auMoins = Priorite.basse,
}) {
  final resultat = taches
      .where((tache) => !tache.faite && tache.priorite.index >= auMoins.index)
      .toList();
  resultat.sort((a, b) {
    final parPriorite = b.priorite.index.compareTo(a.priorite.index);
    return parPriorite != 0 ? parPriorite : a.titre.compareTo(b.titre);
  });
  return resultat;
}
