# Despliegue

> Topología de producción (pospuesta, se implementa en Fases 4–5). Aquí queda documentada.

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

## Topología AWS (producción)

| Componente | Servicio |
| --- | --- |
| API (Lumen) | AWS ECS Fargate + Application Load Balancer (imagen `api/Dockerfile`) |
| Web (Angular) | AWS Amplify Hosting + CloudFront |
| Mobile (Expo) | EAS Build |
| Base de datos | RDS (PostgreSQL 16) |
| Caché | ElastiCache (Redis) |
| Vouchers (archivos) | S3 + CloudFront |
| Secretos | Secrets Manager (`JWT_SECRET`, credenciales DB, etc.) |

## Variables de entorno (API)

| Variable | Descripción |
| --- | --- |
| `APP_ENV` / `APP_DEBUG` | Entorno y modo debug |
| `JWT_SECRET` | **≥32 caracteres** (HS256) |
| `JWT_TTL` / `JWT_REFRESH_TTL` | Vida de tokens (segundos) |
| `DB_*` | Conexión PostgreSQL |
| `REDIS_*` | Conexión Redis (caché) |
| `CORS_ALLOWED_ORIGINS` | Orígenes permitidos (CSV) |

## Build de imagen (API)

```bash
docker build -t rigel-api ./api
```

La imagen es multi-stage: instala dependencias con Composer en un stage y copia
`vendor/` al stage final (Apache + PHP-FPM, document root `public/`).

## Notas de seguridad

- `JWT_SECRET` y credenciales de BD **nunca** en el repositorio (`.env` ignorado).
- Secretos gestionados por Secrets Manager en producción.
- CORS restringido a los orígenes del frontend.
