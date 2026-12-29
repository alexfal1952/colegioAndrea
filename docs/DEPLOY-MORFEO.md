# Despliegue Morfeo (Git manual)

Producción: **https://libroclases.servepics.com** en `/var/www/proyectos/andrea`.

## Flujo habitual

1. Desarrollo en ramas locales.
2. Merge a **`master`**.
3. Desde la raíz del repo (en rama `master`):

```bash
./sincronizar.bash
```

Eso hace **`git push origin master`** y en el servidor ejecuta `scripts/deploy-morfeo.sh` (actualiza a `origin/master`, `composer`, **`php artisan migrate --force`**, build Nuxt, reinicio de servicios).

No se importa la base de datos en este flujo.

## Requisitos

- SSH configurado como host **`morfeo`** (o variable `MORFEO_SSH_HOST`).
- Estar en rama **`master`** sin cambios sin commit.
- En Morfeo: repo clonado y `backend/.env` propio de producción.

## Sync completo código + BD (excepción)

Solo para clonar demo desde local; **no** usar en producción habitual:

```bash
bash scripts/sync-morfeo.sh
```

## Servicios en Morfeo

- `andrea-api.service` — Laravel en `127.0.0.1:8000`
- `andrea-front.service` — Nuxt en `127.0.0.1:3000`
- Apache proxy: `libroclases.conf`