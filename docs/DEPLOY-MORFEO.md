# Despliegue Morfeo (Git)

Producción: **https://libroclases.servepics.com** en `/var/www/proyectos/andrea`.

## Flujo habitual

1. Desarrollo en ramas locales.
2. Merge a **`master`** y **`git push origin master`**.
3. GitHub Actions ejecuta `scripts/deploy-morfeo.sh` en el servidor (o lo lanzas a mano).

El deploy **no** importa la base de datos. Solo corre **`php artisan migrate --force`** si hay migraciones nuevas.

## Primera vez (bootstrap del script)

Si `deploy-morfeo.sh` aún no está en el servidor, sube los scripts una vez:

```bash
scp scripts/deploy-morfeo.sh morfeo:/var/www/proyectos/andrea/scripts/
ssh morfeo 'chmod +x /var/www/proyectos/andrea/scripts/deploy-morfeo.sh'
```

Luego haz push de `master` con los archivos del repo.

## Secretos en GitHub

En el repo **colegioAndrea** → Settings → Secrets and variables → Actions:

| Secreto | Ejemplo |
|---------|---------|
| `MORFEO_SSH_HOST` | `libroclases.servepics.com` o `181.163.86.234` |
| `MORFEO_SSH_USER` | `alex` |
| `MORFEO_SSH_PRIVATE_KEY` | Llave privada SSH cuyo **público** está en `~/.ssh/authorized_keys` de Morfeo (puede ser una llave solo para CI) |

Generar llave solo para deploy (en tu PC):

```bash
ssh-keygen -t ed25519 -f ~/.ssh/morfeo_deploy -N ""
ssh-copy-id -i ~/.ssh/morfeo_deploy.pub morfeo
# Pegar contenido de ~/.ssh/morfeo_deploy en MORFEO_SSH_PRIVATE_KEY
```

## Deploy manual (sin esperar Actions)

Tras `git push origin master`:

```bash
bash scripts/trigger-deploy-morfeo.sh
```

## Sync completo código + BD (excepción)

Solo para clonar demo desde local; **no** es el deploy de producción:

```bash
bash scripts/sync-morfeo.sh
```

## Servicios en Morfeo

- `andrea-api.service` — Laravel en `127.0.0.1:8000`
- `andrea-front.service` — Nuxt en `127.0.0.1:3000`
- Apache proxy: `libroclases.conf`