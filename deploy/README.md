# Déploiement du relais

Fichiers pour héberger le relais derrière un reverse-proxy. Marche à suivre
complète : [../docs/DEPLOY.md](../docs/DEPLOY.md).

- `docker-compose.yml` : pour **nginx-proxy + acme-companion**, avec les variables
  `VIRTUAL_*` qui routent le chemin `/fl` de ton domaine existant.
- `traefik/docker-compose.yml` : pour **Traefik**, routé par labels.

> Pas de bloc Nginx à écrire : nginx-proxy génère la config tout seul à partir des
> variables d'environnement du conteneur.
