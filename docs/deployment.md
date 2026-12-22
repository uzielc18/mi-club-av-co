# Despliegue

## Entorno local (desarrollo)

```bash
# 1. Postgres + Redis
docker compose up -d

# 2. API
cd api
composer install
cp .env.example .env
php artisan migrate --seed
php -S 127.0.0.1:8000 -t public

# 3. Web (Angular)
pnpm install
pnpm dev:web   # http://localhost:4200
```

## Topología Google Cloud (tier gratis)

| Componente | Servicio | Costo |
| --- | --- | --- |
| API (Lumen) | Cloud Run (`rigel-api`) | tier gratis |
| Web (Angular) | Cloud Run (`rigel-web`, nginx + proxy `/api`) | tier gratis |
| Base de datos | **Supabase** (Postgres free) | gratis |
| Imágenes | Artifact Registry (o GCR) | tier gratis |
| Secretos | Secret Manager (`JWT_SECRET`, `DB_PASSWORD`) | gratis |

> **Clave para evitar costos:** no se usa **Cloud SQL** (no tiene tier gratis).
> La base es **Supabase** (gratis) y el resto corre en el **tier gratis de Cloud Run**
> (~2M requests/mes, 180k vCPU-seg/mes). Redis no se usa (JWT stateless).

### Flujo de la petición

```
Navegador → Cloud Run (rigel-web, nginx)
              ├─ /          → SPA de Angular (static)
              └─ /api/...   → Cloud Run (rigel-api, Lumen) → Supabase (Postgres)
```

El frontend usa una URL relativa (`/api/v1`); nginx hace el proxy al backend, por
lo que **no hay CORS** entre navegador y API.

## Despliegue

### 1. Prerrequisitos (una sola vez)

```bash
gcloud auth login
gcloud config set project MI_PROYECTO
gcloud auth configure-docker
gcloud services enable run.googleapis.com artifactregistry.googleapis.com
```

### 2. Secretos (una sola vez)

```bash
# JWT_SECRET: mínimo 32 caracteres
JWT_SECRET=$(openssl rand -hex 32)

printf '%s' "$JWT_SECRET"  | gcloud secrets create jwt-secret   --data-file=-
printf '%s' 'TU_DB_PASSWORD' | gcloud secrets create db-password --data-file=-
```

### 3. Migrar + sembrar en Supabase (una sola vez)

La base es Supabase. Corré las migraciones apuntando a Supabase:

```bash
cd api
DB_HOST=db.XXX.supabase.co \
DB_PORT=5432 DB_DATABASE=postgres DB_USERNAME=postgres \
DB_PASSWORD=TU_DB_PASSWORD DB_SSLMODE=require \
php artisan migrate --seed
```

### 4. Desplegar (script)

```bash
GCLOUD_PROJECT=MI_PROYECTO \
DB_HOST=db.XXX.supabase.co \
./deploy/gcloud-deploy.sh
```

O manualmente (equivalentes al script):

```bash
# API
REGISTRY=southamerica-west1-docker.pkg.dev/MI_PROYECTO/rigel
docker build -t $REGISTRY/rigel-api ./api
docker push $REGISTRY/rigel-api
gcloud run deploy rigel-api --image $REGISTRY/rigel-api \
  --region southamerica-west1 --allow-unauthenticated \
  --set-env-vars "APP_ENV=production,APP_DEBUG=false,DB_CONNECTION=pgsql,DB_HOST=db.XXX.supabase.co,DB_PORT=5432,DB_DATABASE=postgres,DB_USERNAME=postgres,DB_SSLMODE=require,CACHE_DRIVER=array,SESSION_DRIVER=array,CORS_ALLOWED_ORIGINS=*" \
  --set-secrets "JWT_SECRET=jwt-secret:latest,DB_PASSWORD=db-password:latest"

# Web (la API_URL sale del deploy anterior)
docker build -f apps/web/Dockerfile -t $REGISTRY/rigel-web .
docker push $REGISTRY/rigel-web
gcloud run deploy rigel-web --image $REGISTRY/rigel-web \
  --region southamerica-west1 --allow-unauthenticated \
  --set-env-vars "API_URL=https://rigel-api-XXXX.a.run.app"
```

## Variables de entorno (API)

| Variable | Descripción |
| --- | --- |
| `APP_ENV` / `APP_DEBUG` | Entorno y modo debug (`production` / `false`) |
| `JWT_SECRET` | **≥32 caracteres** (HS256) — en Secret Manager |
| `JWT_TTL` / `JWT_REFRESH_TTL` | Vida de tokens (segundos) |
| `DB_*` | Conexión a Supabase (Postgres, `DB_SSLMODE=require`) |
| `CORS_ALLOWED_ORIGINS` | Orígenes permitidos (CSV); con proxy same-origin puede ser `*` |
| `CACHE_DRIVER` / `SESSION_DRIVER` | `array` (sin Redis en Cloud Run) |

## Build de imágenes

- **API**: `api/Dockerfile` (Apache + PHP-FPM, multi-stage Composer, document root `public/`, escucha en `8080`).
- **Web**: `apps/web/Dockerfile` (multi-stage: build Angular con pnpm → nginx sirve `dist/.../browser` y proxy `/api` vía `nginx.conf.template`, con `${API_URL}` y `${PORT}`).

## Notas de seguridad

- `JWT_SECRET` y `DB_PASSWORD` **nunca** en el repositorio; van en Secret Manager.
- `.env`, `node_modules`, `vendor`, `dist`, `api/storage` están ignorados (`.gitignore` / `.dockerignore`).
- El logotipo de especialidades se guarda en `api/storage` (volumen local). Para producción
  con Cloud Run (filesystem efímero) hay que mover el almacenamiento a un bucket (pendiente).
