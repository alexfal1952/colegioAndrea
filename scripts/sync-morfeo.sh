#!/usr/bin/env bash
# Sincroniza SOLO /var/www/proyectos/andrea en Morfeo (código + BD desde local).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REMOTE="morfeo"
REMOTE_PATH="/var/www/proyectos/andrea"
DUMP_LOCAL="${DUMP_LOCAL:-/tmp/andrea-sync-latest.sql}"

echo "→ Volcado BD local..."
docker exec andrea-mariadb mysqldump -uandrea -psecret --single-transaction --routines --triggers andrea > "$DUMP_LOCAL"

echo "→ Rsync código (sin vendor/node_modules/.env)..."
rsync -avz \
  --exclude 'backend/vendor' \
  --exclude 'backend/.env' \
  --exclude 'backend/storage/logs/*' \
  --exclude 'frontend/node_modules' \
  --exclude 'frontend/.nuxt' \
  --exclude 'frontend/.output' \
  --exclude '.env' \
  "$ROOT/" "${REMOTE}:${REMOTE_PATH}/"

echo "→ Copia dump SQL..."
scp "$DUMP_LOCAL" "${REMOTE}:/tmp/andrea-sync-latest.sql"

echo "→ Despliegue en Morfeo..."
ssh "$REMOTE" "bash -s" <<'REMOTE_SCRIPT'
set -euo pipefail
PATH_ANDREA="/var/www/proyectos/andrea"
cd "$PATH_ANDREA/backend"

echo "Backup BD remota..."
mysqldump -uandrea -psecret --single-transaction andrea > "/tmp/andrea-backup-$(date +%Y%m%d-%H%M).sql" || true

echo "Import BD desde local..."
mysql -uandrea -psecret -e "DROP DATABASE IF EXISTS andrea; CREATE DATABASE andrea CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql -uandrea -psecret andrea < /tmp/andrea-sync-latest.sql

composer install --no-interaction --prefer-dist --no-dev
php artisan config:clear
php artisan cache:clear
php artisan route:clear

cd "$PATH_ANDREA/frontend"
export NUXT_PUBLIC_API_BASE=https://libroclases.servepics.com/api
npm ci
npm run build

# Reinicio sin contraseña sudo: systemd Restart=on-failure re-levanta los servicios
for u in andrea-api.service andrea-front.service; do
  pid=$(systemctl show "$u" -p MainPID --value)
  if [[ -n "$pid" && "$pid" != "0" ]]; then
    kill -9 "$pid" 2>/dev/null || true
  fi
done
sleep 3
systemctl is-active andrea-api.service andrea-front.service
echo "✓ Morfeo actualizado en $PATH_ANDREA"
REMOTE_SCRIPT

echo ""
echo "Listo: https://libroclases.servepics.com"