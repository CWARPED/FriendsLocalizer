# FriendsLocalizer

Localisateur d'amis **chiffré de bout en bout** : retrouve tes amis dans la
foule (festival, concert, rando, parc…) avec une boussole qui pointe vers eux. Les positions sont
chiffrées sur ton appareil ; le serveur ne fait que relayer des messages
qu'il ne peut pas lire.

## Modèle de confiance / vie privée

- **Chiffrement E2E** : les clés de groupe et d'identité restent **sur les
  appareils**. Le relais ne déchiffre jamais les positions.
- **Le relais est un simple relais, non fiable par conception.** Il transporte
  des messages chiffrés et garde un annuaire de **fiches chiffrées** (prénom +
  clé publique de chaque membre) qu'il ne peut pas lire.
- Chaque groupe est un **canal** : identifiant imprévisible + jeton, dérivés
  du secret de groupe. Sans le jeton, on ne peut ni lire ni écrire le canal,
  et le relais ne transmet les messages qu'aux membres du même canal.
- Aucune position n'est stockée côté serveur.
- Sur le téléphone, clé privée et secrets de groupe sont dans le coffre du
  système (Android Keystore).

Ce que le relais voit quand même : les adresses IP, la clé publique de
l'émetteur de chaque message et le rythme des échanges (métadonnées).

## Fonctions

- Groupes (création, invitation par lien `fl://join#…` ou **QR code** ;
  l'invitation contient l'adresse du relais, l'invité n'a rien à saisir).
- **Radar** orienté (boussole), points colorés par ami, distances, flèche de
  guidage vers un ami.
- **GPS réel** sur mobile.
- **Rester trouvable** : reste localisable même écran éteint (Android), avec un
  bilan des réglages du téléphone qui gênent (GPS, permissions, batterie).
- **12 langues** : celle du téléphone est prise automatiquement (français,
  anglais, espagnol, allemand, italien, portugais, néerlandais, polonais, turc,
  japonais, chinois simplifié, arabe), anglais sinon. Voir
  `lib/l10n/TRANSLATING.md`.
- Bluetooth maillé (BLE) : **expérimental**, désactivé par défaut (réglages).

## Architecture

```
App mobile  ──WebSocket chiffré──►  Relais (shelf/Dart)  ◄── autres apps
     │                                   │
     └────── annuaire (HTTPS) ───────────┘   (clés publiques, données publiques)
```

- App : Flutter (`lib/`), crypto + mesh + UI.
- Relais : pur-Dart (`bin/server.dart`, `lib/server/`), sans dépendance Flutter.

## Construire l'app Android

```bash
flutter pub get
flutter test
flutter build apk --debug   # build/app/outputs/flutter-apk/app-debug.apk
```

Sans Flutter installé (podman suffit) : `tool/fl test`, `tool/fl analyze`,
`tool/fl apk`.

Release signée : créer `android/key.properties` (non versionné) avec
`storeFile`, `storePassword`, `keyAlias`, `keyPassword`. Sans ce fichier, la
release est signée avec la clé de debug.

**Compatibilité** : l'app 0.2 parle un protocole de relais différent de la 0.1
(canaux + annuaire chiffré). Il faut un relais 0.2 ; une app 0.1 ne voit plus
une app 0.2.

## Lancer le relais

En local :

```bash
dart compile exe bin/server.dart -o server && PORT=8080 ./server
```

En Docker :

```bash
docker run -p 8080:8080 cwarp/friendslocalizer-relay:latest
```

## Héberger le relais (auto-hébergement)

Voir **[docs/DEPLOY.md](docs/DEPLOY.md)** : conteneur derrière un reverse-proxy
Nginx + TLS, et configuration de l'app en `wss://`.

## Licence

AGPL-3.0 — Copyright (C) 2026 CWARP. Voir [LICENSE](LICENSE).

## Statut

Android d'abord (« Rester trouvable » en arrière-plan repose sur un service
avant-plan Android ; iOS ne permet pas ce fonctionnement). Projet en
développement actif.
