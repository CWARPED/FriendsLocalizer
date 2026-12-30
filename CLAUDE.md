# FriendsLocalizer — instructions projet

## S'orienter avec graphify avant d'agir

Ce projet a un graphe de connaissances graphify dans `graphify-out/` (carte de l'architecture :
crypto → mesh → BLE → application → UI, plus les 10 plans de conception).

**Règle — consulter graphify pour s'orienter :**

- **Avant un développement** (ajout/modif de feature, refactor) : commencer par interroger le
  graphe pour situer le code concerné — quels fichiers, quelles dépendances, quels points de
  branchement. Ex. : `graphify query "où est branché le chiffrement des positions ?"` ou
  `graphify explain "MeshEngine"`.

- **Avant de répondre à une question sur le projet** (« comment marche X ? », « qu'est-ce qui
  touche à Y ? », « trace le flux Z ») : interroger d'abord le graphe pour avoir une vue
  d'ensemble, puis répondre.

**Important — le graphe est une photo, pas la vérité :**

- Le graphe est figé à sa dernière génération ; il ne se met pas à jour tout seul. **Le vrai code
  reste la source de vérité.** Toujours vérifier dans les fichiers réels avant de modifier quoi que
  ce soit ou d'affirmer un détail précis.
- Utiliser graphify pour **s'orienter** (gagner du temps, ne rien oublier), pas pour **décider** à
  la place de la lecture du code.
- Si le code a beaucoup changé depuis la dernière carte, rafraîchir : `graphify . --update`
  (ne ré-analyse que ce qui a changé).

**Comment lancer graphify :** l'interpréteur Python qui a le package est enregistré dans
`graphify-out/.graphify_python`. Si la commande `graphify` n'est pas sur le PATH, passer par cet
interpréteur (voir le skill `/graphify`).

## Tutoriel de l'app : à tenir à jour

L'app montre un tutoriel au premier lancement (rejouable depuis Réglages > Aide).
Ses pages vivent dans `lib/ui/tutorial.dart`, ses textes dans
`lib/l10n/app_*.arb` (clés `tuto…`).

**Règle : toute modification visible de l'app (nouvel écran, geste, bouton
renommé, fonction ajoutée ou retirée) met à jour le tutoriel dans le même
commit.**

- Les illustrations réutilisent les vrais widgets (boussole, carte « Rester
  trouvable ») : elles suivent le design toutes seules. Seuls les textes sont à
  relire.
- Rester court : 3 à 5 pages, une idée par page (`test/ui/tutorial_test.dart`
  le vérifie, ainsi que la tenue sur petit écran).
- Augmenter `kTutorialVersion` seulement si le changement mérite d'être
  remontré une fois à ceux qui ont déjà vu le tutoriel.
- Relire le résultat en image : `tool/fl test tool/screenshots_test.dart
  --update-goldens` puis `build/screenshots/tuto-*.png`.

## README en deux langues

`README.md` (français, source) et `README.en.md` (anglais) disent la même chose :
toute modification de l'un met à jour l'autre dans le même commit. Captures dans
`docs/images/` et `docs/images/en/`, copiées de `build/screenshots/`.

## Textes et langues

L'app suit la langue du téléphone (12 langues, anglais sinon).

- **Aucun texte visible en dur dans le code** : toute chaîne passe par
  `context.l10n.<clé>` (`lib/ui/l10n.dart`).
- Nouvelle chaîne = une clé dans `lib/l10n/app_fr.arb` (source, avec sa
  `description`) **et sa traduction dans les 11 autres `app_*.arb`, dans le
  même commit**. `test/ui/l10n_test.dart` échoue si une langue est incomplète,
  si une variable manque ou si un libellé de bouton est trop long.
- Consignes de traduction : `lib/l10n/TRANSLATING.md`.
- `lib/l10n/app_localizations*.dart` sont générés (`flutter gen-l10n`, fait par
  `pub get`) : ne pas les modifier à la main, mais les committer.
- Vocabulaire : pas de « festival » dans l'app. La fonction d'arrière-plan
  s'appelle « Rester trouvable » pour l'utilisateur ; le code garde ses noms
  d'origine (`FestivalMode`, `festival_mode_card.dart`…).
- Relire en image : `build/screenshots/lang-<code>-*.png` (japonais, chinois et
  arabe demandent les polices Noto copiées dans `build/fonts/`, voir
  `tool/screenshots_test.dart`).
