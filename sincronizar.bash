#!/usr/bin/env bash
# Publica master en GitHub y despliega Morfeo (solo rama master, sin volcar BD).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

REMOTE="${MORFEO_SSH_HOST:-morfeo}"
REMOTE_PATH="/var/www/proyectos/andrea"
BRANCH="master"

current="$(git rev-parse --abbrev-ref HEAD)"
if [[ "$current" != "$BRANCH" ]]; then
  echo "✗ Solo se puede sincronizar desde '$BRANCH' (estás en '$current')." >&2
  echo "  Cambia: git checkout $BRANCH" >&2
  exit 1
fi

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "✗ Hay cambios sin commit. Haz commit antes de sincronizar." >&2
  exit 1
fi

echo "→ git push origin $BRANCH"
git push origin "$BRANCH"

echo "→ Deploy en Morfeo (git reset origin/$BRANCH + migrate + build)"
ssh "$REMOTE" "bash $REMOTE_PATH/scripts/deploy-morfeo.sh"

echo "✓ Listo: https://libroclases.servepics.com ($(git rev-parse --short HEAD))"