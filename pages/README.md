# Pages web publiées (GitHub Pages)

`join/index.html` reçoit le clic sur un lien d'invitation
(`https://cwarped.github.io/FriendsLocalizer/join/#<invitation>`) et rouvre
l'app avec `fl://join#<invitation>`. Voir `kInvitePageUrl` dans
`lib/app/onboarding.dart`.

- La page est statique, sans ressource externe ; sa règle
  Content-Security-Policy lui interdit tout envoi. L'invitation (après le `#`)
  contient le secret du groupe : elle ne doit jamais partir vers un serveur.
- Elle est hébergée hors du relais exprès : le relais reste incapable de lire
  quoi que ce soit.
- `FriendsLocalizer.apk` (lien « Installer l'app ») n'est pas dans ce dossier :
  le script de publication y copie l'APK arm64 du dernier build.
- Publier après modification : `tool/publish-pages.sh` (pousse ce dossier sur
  la branche `gh-pages`, seule branche servie).
