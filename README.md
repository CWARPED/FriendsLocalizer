<p align="center">
  <img src="assets/logo.png" width="96" alt="">
</p>

<h1 align="center">FriendsLocalizer</h1>

<p align="center"><b>Français</b> · <a href="README.en.md">English</a></p>

<p align="center">
  Retrouve tes amis dans la foule : une boussole pointe vers eux.<br>
  Positions chiffrées de bout en bout, sans compte à créer.
</p>

<p align="center">
  <a href="https://github.com/CWARPED/FriendsLocalizer/releases/latest"><img src="https://img.shields.io/github/v/release/CWARPED/FriendsLocalizer?label=version" alt="Dernière version"></a>
  <a href="https://github.com/CWARPED/FriendsLocalizer/actions/workflows/ci.yml"><img src="https://github.com/CWARPED/FriendsLocalizer/actions/workflows/ci.yml/badge.svg?branch=master" alt="Tests"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-AGPL--3.0-blue" alt="Licence AGPL-3.0"></a>
</p>

<p align="center">
  <img src="docs/images/boussole.png" width="23%" alt="Boussole pointant vers un ami, avec la distance">
  <img src="docs/images/rendez-vous.png" width="23%" alt="Boussole pointant vers le rendez-vous du groupe">
  <img src="docs/images/accueil.png" width="23%" alt="Liste des groupes et carte « Rester trouvable »">
  <img src="docs/images/invitation.png" width="23%" alt="QR code d'invitation">
</p>

## Installer

Android 7 ou plus récent.

1. Télécharge l'**[APK](https://cwarped.github.io/FriendsLocalizer/FriendsLocalizer.apk)**
   (téléphone 32 bits : fichier `-32bits` de la
   [dernière version](https://github.com/CWARPED/FriendsLocalizer/releases/latest)).
2. Ouvre-le et accepte l'installation depuis cette source.
3. Crée un groupe et fais scanner le QR code à tes amis, ou envoie-leur le lien.

Rien d'autre à régler : l'app utilise un relais par défaut et signale les
nouvelles versions.

## Fonctions

- **Boussole** : une flèche et une distance vers l'ami de ton choix. Vue radar
  en alternative.
- **Rendez-vous** : pose un repère là où tu es, tout le groupe peut s'y diriger.
- **Ralliement** : appelle le groupe au rendez-vous, chacun répond s'il vient.
- **Rester trouvable** : tes amis te localisent même écran éteint, pour la durée
  que tu choisis.
- **12 langues**, celle du téléphone par défaut.
- **Bluetooth entre téléphones**, sans réseau : expérimental, désactivé par
  défaut.

### Limites

- Android seulement. Le code iOS n'est ni testé ni distribué.
- Il faut du réseau : sans connexion, pas de position.
- Un ami n'est trouvable, et ne reçoit le ralliement, que si son app est ouverte
  ou si « Rester trouvable » est actif.

## Vie privée

Ta position ne part que lorsqu'un membre du groupe la demande ou que tu poses un
rendez-vous, toujours chiffrée sur ton téléphone. Le serveur, appelé **relais**,
transmet des messages qu'il ne peut pas lire.

| Le relais ne peut pas lire | Le relais voit |
|---|---|
| Les positions et les rendez-vous | Les adresses IP |
| Les prénoms et les noms de groupe | La clé publique de l'émetteur de chaque message |
| Les clés privées et les secrets de groupe | Le rythme et la taille des échanges |

- Les positions des membres ne sont jamais conservées par le relais. Il garde en
  mémoire vive, chiffrés, les fiches des membres et le rendez-vous du groupe.
- **L'invitation contient le secret du groupe** : qui la possède peut entrer. Ne
  la donne qu'à tes amis.
- Retirer un membre l'efface de la liste, mais ne lui reprend pas le secret.
  Pour exclure quelqu'un, recrée un groupe sans lui.
- L'app interroge GitHub Pages, une fois par heure au plus, pour savoir si une
  mise à jour existe.

## Héberger son relais

Depuis une copie du dépôt, avec Docker :

```bash
docker compose up -d --build
curl http://127.0.0.1:8080/health   # ok
```

Pour l'ouvrir sur Internet en HTTPS (nginx-proxy, Traefik…), suis
**[docs/DEPLOY.md](docs/DEPLOY.md)**. Saisis ensuite son adresse
(`wss://ton-domaine/fl`) dans Réglages > Connexion ; tes invitations la
transmettront à tes amis.

> **N'utilise pas l'image `cwarp/friendslocalizer-relay` de Docker Hub** : elle
> date de la version 0.1, incompatible avec l'app actuelle.

## Développer

Avec Flutter 3.44.0 :

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug   # build/app/outputs/flutter-apk/app-debug.apk
```

Sans Flutter, avec podman seul (l'image pèse 4,6 Go) :

```bash
tool/flutter-podman.sh flutter pub get   # une première fois
tool/fl analyze
tool/fl test
tool/fl apk                              # APK de debug
tool/fl apk-release                      # un APK par architecture
```

Pour signer avec ta propre clé, crée `android/key.properties` (`storeFile`,
`storePassword`, `keyAlias`, `keyPassword`) ; sinon c'est la clé de debug qui
sert. Un APK signé avec une autre clé ne s'installe pas par-dessus la version
officielle : désinstalle-la d'abord, ce qui efface tes groupes.

### Architecture

```
Téléphone A ◄──► Relais ◄──► Téléphone B
                 /relay       WebSocket : messages chiffrés
                 /directory   HTTPS : fiches chiffrées des membres
```

| Dossier | Rôle |
|---|---|
| `lib/crypto/` | Identité, clés de groupe, chiffrement (ChaCha20-Poly1305), signatures (Ed25519) |
| `lib/mesh/` | Acheminement des messages, transport Bluetooth |
| `lib/net/` | Connexion au relais et à l'annuaire |
| `lib/app/` | GPS, boussole, calculs de distance, mises à jour |
| `lib/ui/` | Écrans, stockage, service « Rester trouvable » |
| `lib/server/`, `bin/server.dart` | Relais, en Dart pur, sans Flutter |
| `android/` | Bluetooth et vibrations natifs (Kotlin) |
| `pages/` | Page web ouverte par les liens d'invitation |

### Contribuer

- `flutter analyze` et `flutter test` doivent passer.
- Aucune position en clair ni clé privée ne doit quitter le téléphone.
- Aucun texte en dur : chaque chaîne est traduite dans les 12 langues, voir
  [TRANSLATING.md](lib/l10n/TRANSLATING.md).

## Licence

[AGPL-3.0](LICENSE). Copyright (C) 2026 CWARP.
