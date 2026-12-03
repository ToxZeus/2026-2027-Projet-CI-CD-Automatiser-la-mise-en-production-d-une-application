#!/usr/bin/env bash
# Déploie une version sur le serveur et revient à la précédente en cas d'échec.
# Usage : deploy.sh v1.0.0
set -euo pipefail

VERSION="${1:?usage : deploy.sh vX.Y.Z}"
APP_DIR="${APP_DIR:-/opt/projet-cicd}"
IMAGE="ghcr.io/toxzeus/projet-cicd:${VERSION}"
URL="http://127.0.0.1:8080/"

# Docker rootless : une session SSH non interactive ne connaît pas toujours le socket.
socket="/run/user/$(id -u)/docker.sock"
if [ -S "$socket" ]; then
  export DOCKER_HOST="unix://$socket"
fi

cd "$APP_DIR"

healthy() {
  curl -fsS --retry 10 --retry-all-errors --retry-delay 2 -o /dev/null "$URL"
}

# Télécharger avant de toucher à quoi que ce soit : si le tag n'existe pas,
# la version en ligne reste en place.
IMAGE="$IMAGE" docker compose pull

if [ -f .env ]; then
  cp .env .env.previous
else
  rm -f .env.previous
fi
echo "IMAGE=$IMAGE" > .env

if docker compose up -d && healthy; then
  echo "Version $VERSION déployée."
  exit 0
fi

echo "Échec du déploiement de $VERSION, retour à la version précédente." >&2
docker compose logs --tail 50 >&2 || true

if [ -f .env.previous ]; then
  mv .env.previous .env
else
  rm -f .env
fi

if docker compose up -d && healthy; then
  echo "Version précédente restaurée." >&2
else
  echo "La restauration a échoué : intervention manuelle nécessaire." >&2
fi
exit 1
