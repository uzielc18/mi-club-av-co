# Club Rigel

Gestión integral de los clubes **Conquistadores Rigel** y **Aventureros Rigel** de la
Iglesia Adventista del Inti (Lurigancho, Lima, Perú).

Monorepo con `pnpm workspaces` para el frontend y `api/` (Lumen 10) fuera de los workspaces.

## Estructura

```
apps/web      — Angular (frontend principal del club)
apps/mobile   — React Native + Expo (pendiente)
api/          — Lumen 10 (REST, Composer)
packages/     — shared-types, design-tokens, api-client, config-eslint
docs/         — arquitectura, contrato de API, esquema de BD, despliegue
infra/        — Docker / AWS
scripts/      — automatización
```

## Arranque rápido (desarrollo)

```bash
# 1. Levantar Postgres + Redis
docker compose up -d

# 2. API (Lumen 10)
cd api
composer install
cp .env.example .env
php artisan migrate --seed
php -S localhost:8000 -t public

# 3. Web (Angular)
pnpm install
pnpm dev:web
```

La API responde en `http://localhost:8000/api/v1`.

Ver `docs/arquitectura.md` para el detalle completo.
