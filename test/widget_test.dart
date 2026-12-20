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

  testWidgets('ajoute une tâche et lui donne un identifiant unique', (
    tester,
  ) async {
    await tester.pumpWidget(const MesTachesApp());

    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();

    expect(find.text('7 à faire'), findsOneWidget);
    expect(find.byKey(const ValueKey('tache-ajout-1')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('tache-ajout-2')),
      300,
      scrollable: find.byType(Scrollable),
    );
    expect(find.byKey(const ValueKey('tache-ajout-2')), findsOneWidget);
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
}

Finder _checkbox(String id) => find.descendant(
  of: find.byKey(ValueKey('tache-$id')),
  matching: find.byType(Checkbox),
);
