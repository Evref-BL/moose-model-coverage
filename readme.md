# Moose Model Coverage

[![Tests](https://github.com/Evref-BL/moose-model-coverage/actions/workflows/test.yml/badge.svg)](https://github.com/Evref-BL/moose-model-coverage/actions/workflows/test.yml)

Petit outil pour visualiser la couverture de code d'un modèle Moose. Il repose sur un presenter Spec (`MMCCoveragePresenter`). Il propose aussi la comparaison de deux modèles d'une même source (`MMCComparisonPresenter`). Les classes V1 `CodeCoverageAnalyzer` et `CoverageUIBuilder` sont dépréciées.

![Vue de couverture sur du code Java](img/coverage-view-on-code.png)

La fenêtre « Coverage » sur un fichier Java : fichiers, modèle, texte source coloré par la couverture, zones non couvertes.

## Prérequis

- Pharo 13
- Moose 13 (déjà chargé dans l'image, ou chargé automatiquement par la baseline, voir ci-dessous)

## Installation

### 1. Script Metacello (installation principale)

Ce script est valable pour une image Moose 13 existante comme pour une image neuve :

```smalltalk
Metacello new
  baseline: 'MooseModelCoverage';
  repository: 'github://Evref-BL/moose-model-coverage:master/src';
  load.
```

La baseline détecte si Moose est déjà présent (méthode `isMooseLoaded`, qui teste l'existence de la classe `MooseModel`) :

- si Moose est **déjà chargé** dans l'image, la baseline utilise la version actuelle de Moose et ne recharge rien ;
- sinon, elle charge Moose depuis `github://moosetechnology/Moose:development/src` (Moose 13 en développement).

Cette détection évite que Metacello tente de recharger les dépendances de Moose dans une image qui l'a déjà (notamment Ghost, incompatible avec Pharo 13, qui bloquait le chargement avec le warning « Package UNKNOWN depends on StRawInspection »).

Groupes de la baseline :

- `default` : les packages `MooseModelCoverage` (V1, déprécié), `MooseModelCoverage-V2`, `MooseModelCoverage-Compare` et `MooseModelCoverage-Compare-UI` (pas les tests) ;
- `Tests` : les packages de tests `MooseModelCoverage-Tests`, `MooseModelCoverage-V2-Tests`, `MooseModelCoverage-Compare-Tests` et `MooseModelCoverage-Compare-UI-Tests` ;
- `all` : `default` et `Tests`.

**État de la validation :**

- Le cas « Moose déjà chargé » a été validé dans une image Pharo 13 + Moose 13, en chargeant la baseline depuis le clone local (`tonel://`).
- Le cas « Moose absent » (image neuve, chargement de Moose development depuis GitHub) n'a **pas** été testé de bout en bout.
- La correction n'est effective via `github://` qu'une fois la baseline poussée sur `master`.

### 2. Installation via Iceberg (alternative, installation de développement)

Cloner le dépôt `https://github.com/Evref-BL/moose-model-coverage.git` (branche `master`, dossier source `src`) avec l'outil Iceberg : « Add repository » puis « Clone from GitHub », avec owner `Evref-BL` et project `moose-model-coverage`.

Puis charger les packages (`MooseModelCoverage-Compare` dépend de `MooseModelCoverage-V2`, et `MooseModelCoverage-Compare-UI` de `MooseModelCoverage-Compare`) :

```smalltalk
| repo |
repo := IceRepository registry detect: [ :x | x name = 'moose-model-coverage' ].
repo workingCopy loadPackageNamed: 'MooseModelCoverage'.
repo workingCopy loadPackageNamed: 'MooseModelCoverage-V2'.
repo workingCopy loadPackageNamed: 'MooseModelCoverage-Compare'.
repo workingCopy loadPackageNamed: 'MooseModelCoverage-Compare-UI'.
```

Pour charger aussi les tests (absents du groupe `default` de la baseline) :

```smalltalk
repo workingCopy loadPackageNamed: 'MooseModelCoverage-Tests'.
repo workingCopy loadPackageNamed: 'MooseModelCoverage-V2-Tests'.
repo workingCopy loadPackageNamed: 'MooseModelCoverage-Compare-Tests'.
repo workingCopy loadPackageNamed: 'MooseModelCoverage-Compare-UI-Tests'.
```

## Usage (V2)

L'implémentation actuelle se trouve dans le package `MooseModelCoverage-V2`. Son point d'entrée est `MMCCoveragePresenter` :

```smalltalk
"Ouvrir le presenter sur un modèle (un fichier peut ensuite être choisi dans l'interface)"
MMCCoveragePresenter openOn: aMooseModel.

"Ouvrir le presenter directement sur un fichier source du modèle"
MMCCoveragePresenter openOn: aMooseModel file: '/path/to/File.ts'.

"Ouvrir un presenter sur un modèle d'exemple fourni"
MMCCoveragePresenter example.
MMCCoveragePresenter newExample.

"Exemple à plusieurs fichiers"
MMCCoveragePresenter multiFileExample.
MMCCoveragePresenter newMultiFileExample.
```

`forModel:` et `forModel:file:` construisent le presenter sans l'ouvrir, pour l'intégrer ailleurs ou pour les tests.

Le presenter n'est pas limité au code : il fonctionne sur tout modèle dont les entités ont des source anchors. L'exemple ci-dessous porte sur un modèle de graphe de connaissances construit à partir de fichiers texte.

![Vue de couverture sur un graphe de connaissances](img/coverage-view-on-kwonledge-graph.png)

La fenêtre « Coverage » sur un fichier texte : les entités du modèle (`KGAction`, `KGSource`, `KGLocation`, `KGActor`) sont listées dans le panneau Model. L'entité sélectionnée est encadrée dans le texte, et le panneau Details affiche sa région.

## Fonctionnalités

- La couverture est calculée par caractère, espaces exclus.
- Chaque caractère est coloré selon le type de l'entité qui le couvre, en tenant compte de l'imbrication (l'entité la plus interne l'emporte).
- Les zones non couvertes sont listées.
- L'arbre du modèle est synchronisé avec le texte source : sélectionner une entité met en évidence son code, et se déplacer dans le texte sélectionne l'entité.
- Un menu contextuel (clic droit) sur l'arbre propose Inspect.
- La navigation se fait fichier par fichier, et bascule automatiquement sur le fichier de l'entité sélectionnée.
- Le panneau Files est une arborescence : les chemins sont découpés en segments, et les dossiers à enfant unique sont compactés façon VS Code (par exemple `src/main/java`). La position de scroll est conservée quand on change de fichier.
- L'entité sélectionnée est entourée d'une boîte dans le texte, et tous les surlignages sont atténués (alpha) pour la faire ressortir. Un clic sur le fond remet les alphas par défaut.
- Un clic droit sur un surlignage du panneau Text propose Inspect, pour ouvrir l'entité du modèle correspondante.
- Les positions des ancres sont correctes pour les fichiers contenant des caractères hors BMP (conversion des indices UTF-16 en indices Pharo).

### Réglages des types (bouton Setting)

Le bouton **Setting**, placé sous « Set root folder », ouvre la fenêtre « Settings - <modèle> ». Elle liste chaque type Famix ayant des source anchors, avec :

- sa couleur (aperçu en direct, réinitialisable) ;
- le nombre d'entités ;
- une case **Show** pour afficher ou masquer ce type ;
- des boutons **All / None**, qui agissent sur les lignes filtrées ;
- un filtre.

Les réglages sont conservés en image, par modèle.

Un type décoché disparaît du panneau Model, des surlignages du texte et du pourcentage de couverture : cela définit la granularité de l'affichage. L'en-tête indique « | N type(s) hidden ».

### Onglet Layers (flame graph)

Le panneau **Source text** comporte deux onglets : **Flat** (couverture à plat, décrite ci-dessus) et **Layers**.

![Onglet Layers](img/coverage-layer-view.png)

L'onglet Layers affiche un tableau de métriques (Scope, Fine coverage, Mean depth, Max depth, Surface, Files, pour la ligne « Layered coverage » et pour la ligne « Current file »), la légende des types d'entités, une échelle de profondeur (Depth, de 1 à 6 sur la capture), le code avec ses numéros de ligne, et à droite un flame graph vertical.

- Le flame graph est aligné sur les lignes du code : une colonne par niveau de profondeur, un rectangle par entité, de sa première à sa dernière ligne.
- Les entités qui partagent une même ligne sont empilées à la même profondeur et entourées d'un contour arrondi en pointillés.
- Les rectangles sont colorés selon le type de l'entité (couleurs des réglages de types) ; les mêmes couleurs sont utilisées pour la légende.
- Les numéros de ligne sont affichés à gauche du code.
- Les boutons **+** et **−** zooment le texte de 60 % à 300 % par pas de 10 % (`MMCZoomModel`) ; un clic sur le pourcentage revient à 100 %. Le flame graph reste aligné sur le texte quel que soit le zoom.
- La case **Wrap lines** coupe les lignes à la largeur du panneau ; le flame graph suit les lignes affichées.
- Un clic sur un rectangle sélectionne l'entité correspondante ; l'entité sélectionnée est dessinée dans le code sous forme d'une boîte en contour.
- Un clic sur une zone vide du flame graph réinitialise la sélection.
- Le bouton **Open in browser** exporte la vue Layers du fichier courant (`MMCLayerHtmlExporter`) dans un document HTML autonome, sans ressource externe, puis l'ouvre dans le navigateur. La page contient le tableau de métriques, la légende, les numéros de ligne, le texte source ligne par ligne (sans retour à la ligne) avec ses teintes, et le flame graph vertical à droite. Un clic sur un rectangle surligne ses lignes (un nouveau clic ou un clic ailleurs dans le diagramme efface le surlignage), le survol affiche les détails dans une info-bulle, et la page propose un réglage de la largeur des colonnes et un bouton **Clear highlight**.

### Comparaison de deux modèles

Le package `MooseModelCoverage-Compare` compare la couverture de deux modèles Moose (Famix) construits à partir de la même source M0. Les fichiers sont appariés par les coordonnées de leurs `FileAnchor`. `MooseModelCoverage-Compare-UI` fournit la vue, `MMCComparisonPresenter`.

```smalltalk
"Comparer deux modèles A et B et ouvrir la vue"
MMCComparisonPresenter openOn: aModelA and: aModelB.

"Construire le presenter sans l'ouvrir"
MMCComparisonPresenter forComparison: (MMCCoverageComparison between: aModelA and: aModelB).
```

`MMCComparisonPresenter example` ouvre la vue sans modèle : seul le bandeau « non comparable » s'affiche.

![Vue de comparaison de deux modèles](img/compare-coverage-view.png)

La fenêtre « Coverage comparison » : bandeau de verdict, filtres, arbre des fichiers, navigation des deux modèles et code au centre.

De haut en bas :

- **Bandeau** : verdict de la comparaison ; s'il y a des avertissements, un renvoi vers l'onglet Warnings de la fenêtre Infos.
- **Filtres** : le mode (`MMCComparisonFileFilter` : `#all`, `#divergent`, `#identical`, `#excluded`), le type d'entité, un nom de fichier (sous-chaîne, sans distinction de casse), et le bouton **Infos**.
- **Files** : une arborescence (dossiers puis fichiers) avec les colonnes Ratio A, Ratio B, Delta, Jaccard, Divergence, State, Depth A et Depth B. Depth correspond à la profondeur maximale (Max Depth) des métriques Layers. Les colonnes sont triables ; sans tri, les fichiers sont classés par divergence.
- **Cinq colonnes** sous l'arbre : navigation du modèle A | flame graph de A (en miroir) | code avec couverture, légende (« Covered in A and B », « Covered only in A », « Covered only in B ») et barre de zoom | flame graph de B | navigation du modèle B. Les flame graphs ne sont affichés que si les textes de A et de B sont identiques.
- **Zones de divergence** : une liste compacte des zones de divergence du fichier courant.

Le texte et les flame graphs se comportent comme dans l'onglet Layers : mêmes boutons de zoom **+** / **−**, mêmes numéros de ligne, même sélection par contour. Les caractères couverts dans les deux modèles mais par des types différents sont comptés à part (« type mismatch » dans l'API : `MMCFileComparison>>#typeMismatchSet`). Un menu contextuel sur les deux arbres de navigation propose **Inspect** (et **Go to code**).

Le bouton **Infos** ouvre la fenêtre « Comparison infos » (`MMCComparisonInfosPresenter`), avec le résumé en haut et quatre pages : Zones (du fichier sélectionné), Types, Layers et Warnings. Une seule fenêtre Infos est ouverte à la fois ; elle se ferme avec la fenêtre de comparaison.

## Limites connues

- Le thème est choisi à l'ouverture du presenter ; changer de thème ensuite ne met pas à jour une fenêtre déjà ouverte.
- L'ouverture est lente sur des fichiers de plusieurs centaines de milliers de caractères.

## Déprécié

Les classes V1 `CodeCoverageAnalyzer` et `CoverageUIBuilder` (package `MooseModelCoverage`) sont conservées mais dépréciées. Appeler `CodeCoverageAnalyzer class>>runCoverageForModel:file:` signale une `Deprecation`. Utiliser `MMCCoveragePresenter` (V2) à la place.

## Tests

Les tests se trouvent dans les packages `MooseModelCoverage-Tests` (V1), `MooseModelCoverage-V2-Tests` (V2), `MooseModelCoverage-Compare-Tests` (logique de comparaison) et `MooseModelCoverage-Compare-UI-Tests` (vue de comparaison).

La baseline définit un groupe `Tests` (les quatre packages de tests) :

```smalltalk
Metacello new
  baseline: 'MooseModelCoverage';
  repository: 'github://Evref-BL/moose-model-coverage:master/src';
  load: 'Tests'.
```

Utiliser `load: 'all'` pour charger ensemble le code et les tests.

Pour les lancer, ouvrir le TestRunner de Pharo et sélectionner les packages de tests ci-dessus.

## Intégration continue

Un workflow GitHub Actions (`.github/workflows/test.yml`) lance les tests avec [smalltalkCI](https://github.com/hpi-swa/smalltalkCI) sur chaque pull request, sur chaque push sur `master` et à la demande (`workflow_dispatch`). Il utilise une image Moose 13 (`Moose64-13`) et charge la baseline `MooseModelCoverage` (groupe `all`, donc code et tests) selon `.smalltalk.ston`.

`.smalltalk.ston` liste explicitement les classes de tests exécutées (`#testing`, `#classes`) ; un run sans aucun test échoue (`#failOnZeroTests`). Cette liste contient les tests purs (modèle, couverture, couleurs, calques, flame graph, zoom, logique de comparaison et de sa vue). Les tests d'interface qui ouvrent de vraies fenêtres Spec/Morphic (par exemple les classes de test des presenters de couverture et de comparaison, ou `MMCColorSettingsPresenterTest`) n'y figurent pas : ils dépendent de la taille de l'écran et des polices, et peuvent échouer ou geler sans affichage. Ils restent à lancer à la main dans le TestRunner d'une image Pharo.

Pour relancer la CI en local (smalltalkCI installé, depuis la racine du dépôt) :

```bash
smalltalkci -s Moose64-13
```

## Contenu du dépôt

Les sources sont au format Tonel dans `src/` :

- `src/BaselineOfMooseModelCoverage` : la baseline Metacello
- `src/MooseModelCoverage` : le code de l'outil V1 (déprécié)
- `src/MooseModelCoverage-Tests` : les tests V1
- `src/MooseModelCoverage-V2` : le code V2 (implémentation actuelle)
- `src/MooseModelCoverage-V2-Tests` : les tests V2
- `src/MooseModelCoverage-Compare` : la comparaison de deux modèles (logique, sans interface)
- `src/MooseModelCoverage-Compare-Tests` : les tests de la comparaison
- `src/MooseModelCoverage-Compare-UI` : la vue de comparaison (presenter Spec et classes d'état de la vue)
- `src/MooseModelCoverage-Compare-UI-Tests` : les tests de la vue de comparaison

Les captures d'écran de ce fichier sont dans `img/`.