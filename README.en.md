<p align="center">
  <img src="assets/logo.png" width="96" alt="">
</p>

<h1 align="center">FriendsLocalizer</h1>

<p align="center"><a href="README.md">Français</a> · <b>English</b></p>

<p align="center">
  Find your friends in the crowd: a compass points to them.<br>
  End-to-end encrypted locations, no account needed.
</p>

<p align="center">
  <a href="https://github.com/CWARPED/FriendsLocalizer/releases/latest"><img src="https://img.shields.io/github/v/release/CWARPED/FriendsLocalizer?label=version" alt="Latest version"></a>
  <a href="https://github.com/CWARPED/FriendsLocalizer/actions/workflows/ci.yml"><img src="https://github.com/CWARPED/FriendsLocalizer/actions/workflows/ci.yml/badge.svg?branch=master" alt="Tests"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-AGPL--3.0-blue" alt="AGPL-3.0 license"></a>
</p>

<p align="center">
  <img src="docs/images/en/compass.png" width="23%" alt="Compass pointing to a friend, with the distance">
  <img src="docs/images/en/meeting-point.png" width="23%" alt="Compass pointing to the group's meeting point">
  <img src="docs/images/en/home.png" width="23%" alt="Group list and the “Stay findable” card">
  <img src="docs/images/en/invite.png" width="23%" alt="Invitation QR code">
</p>

## Install

Android 7 or later.

1. Download the **[APK](https://cwarped.github.io/FriendsLocalizer/FriendsLocalizer.apk)**
   (32-bit phone: get the `-32bits` file from the
   [latest release](https://github.com/CWARPED/FriendsLocalizer/releases/latest)).
2. Open it and allow installation from this source.
3. Create a group and have your friends scan the QR code, or send them the link.

Nothing else to set up: the app uses a default relay and tells you when a new
version is out.

## Features

- **Compass**: an arrow and a distance to the friend you choose. A radar view is
  also available.
- **Meeting point**: drop a marker where you are, and the whole group can head
  to it.
- **Rally**: call the group to the meeting point, and everyone replies whether
  they are coming.
- **Stay findable**: your friends can locate you even with your screen off, for
  as long as you choose.
- **12 languages**, following your phone's language by default.
- **Bluetooth between phones**, without a network: experimental, off by default.

### Limitations

- Android only. The iOS code is neither tested nor distributed.
- A network connection is required: no connection, no location.
- A friend can only be found, or receive a rally call, while their app is open
  or “Stay findable” is on.

## Privacy

Your location is only sent when a group member asks for it or when you set a
meeting point, and it is always encrypted on your phone. The server, called the
**relay**, passes on messages it cannot read.

| The relay cannot read | The relay can see |
|---|---|
| Locations and meeting points | IP addresses |
| First names and group names | The public key of each message's sender |
| Private keys and group secrets | The timing and size of messages |

- The relay never stores members' locations. It keeps the members' cards and the
  group's meeting point in memory, encrypted.
- **The invitation contains the group secret**: anyone who has it can join. Only
  give it to your friends.
- Removing a member takes them off the list but does not take the secret back.
  To exclude someone, create a new group without them.
- The app checks GitHub Pages for updates, at most once an hour.

## Host your own relay

From a copy of this repository, with Docker:

```bash
docker compose up -d --build
curl http://127.0.0.1:8080/health   # ok
```

To expose it on the Internet over HTTPS (nginx-proxy, Traefik…), follow
**[docs/DEPLOY.md](docs/DEPLOY.md)** (in French). Then enter its address
(`wss://your-domain/fl`) in Settings > Connection; your invitations will pass it
on to your friends.

> **Do not use the `cwarp/friendslocalizer-relay` image from Docker Hub**: it
> dates from version 0.1, which is incompatible with the current app.

## Development

With Flutter 3.44.0:

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug   # build/app/outputs/flutter-apk/app-debug.apk
```

Without Flutter, using only podman (the image is 4.6 GB):

```bash
tool/flutter-podman.sh flutter pub get   # first time only
tool/fl analyze
tool/fl test
tool/fl apk                              # debug APK
tool/fl apk-release                      # one APK per architecture
```

To sign with your own key, create `android/key.properties` (`storeFile`,
`storePassword`, `keyAlias`, `keyPassword`); otherwise the debug key is used. An
APK signed with a different key cannot be installed over the official version:
uninstall that one first, which deletes your groups.

### Architecture

```
Phone A ◄──► Relay ◄──► Phone B
             /relay       WebSocket: encrypted messages
             /directory   HTTPS: encrypted member cards
```

| Folder | Role |
|---|---|
| `lib/crypto/` | Identity, group keys, encryption (ChaCha20-Poly1305), signatures (Ed25519) |
| `lib/mesh/` | Message routing, Bluetooth transport |
| `lib/net/` | Connection to the relay and the directory |
| `lib/app/` | GPS, compass, distance calculations, updates |
| `lib/ui/` | Screens, storage, “Stay findable” service |
| `lib/server/`, `bin/server.dart` | Relay, in pure Dart, without Flutter |
| `android/` | Native Bluetooth and vibration (Kotlin) |
| `pages/` | Web page opened by invitation links |

### Contributing

- `flutter analyze` and `flutter test` must pass.
- No plaintext location or private key may ever leave the phone.
- No hard-coded text: every string is translated into all 12 languages, see
  [TRANSLATING.md](lib/l10n/TRANSLATING.md) (in French).
- Code comments and commit messages are in French.

## License

[AGPL-3.0](LICENSE). Copyright (C) 2026 CWARP.
