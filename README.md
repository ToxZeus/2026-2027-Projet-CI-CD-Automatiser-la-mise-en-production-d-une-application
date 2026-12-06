# Projet CI/CD — Mise en production automatisée

Application frontend Vue 3 + TypeScript servie par Nginx dans un conteneur Docker, avec intégration continue, publication d'image sur GitHub Container Registry (GHCR) et déploiement automatisé sur VPS.

- **Application en production** : `http://51.68.224.143:8080/`
- **Registre d'images** : `ghcr.io/toxzeus/projet-cicd`

---

## Prérequis et vérifications locales

- **Node.js** `>= 24.12.0`
- **pnpm** `12.8.1`
- **Docker** (pour construire et tester l'image localement)

Toujours exécuter les commandes **depuis la racine du dépôt** (ne pas lancer `pnpm install` dans `services/front`) :

```bash
pnpm install --frozen-lockfile
pnpm --filter front exec oxlint .
pnpm --filter front exec eslint .
pnpm --filter front exec vue-tsc --build
pnpm --filter front exec vitest run
pnpm --filter front run build
```

Test du build Docker en local :

```bash
docker build --build-arg APP_VERSION=v1.0.0 -t projet-cicd:local .
docker run --rm -p 8080:80 projet-cicd:local
```

---

## Déclencher une publication

La publication et la mise en production sont déclenchées automatiquement lorsqu'un tag Git au format `vX.Y.Z` (par exemple `v1.0.0`) est poussé sur le dépôt :

1. Se placer sur la branche `main` à jour :
   ```bash
   git checkout main
   git pull origin main
   ```
2. Créer et pousser le tag :
   ```bash
   git tag v1.0.0
   git push origin v1.0.0
   ```

Le workflow [`.github/workflows/publish.yml`](.github/workflows/publish.yml) exécute alors les étapes suivantes :
1. **`ci`** : appelle [`.github/workflows/ci.yml`](.github/workflows/ci.yml) (lint, vérification des types, tests unitaires et build Docker de validation).
2. **`publish`** : si la CI passe, construit l'image `linux/amd64` avec `APP_VERSION=<tag>` (affichée dans l'interface via `VITE_APP_VERSION`) et la pousse sur `ghcr.io/toxzeus/projet-cicd:<tag>` via `GITHUB_TOKEN`.
3. **`deploy`** : appelle [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml) pour déployer le tag sur le VPS.

> **Note** : lors de la toute première publication, le package GHCR est privé par défaut ; il doit être passé en **public** dans les paramètres du package GitHub pour que le VPS puisse exécuter `docker compose pull` sans authentification.

---

## Déploiement et retour arrière (rollback)

*(Section à compléter avec la procédure fournie pour le déploiement et le rollback via `Actions → Deploy → Run workflow`.)*
