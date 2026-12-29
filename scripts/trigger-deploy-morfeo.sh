#!/usr/bin/env bash
# Dispara deploy en Morfeo por SSH (útil tras git push si aún no hay GitHub Actions).
set -euo pipefail

REMOTE="${MORFEO_SSH_HOST:-morfeo}"
REMOTE_PATH="/var/www/proyectos/andrea"

echo "→ SSH $REMOTE: deploy-morfeo.sh"
ssh "$REMOTE" "bash $REMOTE_PATH/scripts/deploy-morfeo.sh"