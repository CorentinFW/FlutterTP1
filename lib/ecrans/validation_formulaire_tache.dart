String? validerTitreTache(String? saisie) {
  final titre = saisie?.trim() ?? '';
  if (titre.isEmpty) return 'Le titre est obligatoire';
  if (titre.length > 60) return '60 caractères au maximum';
  return null;
}

String? validerNoteTache(String? saisie) {
  final note = saisie?.trim() ?? '';
  if (note.length > 200) return '200 caractères au maximum';
  return null;
}

String? validerEcheanceTache(
  DateTime? echeance, {
  required DateTime aujourdhui,
}) {
  if (echeance == null) return null;

  final jourEcheance = DateTime(echeance.year, echeance.month, echeance.day);
  final jourActuel = DateTime(
    aujourdhui.year,
    aujourdhui.month,
    aujourdhui.day,
  );
  if (jourEcheance.isBefore(jourActuel)) {
    return 'L’échéance ne peut pas être antérieure à aujourd’hui';
  }
  return null;
}
