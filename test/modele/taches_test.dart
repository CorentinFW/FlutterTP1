import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mes_taches/donnees/exemples.dart';
import 'package:mes_taches/modele/taches.dart';

void main() {
  group('A1 — modèle et JSON', () {
    test('convertit les codes de priorité sensibles à la casse', () {
      expect(prioriteDepuisCode('low'), Priorite.basse);
      expect(prioriteDepuisCode('normal'), Priorite.normale);
      expect(prioriteDepuisCode('high'), Priorite.haute);
      expect(prioriteDepuisCode('High'), isNull);
      expect(prioriteDepuisCode('urgent'), isNull);
    });

    test('lit les exemples JSON avec les valeurs facultatives', () {
      final decoded = jsonDecode(tachesExempleJson) as List<dynamic>;
      final taches = decoded
          .map(
            (item) => tacheDepuisJson(Map<String, Object?>.from(item as Map)),
          )
          .toList();

      expect(taches, hasLength(6));
      expect(taches.first.faite, isTrue);
      expect(taches.first.priorite, Priorite.haute);
      expect(taches[1].note, 'records, patterns, classes scellées');
      expect(taches[3].echeance, isA<EcheanceDate>());
      expect(taches[0].echeance, isA<SansEcheance>());
    });

    test('lit un JSON sans échéance puis avec échéance et note', () {
      final sansOptions = tacheDepuisJson({
        'id': 'sans-options',
        'title': 'Lire',
        'priority': 'normal',
        'done': false,
      });
      final avecOptions = tacheDepuisJson({
        'id': 'avec-options',
        'title': 'Payer',
        'priority': 'high',
        'done': false,
        'due': '2026-12-21',
        'note': 'virement',
      });

      expect(sansOptions.echeance, isA<SansEcheance>());
      expect(avecOptions.echeance, isA<EcheanceDate>());
      expect(
        (avecOptions.echeance as EcheanceDate).date,
        DateTime(2026, 12, 21),
      );
      expect(avecOptions.note, 'virement');
    });

    test('rejette les données obligatoires et facultatives mal formées', () {
      final valide = <String, Object?>{
        'id': 't1',
        'title': 'Lire',
        'priority': 'low',
        'done': false,
      };

      for (final invalid in [
        {...valide}..remove('id'),
        {...valide, 'id': ''},
        {...valide, 'id': 42},
        {...valide}..remove('title'),
        {...valide, 'title': ''},
        {...valide, 'title': 42},
        {...valide}..remove('priority'),
        {...valide, 'priority': 'urgent'},
        {...valide, 'priority': 42},
        {...valide}..remove('done'),
        {...valide, 'done': 'non'},
        {...valide, 'due': 42},
        {...valide, 'due': '2026-02-30'},
        {...valide, 'due': '2026-2-03'},
        {...valide, 'note': 42},
      ]) {
        expect(
          () => tacheDepuisJson(invalid),
          throwsFormatException,
          reason: 'Le document $invalid devrait être rejeté.',
        );
      }
    });

    test(
      'accepte les champs facultatifs nuls et ignore les clés inconnues',
      () {
        final tache = tacheDepuisJson({
          'id': 't1',
          'title': 'Lire',
          'priority': 'normal',
          'done': false,
          'due': null,
          'note': null,
          'extra': true,
        });

        expect(tache.echeance, isA<SansEcheance>());
        expect(tache.note, isNull);
      },
    );

    test('refuse un identifiant ou un titre vide au constructeur', () {
      expect(() => Tache(id: '', titre: 'Lire'), throwsArgumentError);
      expect(() => Tache(id: 't1', titre: ''), throwsArgumentError);
    });

    test('une copie peut changer son état ou supprimer sa note', () {
      final originale = Tache(id: 't1', titre: 'Lire', note: 'chapitre 1');
      final copie = originale.copieAvec(faite: true, effacerNote: true);

      expect(copie, isNot(same(originale)));
      expect(copie.id, originale.id);
      expect(copie.faite, isTrue);
      expect(copie.note, isNull);
      expect(originale.faite, isFalse);
      expect(originale.note, 'chapitre 1');
    });
  });

  group('A2 — échéances', () {
    test('formate les trois formes sans zéro initial', () {
      expect(libelleEcheance(const SansEcheance()), 'sans échéance');
      expect(
        libelleEcheance(EcheanceDate(DateTime(2026, 12, 1))),
        'pour le 1/12',
      );
      expect(
        libelleEcheance(EcheanceHebdomadaire(DateTime.saturday)),
        'chaque samedi',
      );
    });

    test('refuse un jour de semaine hors de 1 à 7', () {
      expect(() => EcheanceHebdomadaire(0), throwsArgumentError);
      expect(() => EcheanceHebdomadaire(8), throwsArgumentError);
    });

    test('compare les jours sans tenir compte de l’heure', () {
      final hier = Tache(
        id: 'hier',
        titre: 'En retard',
        echeance: EcheanceDate(DateTime(2026, 12, 19, 23)),
      );
      final aujourdHui = Tache(
        id: 'aujourdhui',
        titre: 'À faire aujourd’hui',
        echeance: EcheanceDate(DateTime(2026, 12, 20, 8)),
      );
      final faite = hier.copieAvec(faite: true);
      final hebdomadaire = Tache(
        id: 'semaine',
        titre: 'Chaque lundi',
        echeance: EcheanceHebdomadaire(DateTime.monday),
      );

      expect(estEnRetard(hier, aujourdhui: DateTime(2026, 12, 20, 15)), isTrue);
      expect(
        estEnRetard(aujourdHui, aujourdhui: DateTime(2026, 12, 20, 18)),
        isFalse,
      );
      expect(estEnRetard(faite, aujourdhui: DateTime(2026, 12, 20)), isFalse);
      expect(
        estEnRetard(hebdomadaire, aujourdhui: DateTime(2026, 12, 20)),
        isFalse,
      );
      expect(
        estEnRetard(
          Tache(id: 'sans', titre: 'Sans date'),
          aujourdhui: DateTime(2026, 12, 20),
        ),
        isFalse,
      );
    });
  });

  group('A3 — bilan et tâches à faire', () {
    test('bilan compte les tâches faites et traite la collection vide', () {
      expect(bilan(<Tache>[]), (faites: 0, total: 0));
      expect(
        bilan([
          Tache(id: '1', titre: 'Faite', faite: true),
          Tache(id: '2', titre: 'À faire'),
        ]),
        (faites: 1, total: 2),
      );
    });

    test('aFaire filtre, trie et ne modifie pas la collection reçue', () {
      final entree = [
        Tache(id: '1', titre: 'Courses', priorite: Priorite.basse),
        Tache(id: '2', titre: 'Dentiste', priorite: Priorite.normale),
        Tache(id: '3', titre: 'Passeport', priorite: Priorite.haute),
        Tache(
          id: '4',
          titre: 'Installer',
          priorite: Priorite.haute,
          faite: true,
        ),
        Tache(id: '5', titre: 'Banque', priorite: Priorite.normale),
      ];
      final ordreInitial = entree.map((tache) => tache.id).toList();

      expect(aFaire(entree).map((tache) => tache.titre), [
        'Passeport',
        'Banque',
        'Dentiste',
        'Courses',
      ]);
      expect(
        aFaire(entree, auMoins: Priorite.normale).map((tache) => tache.titre),
        ['Passeport', 'Banque', 'Dentiste'],
      );
      expect(entree.map((tache) => tache.id).toList(), ordreInitial);
    });
  });
}
