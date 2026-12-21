# Mes tâches

Application Flutter de gestion personnelle de tâches, réalisée pour le TP 1
HAI912I — Fondamentaux de Dart et Flutter (2026–2027).

Le projet permet de consulter les tâches d'exemple, les filtrer, les trier,
les créer, les modifier et les supprimer avec possibilité d'annulation. Le
détail affiche les informations complètes d'une tâche. L'interface s'adapte
à la largeur disponible et affiche liste et détail côte à côte au-delà de
840 pixels.

**Membres du groupe :** à compléter avec prénom, nom, numéro étudiant et
parcours (GL, IASD ou ICO). Pour un travail individuel, indiquer un seul
membre.

## Architecture

| Chemin | Rôle |
| --- | --- |
| `lib/main.dart` | Point d'entrée, thème et configuration de `MaterialApp`. |
| `lib/donnees/exemples.dart` | Tâches initiales au format JSON. |
| `lib/modele/taches.dart` | Modèle immuable, priorités, échéances et fonctions métier. |
| `lib/ecrans/ecran_liste_taches.dart` | Liste, filtres, compteur, tri, navigation et état principal. |
| `lib/ecrans/ecran_detail_tache.dart` | Écran de détail et résultats des actions. |
| `lib/ecrans/ecran_formulaire_tache.dart` | Formulaire de création et de modification. |
| `lib/ecrans/validation_formulaire_tache.dart` | Validateurs indépendants de l'interface Flutter. |
| `lib/widgets/tuile_tache.dart` | Tuile de tâche réutilisable dans la liste. |
| `lib/widgets/contenu_detail_tache.dart` | Contenu de détail partagé par les dispositions étroite et large. |
| `test/modele/taches_test.dart` | Tests unitaires du modèle et des règles métier. |
| `test/ecrans/validation_formulaire_tache_test.dart` | Tests unitaires des validateurs. |
| `test/widget_test.dart` | Tests de widgets et parcours de l'application. |
| `pubspec.yaml` | Dépendances et contraintes SDK. |
| `analysis_options.yaml` | Règles d'analyse basées sur `flutter_lints`. |

L'écran de liste possède la collection de tâches. Les filtres, le compteur,
les sections de tri et les indicateurs de retard sont dérivés de cette
collection. Les écrans secondaires renvoient leurs résultats à la liste,
qui reste la source unique de l'état.

## Environnement et dépendances

Environnement utilisé pour les vérifications :

- Ubuntu 24.04.5 LTS, Linux x86_64.
- Flutter stable 3.50.3 et Dart 3.14.3.
- Visual Studio Code avec les extensions Flutter et Dart. Les versions
  précises de l'éditeur et des extensions n'ont pas été relevées.
- Android SDK 36.0 ; licences acceptées.
- Google Chrome 158.0.8127.88.

Dépendances principales :

- `material_ui: ^1.14.0` pour les widgets Material.
- `cupertino_icons: ^1.0.8` pour les icônes.
- `flutter_test` et `flutter_lints: ^6.0.0` pour les tests et l'analyse.

Les versions résolues sont enregistrées dans `pubspec.lock`. Pour afficher
les versions présentes sur votre machine, exécutez `flutter --version` et
`flutter doctor -v`.

## Plateformes

### Web

Chrome est la cible Web vérifiée. Le projet se lance avec
`flutter run -d chrome` et se construit avec `flutter build web`.

### Android

Le projet a été porté sur un téléphone Android à l'aide d'Android Studio.
L'application y a été lancée et ses fonctionnalités ont répondu correctement.
La compilation debug a également réussi avec `flutter build apk --debug`.
Pour reproduire cet essai, un Android SDK et un émulateur ou téléphone
configuré sont nécessaires.

## Installation depuis une copie propre

Prérequis : installer Flutter, ajouter `flutter/bin` au `PATH` et installer
Chrome pour tester le Web. Pour Android, installer Android Studio et le SDK
Android, puis accepter les licences.

```bash
git clone https://github.com/CorentinFW/FlutterTP1.git
cd FlutterTP1
flutter create --platforms=web,android .
flutter pub get
```

La commande `flutter create` génère les fichiers des plateformes Web et
Android si nécessaire. Elle ne remplace pas les sources Dart du projet.

## Lancer l'application

### Web

```bash
flutter run -d chrome
```

### Android

Démarrer un émulateur ou connecter et autoriser un appareil, puis repérer son
identifiant et lancer l'application :

```bash
flutter devices
flutter run -d ID_DU_DEVICE
```

Remplacer `ID_DU_DEVICE` par l'identifiant affiché par `flutter devices`.

## Tests, analyse et compilation

À la racine du projet :

```bash
flutter test
flutter analyze
dart format --set-exit-if-changed lib test
flutter build web
flutter build apk --debug
```

Résultats de la vérification du projet : 32 tests réussis, aucune anomalie
signalée par `flutter analyze`, formatage conforme et builds Web et Android
debug réussis.

## Limites connues

- Les tâches sont conservées uniquement en mémoire. Les créations,
  modifications et suppressions sont perdues au redémarrage de l'application.
- Les données initiales viennent du JSON d'exemple ; aucun service distant
  ni stockage persistant n'est configuré.
- La compilation Android est vérifiée, mais pas l'exécution sur un appareil
  ou un émulateur.
- Compléter les informations des membres du groupe avant la remise.

## Bonus réalisés

- **G1 — Modifier une tâche :** formulaire prérempli, identifiant conservé.
- **G2 — Supprimer et annuler :** la tâche revient à sa position initiale.
- **G3 — Trier et regrouper :** priorité, échéance ou titre ; groupes
  d'échéances « En retard », « Datées », « Hebdomadaires » et « Sans
  échéance ».
- **G4 — Interface adaptative :** liste et détail côte à côte au-delà de
  840 pixels.

Les bonus sont couverts par des tests de widgets dans `test/widget_test.dart`.

## Liens

- Dépôt Git : <https://github.com/CorentinFW/FlutterTP1>
- Vidéo de démonstration : lien à ajouter après son enregistrement et sa
  publication.
- Compte-rendu : `rendu_partire/Rendu_final.tex`.