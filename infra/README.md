# Infraestructura (Docker / AWS)

Este directorio documenta la automatización de infraestructura del monorepo.

## Docker

- `api/Dockerfile` — imagen de producción de la API (Lumen 10 + Apache/PHP-FPM).
- `docker-compose.yml` (raíz) — entorno de desarrollo local: `postgres:16` + `redis:7`.

Para construir la imagen de la API:

```bash
docker build -t rigel-api ./api
```

> `apps/web` se despliega en AWS Amplify Hosting y `apps/mobile` en EAS Build, por lo que
> no requieren Dockerfile en esta fase (se documentará en Fase 5).

## AWS (topología — pospuesta, ver docs/deployment.md)

- **api** → AWS ECS Fargate + Application Load Balancer
- **apps/web** → Amplify Hosting + CloudFront
- **apps/mobile** → EAS Build
- **Servicios gestionados**: RDS (PostgreSQL), ElastiCache (Redis), S3 + CloudFront (vouchers), Secrets Manager
