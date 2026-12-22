#!/usr/bin/env bash
# Despliegue de Club Rigel a Google Cloud Run (tier gratis, sin Cloud SQL).
# Base de datos: Supabase (free). Build: Docker local + push a Artifact Registry.
#
# Prerrequisitos (una sola vez):
#   gcloud auth login
#   gcloud auth configure-docker
#   gcloud services enable run.googleapis.com artifactregistry.googleapis.com
#
# Secretos en Secret Manager (una sola vez):
#   printf '%s' "$JWT_SECRET"  | gcloud secrets create jwt-secret   --data-file=-
#   printf '%s' "$DB_PASSWORD" | gcloud secrets create db-password --data-file=-
#
# Uso:
#   GCLOUD_PROJECT=mi-proyecto \
#   DB_HOST=db.xxx.supabase.co \
#   ./deploy/gcloud-deploy.sh

set -euo pipefail

PROJECT="${GCLOUD_PROJECT:?Falta GCLOUD_PROJECT (ID del proyecto de GCP)}"
REGION="${GCLOUD_REGION:-southamerica-west1}"
REGISTRY="$REGION-docker.pkg.dev/$PROJECT/rigel"

gcloud config set project "$PROJECT"
gcloud services enable run.googleapis.com artifactregistry.googleapis.com
gcloud auth configure-docker "$REGION-docker.pkg.dev"

# Repo de Artifact Registry (idempotente)
gcloud artifacts repositories create rigel \
  --repository-format=docker --location="$REGION" 2>/dev/null || true

# ---------------------------------------------------------------------------
# API (Lumen)
# ---------------------------------------------------------------------------
echo "▶ Build de la imagen de la API…"
docker build -t "$REGISTRY/rigel-api" ./api
docker push "$REGISTRY/rigel-api"

echo "▶ Deploy de rigel-api…"
gcloud run deploy rigel-api \
  --image "$REGISTRY/rigel-api" \
  --region "$REGION" \
  --platform managed \
  --allow-unauthenticated \
  --memory 512Mi \
  --set-env-vars "APP_ENV=production,APP_DEBUG=false,DB_CONNECTION=pgsql,DB_HOST=${DB_HOST:?Falta DB_HOST},DB_PORT=${DB_PORT:-5432},DB_DATABASE=${DB_DATABASE:-postgres},DB_USERNAME=${DB_USERNAME:-postgres},DB_SSLMODE=require,CACHE_DRIVER=array,SESSION_DRIVER=array,CORS_ALLOWED_ORIGINS=*" \
  --set-secrets "JWT_SECRET=jwt-secret:latest,DB_PASSWORD=db-password:latest"

API_URL=$(gcloud run services describe rigel-api --region "$REGION" --format='value(status.url)')
echo "API desplegada en: $API_URL"

# ---------------------------------------------------------------------------
# Web (Angular + nginx, proxy /api al backend)
# ---------------------------------------------------------------------------
echo "▶ Build de la imagen del frontend…"
docker build -f apps/web/Dockerfile -t "$REGISTRY/rigel-web" .
docker push "$REGISTRY/rigel-web"

echo "▶ Deploy de rigel-web…"
gcloud run deploy rigel-web \
  --image "$REGISTRY/rigel-web" \
  --region "$REGION" \
  --platform managed \
  --allow-unauthenticated \
  --memory 256Mi \
  --set-env-vars "API_URL=$API_URL"

WEB_URL=$(gcloud run services describe rigel-web --region "$REGION" --format='value(status.url)')
echo ""
echo "✅ Frontend: $WEB_URL"
echo "   (entrá a $WEB_URL y usá admin@rigel.org / password)"
