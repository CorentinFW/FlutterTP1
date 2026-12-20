// Un premier test de widget qui vérifie que l'application démarre.
// Gardez-le (adaptez-le si votre écran change de titre)
// et écrivez vos propres tests dans ce dossier
// (partie F du sujet, fiche « Tests » de l'annexe).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mes_taches/main.dart';
import 'package:mes_taches/modele/taches.dart';
import 'package:mes_taches/widgets/tuile_tache.dart';

void main() {
  testWidgets("l'application démarre et affiche son titre", (tester) async {
    await tester.pumpWidget(const MesTachesApp());

    expect(find.text('Mes tâches'), findsOneWidget);
  });

  testWidgets('affiche les exemples avec leur priorité et le compteur', (
    tester,
  ) async {
    await tester.pumpWidget(const MesTachesApp());

    expect(find.text('5 à faire'), findsOneWidget);
    expect(find.text('Installer Flutter'), findsOneWidget);
    expect(find.byTooltip('Priorité Haute'), findsAtLeastNWidgets(1));
  });

  testWidgets('cocher puis décocher met à jour le compteur', (tester) async {
    await tester.pumpWidget(const MesTachesApp());

    await tester.tap(_checkbox('t2'));
    await tester.pumpAndSettle();
    expect(find.text('4 à faire'), findsOneWidget);

    await tester.tap(_checkbox('t2'));
    await tester.pumpAndSettle();
    expect(find.text('5 à faire'), findsOneWidget);
  });

  testWidgets('les filtres changent la liste sans fausser le compteur', (
    tester,
  ) async {
    await tester.pumpWidget(const MesTachesApp());

    expect(find.text('Installer Flutter'), findsOneWidget);
    await tester.tap(find.text('À faire'));
    await tester.pumpAndSettle();
    expect(find.text('5 à faire'), findsOneWidget);
    expect(find.text('Installer Flutter'), findsNothing);
    expect(find.text('Relire le CM 01'), findsOneWidget);

    await tester.tap(_checkbox('t2'));
    await tester.pumpAndSettle();
    expect(find.text('4 à faire'), findsOneWidget);
    expect(find.text('Relire le CM 01'), findsNothing);

    await tester.tap(find.text('Faites'));
    await tester.pumpAndSettle();
    expect(find.text('Relire le CM 01'), findsOneWidget);
    await tester.tap(_checkbox('t2'));
    await tester.pumpAndSettle();
    expect(find.text('5 à faire'), findsOneWidget);
    expect(find.text('Relire le CM 01'), findsNothing);

    await tester.tap(find.text('Toutes'));
    await tester.pumpAndSettle();
    expect(find.text('Relire le CM 01'), findsOneWidget);
  });

  testWidgets('affiche un message quand le filtre ne trouve rien', (
    tester,
  ) async {
    await tester.pumpWidget(const MesTachesApp());

    for (final id in ['t2', 't3', 't4', 't5', 't6']) {
      final task = find.byKey(ValueKey('tache-$id'));
      await tester.scrollUntilVisible(
        task,
        250,
        scrollable: find.byType(Scrollable),
      );
      await tester.tap(_checkbox(id));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('À faire'));
    await tester.pumpAndSettle();
    expect(find.text('Aucune tâche à faire'), findsOneWidget);
  });

  testWidgets(
    'la tuile est tronquée, signale le retard et remonte ses actions',
    (tester) async {
      const titreLong =
          'Cette tâche possède un titre volontairement très long pour vérifier '
          'la troncature sur une seule ligne';
      var nombreDeCochages = 0;
      var nombreDOuvertures = 0;
      final tache = Tache(
        id: 'retard',
        titre: titreLong,
        echeance: EcheanceDate(DateTime(2026, 12, 19)),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TuileTache(
              tache: tache,
              aujourdhui: DateTime(2026, 12, 20),
              onBasculer: () => nombreDeCochages++,
              onOuvrir: () => nombreDOuvertures++,
            ),
          ),
        ),
      );

      final titre = tester.widget<Text>(find.text(titreLong));
      expect(titre.maxLines, 1);
      expect(titre.overflow, TextOverflow.ellipsis);
      final alerte = tester.widget<Text>(find.text('pour le 19/12'));
      final couleurAttendue = Theme.of(tester.element(find.byType(TuileTache)))
          .colorScheme
          .error;
      expect(alerte.style?.color, couleurAttendue);

      await tester.tap(find.text(titreLong));
      await tester.pumpAndSettle();
      expect(nombreDOuvertures, 1);
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(nombreDeCochages, 1);
      expect(nombreDOuvertures, 1);
    },
  );

  testWidgets('la mise en page reste valide entre 360 et 1280 pixels', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final largeur in [360.0, 1280.0]) {
      tester.view.physicalSize = Size(largeur, 800);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(const MesTachesApp());
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'le détail affiche les informations et le retour ne modifie rien',
    (tester) async {
      await tester.pumpWidget(const MesTachesApp());

      await tester.tap(find.text('Relire le CM 01'));
      await tester.pumpAndSettle();

      expect(find.text('Détail de la tâche'), findsOneWidget);
      expect(find.text('records, patterns, classes scellées'), findsOneWidget);
      expect(find.text('Normale'), findsOneWidget);
      expect(find.text('sans échéance'), findsOneWidget);
      expect(find.text('À faire'), findsOneWidget);
      expect(find.text('Marquer comme faite'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('5 à faire'), findsOneWidget);

      await tester.tap(find.text('Installer Flutter'));
      await tester.pumpAndSettle();
      expect(find.text('Faite'), findsOneWidget);
      expect(find.text('Marquer à faire'), findsOneWidget);
    },
  );

  testWidgets('le détail signale une échéance en retard', (tester) async {
    await tester.pumpWidget(const MesTachesApp());

    await tester.tap(find.text('Appeler le dentiste'));
    await tester.pumpAndSettle();

    expect(find.text('pour le 20/11'), findsOneWidget);
    expect(find.text('En retard'), findsOneWidget);
    expect(find.text('Aucune note'), findsOneWidget);
  });

  testWidgets('le résultat du détail met à jour la bonne tâche filtrée', (
    tester,
  ) async {
    await tester.pumpWidget(const MesTachesApp());
    await tester.tap(find.text('À faire'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Faire les courses'));
    await tester.pumpAndSettle();
    expect(find.text('Détail de la tâche'), findsOneWidget);
    await tester.tap(find.text('Marquer comme faite'));
    await tester.pumpAndSettle();

    expect(find.text('4 à faire'), findsOneWidget);
    expect(find.text('Faire les courses'), findsNothing);
    expect(find.text('Relire le CM 01'), findsOneWidget);

    await tester.tap(find.text('Faites'));
    await tester.pumpAndSettle();
    expect(find.text('Faire les courses'), findsOneWidget);
  });

  testWidgets('un formulaire invalide reste ouvert avec ses erreurs', (
    tester,
  ) async {
    await tester.pumpWidget(const MesTachesApp());
    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Le titre est obligatoire'), findsOneWidget);
    expect(find.text('Nouvelle tâche'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('champ-titre')),
      List.filled(61, 'x').join(),
    );
    await tester.enterText(
      find.byKey(const ValueKey('champ-note')),
      List.filled(201, 'n').join(),
    );
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('60 caractères au maximum'), findsOneWidget);
    expect(find.text('200 caractères au maximum'), findsOneWidget);
    expect(find.text('Nouvelle tâche'), findsOneWidget);
  });

  testWidgets('annuler le formulaire ne crée aucune tâche', (tester) async {
    await tester.pumpWidget(const MesTachesApp());
    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('champ-titre')),
      'Ne pas ajouter',
    );

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('5 à faire'), findsOneWidget);
    expect(find.text('Ne pas ajouter'), findsNothing);
  });

  testWidgets(
    'enregistrer crée une tâche normalisée avec échéance et identifiant unique',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MesTachesApp());

      await tester.tap(find.text('Ajouter'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('champ-titre')),
        '  Réviser  ',
      );
      await tester.enterText(
        find.byKey(const ValueKey('champ-note')),
        '  Relire les notes  ',
      );
      await tester.tap(find.byKey(const ValueKey('champ-priorite')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Haute'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('choisir-echeance')));
      await tester.pumpAndSettle();

      final aujourdHui = DateTime.now();
      await tester.tap(find.text(aujourdHui.day.toString()).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();

      expect(find.text('6 à faire'), findsOneWidget);
      expect(find.byKey(const ValueKey('tache-ajout-1')), findsOneWidget);
      expect(find.text('Réviser'), findsOneWidget);
      expect(
        find.text('pour le ${aujourdHui.day}/${aujourdHui.month}'),
        findsOneWidget,
      );

      final titrePremiereTache = find.text('Réviser');
      await tester.tap(titrePremiereTache);
      await tester.pumpAndSettle();
      expect(find.text('Relire les notes'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ajouter'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('champ-titre')),
        'Deuxième tâche',
      );
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();

      expect(find.text('7 à faire'), findsOneWidget);
      final deuxiemeTache = find.byKey(const ValueKey('tache-ajout-2'));
      expect(deuxiemeTache, findsOneWidget);
      await tester.tap(find.text('Deuxième tâche'));
      await tester.pumpAndSettle();
      expect(find.text('Normale'), findsOneWidget);
      expect(find.text('Aucune note'), findsOneWidget);
    },
  );
}

Finder _checkbox(String id) => find.descendant(
  of: find.byKey(ValueKey('tache-$id')),
  matching: find.byType(Checkbox),
);
