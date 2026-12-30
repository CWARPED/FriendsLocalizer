# Déployer le relais FriendsLocalizer

Cible : faire tourner le relais sur un NAS, derrière un reverse-proxy
**nginx-proxy + acme-companion** (TLS Let's Encrypt automatique), accessible sous
un **chemin** de ton domaine existant : `wss://ton-domaine/fl`.

Pourquoi un chemin et pas un sous-domaine : nginx-proxy route un domaine vers une
seule app. Si ton domaine est déjà servi par une autre app (et qu'un sous-domaine
n'est pas possible — ex. certains dyndns à nom unique), on partage le domaine
**par chemin** : l'app principale reste à la racine `/`, le relais vit sous `/fl`.

## 1. Construire l'image

Sur le serveur :

```bash
git clone https://github.com/CWARPED/FriendsLocalizer.git
cd FriendsLocalizer
docker build -t friendslocalizer-relay .
```

La construction télécharge plusieurs Go. Pour un petit serveur, construis plutôt
sur ton PC (même type de processeur) et envoie l'image :

```bash
docker save friendslocalizer-relay | ssh utilisateur@serveur 'docker load'
```

> N'utilise pas `cwarp/friendslocalizer-relay` de Docker Hub : cette image date
> de la version 0.1, incompatible avec l'app actuelle.

## 2. Ajouter le relais à ton infra nginx-proxy

Le plus simple : **ajoute le service `fl-relay`** dans le `docker-compose.yml` où
tournent déjà `nginx-proxy` + ton app (il partage alors le réseau automatiquement) :

```yaml
  fl-relay:
    image: friendslocalizer-relay
    container_name: fl-relay
    expose:
      - "8080"
    environment:
      VIRTUAL_HOST: ton-domaine            # le même que ton app
      VIRTUAL_PATH: /fl/                    # le relais sous /fl
      VIRTUAL_DEST: /                       # retire /fl avant de transmettre
      VIRTUAL_PORT: "8080"
    restart: unless-stopped
    depends_on:
      - nginx-proxy
```

Et **ajoute une ligne à ton app principale** pour qu'elle reste à la racine quand
le routage par chemin est activé :

```yaml
    environment:
      VIRTUAL_HOST: ton-domaine
      VIRTUAL_PATH: /                       # <-- AJOUTER : garde l'app à la racine
      VIRTUAL_PORT: "8080"
      LETSENCRYPT_HOST: ton-domaine
```

Puis :

```bash
docker compose up -d
```

> Le certificat est déjà obtenu par ton app principale (`LETSENCRYPT_HOST`) ; le
> relais n'en a pas besoin, il réutilise le même domaine.

*(Variante : lancer `deploy/docker-compose.yml` à part en rattachant le relais au
réseau externe de nginx-proxy — voir les commentaires du fichier.)*

## 3. Vérifier

Depuis un téléphone en **4G** (hors Wi-Fi maison) :

```
https://ton-domaine/fl/health
```

Doit répondre `ok`. Si oui, le TLS + le routage sont bons. (nginx-proxy gère le
WebSocket tout seul.)

## 4. Configurer l'app

Dans l'app → Réglages → Connexion → Adresse du relais :

```
wss://ton-domaine/fl
```

Aucun autre réglage : l'app ajoute seule `/relay` (WebSocket) et utilise
`/directory` (annuaire) en HTTPS, tous deux sous `/fl`.

## Notes

- **Sécurité** : le relais n'a pas de comptes, n'importe qui peut y créer un
  groupe. Chaque groupe est protégé par un jeton dérivé de son secret. Positions,
  prénoms et rendez-vous sont chiffrés ; le relais voit les adresses IP, la clé
  publique des émetteurs et le rythme des échanges.
- **Données** : tout est en mémoire, rien sur disque. Après un redémarrage, les
  téléphones redéposent leurs fiches tout seuls.
- **Logs** : `docker logs -f fl-relay`.
- **Mise à jour** : `git pull`, reconstruire l'image (étape 1), puis
  `docker compose up -d`.
- **Reverse-proxy classique** (Nginx écrit à la main, Traefik, Caddy…) : route
  simplement `/fl/` vers le conteneur `:8080` en retirant le préfixe, avec les
  en-têtes d'upgrade WebSocket.


## Variante Traefik (pile séparée, sans publier l'image)

Pour un serveur qui a déjà un Traefik configuré par labels Docker (réseau
externe `web`, résolveur `letsencrypt`) : `deploy/traefik/docker-compose.yml`.
Le relais est servi sous un **chemin** d'un domaine existant
(`wss://ton-domaine/fl`), donc sans nouveau DNS ni nouveau certificat.

Construire l'image sur son PC et l'envoyer directement au serveur :

```bash
podman build --format docker -t friendslocalizer-relay:0.2.0 .
podman save --format docker-archive friendslocalizer-relay:0.2.0 | ssh root@serveur 'docker load'
ssh root@serveur 'docker tag localhost/friendslocalizer-relay:0.2.0 friendslocalizer-relay:0.2.0 \
  && cd /opt/friendslocalizer && docker compose up -d'
```

Deux pièges :

- **Priorité du routeur** : Traefik classe les règles par longueur. Si le site
  principal a une règle plus longue (`Host(a) || Host(www.a)`), il capte `/fl/`.
  D'où le label `priority: "100"`.
- `--format docker` : sans lui, podman ignore le `HEALTHCHECK` du Dockerfile.

Vérifier de bout en bout (deux téléphones simulés qui se localisent) :

```bash
curl https://ton-domaine/fl/health        # -> ok
tool/fl test tool/relay_smoke_test.dart --dart-define=RELAY=wss://ton-domaine/fl
```
