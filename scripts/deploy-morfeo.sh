#!/usr/bin/env bash
# Despliegue en Morfeo vía Git (rama master). Sin volcado de BD; solo migrate --force.
# Ejecutar EN el servidor: /var/www/proyectos/andrea/scripts/deploy-morfeo.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

API_BASE="${NUXT_PUBLIC_API_BASE:-https://libroclases.servepics.com/api}"

echo "→ Repositorio: $ROOT"
echo "→ Git fetch + master @ origin/master"
git fetch origin
git checkout master
git reset --hard origin/master
git log -1 --oneline

echo "→ Backend (composer + migraciones)"
cd "$ROOT/backend"
composer install --no-interaction --prefer-dist --no-dev --optimize-autoloader
php artisan migrate --force
php artisan config:clear
php artisan cache:clear
php artisan route:clear

echo "→ Frontend (build producción)"
cd "$ROOT/frontend"
export NUXT_PUBLIC_API_BASE="$API_BASE"
npm ci
npm run build

echo "→ Reinicio servicios Andrea"
for u in andrea-api.service andrea-front.service; do
  pid=$(systemctl show "$u" -p MainPID --value 2>/dev/null || true)
  if [[ -n "$pid" && "$pid" != "0" ]]; then
    kill -9 "$pid" 2>/dev/null || true
  fi
done
sleep 3
systemctl is-active andrea-api.service andrea-front.service

echo "✓ Deploy listo: $API_BASE (commit $(git -C "$ROOT" rev-parse --short HEAD))"