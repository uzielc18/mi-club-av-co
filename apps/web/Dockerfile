# Frontend Club Rigel — Angular 22 (imagen de producción para Cloud Run).
# Multi-stage: build con pnpm (monorepo) → nginx sirviendo la SPA + proxy /api al backend.
#
# Contexto de build: la raíz del monorepo (porque depende de packages/*).
#   docker build -f apps/web/Dockerfile -t rigel-web .

# ---- Stage 1: build Angular ----
FROM node:22-alpine AS build
RUN corepack enable
WORKDIR /app

# Copiar el monorepo (solo lo necesario para el build del frontend).
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY apps/web ./apps/web
COPY packages ./packages

RUN pnpm install --frozen-lockfile
RUN pnpm --filter @rigel/web build

# ---- Stage 2: nginx ----
FROM nginx:1.27-alpine

# Salida del build de Angular (ng build).
COPY --from=build /app/apps/web/dist/rigel-web/browser /usr/share/nginx/html

# Plantilla de nginx: el entrypoint del contenedor sustituye ${API_URL} y ${PORT}
# por las variables de entorno de Cloud Run.
COPY apps/web/nginx.conf.template /etc/nginx/templates/default.conf.template

EXPOSE 8080
