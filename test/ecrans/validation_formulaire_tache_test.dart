import 'package:flutter_test/flutter_test.dart';
import 'package:mes_taches/ecrans/validation_formulaire_tache.dart';

void main() {
  test('le titre est requis après suppression des espaces', () {
    expect(validerTitreTache(null), 'Le titre est obligatoire');
    expect(validerTitreTache('   '), 'Le titre est obligatoire');
    expect(validerTitreTache(_repeter('x', 60)), isNull);
    expect(validerTitreTache(_repeter('x', 61)), '60 caractères au maximum');
  });

  test('la note facultative est limitée à 200 caractères', () {
    expect(validerNoteTache(null), isNull);
    expect(validerNoteTache('   '), isNull);
    expect(validerNoteTache(_repeter('x', 200)), isNull);
    expect(validerNoteTache(_repeter('x', 201)), '200 caractères au maximum');
  });

  test('une échéance passée est refusée au jour près', () {
    final aujourdhui = DateTime(2026, 12, 20, 15);

    expect(validerEcheanceTache(null, aujourdhui: aujourdhui), isNull);
    expect(
      validerEcheanceTache(DateTime(2026, 12, 19), aujourdhui: aujourdhui),
      'L’échéance ne peut pas être antérieure à aujourd’hui',
    );
    expect(
      validerEcheanceTache(DateTime(2026, 12, 20, 8), aujourdhui: aujourdhui),
      isNull,
    );
  });
}

String _repeter(String caractere, int nombre) =>
    List.filled(nombre, caractere).join();
