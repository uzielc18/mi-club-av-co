# Arquitectura — Club Rigel

> Documento principal de arquitectura del sistema de gestión integral del
> **Club de Conquistadores Rigel** y **Club de Aventureros Rigel** de la
> Iglesia Adventista del Inti (Lurigancho, Lima, Perú).

## 1. Visión

Sistema de gestión para dos clubes independientes (Conquistadores y Aventureros) que
comparten sede, colores oficiales (rojo/azul/amarillo) y reunión dominical. Se construye
por fases (MVP incremental): Fase 1 cubre la base (auth + clubes/clases/unidades/integrantes).

## 2. Monorepo

```
mi-club/
├── apps/
│   ├── web/          # Angular 22 (standalone) — frontend principal del club
│   └── mobile/       # React Native + Expo (pendiente, Fase 5)
├── api/              # Lumen 10 (REST) — fuera de pnpm workspaces (Composer)
├── packages/         # Código TS compartido (pnpm workspaces)
│   ├── shared-types  # Modelos y enums del dominio (camelCase)
│   ├── design-tokens # Colores, tipografía, espaciado, radios
│   ├── api-client    # Cliente HTTP tipado contra /api/v1
│   └── config-eslint # Reglas ESLint compartidas
├── docs/             # Esta documentación
├── scripts/          # Automatización
└── infra/            # Docker / AWS
```

- **pnpm workspaces** cubre `apps/*` y `packages/*`.
- **`api/`** usa Composer y queda **fuera** de los workspaces pnpm.

## 3. Stack

| Capa | Tecnología |
| --- | --- |
| Backend | Lumen 10 (PHP ≥8.1), PostgreSQL 16, Redis (solo caché/sesión) |
| Auth | JWT (firebase/php-jwt) — access + refresh, stateless |
| Frontend web | Angular 22 (standalone, signals) + AdminLTE 4 |
| Mobile (futuro) | React Native + Expo (consume la misma API) |
| Reportes | PDF/Excel desde backend (síncrono) |
| Documentación | OpenAPI/Swagger |

## 4. Principios de diseño (heredados)

1. **Accesibilidad radical** — botones de 60px, texto ≥18px, flujo de 3 toques,
   sin menús desplegables.
2. **Confianza pastoral** — validación de vouchers y aprobación de POA **solo** por
   la directiva/admin. Sin acciones privilegiadas para otros roles.
3. **Costo cero** — sin servicios pagados de mensajería ni realtime.

## 5. Sin tiempo real ni colas (REGLA DE ORO)

- **No hay** Socket.IO, WebSockets, push en vivo, jobs, queues ni workers.
- Toda la comunicación es **REST** (petición/respuesta) y la lógica se ejecuta de forma
  **síncrona** dentro de la petición HTTP.
- Las "notificaciones" son **registros en la tabla `notificaciones`** que el usuario
  consulta al entrar a la app (campana con contador de no leídas). Se crean **en la misma
  petición** que origina el evento (Fase 3+).
- Email opcional **síncrono** con try/catch (nunca como job). Se incorpora en Fase 5.

## 6. Módulos del backend (`api/`)

AUTH · USERS · CLUBES · CLASES · UNIDADES · INTEGRANTES · POA · PRESUPUESTO · TEMAS ·
CALENDARIO · ASISTENCIA · CHECKLIST · RED_FAMILIAR · PAGOS · NOTIFICACIONES · ADMIN

### Estado por fase

- **Fase 1 (actual)**: AUTH, USERS, CLUBES, CLASES, UNIDADES, INTEGRANTES.
- **Fase 2**: POA, PRESUPUESTO, CALENDARIO.
- **Fase 3**: TEMAS, ASISTENCIA, CHECKLIST, NOTIFICACIONES.
- **Fase 4**: Portal del padre, RED_FAMILIAR, PAGOS, dashboard directiva.
- **Fase 5**: Reportes avanzados, hardening, contrato API para mobile, email síncrono.

## 7. Convenciones de la API

- Prefijo global `/api/v1`.
- Rutas en **kebab-case plural** (`/clubes`, `/integrantes`).
- BD en **snake_case**; respuestas y payloads en **camelCase** (normalizado por el
  middleware `CamelCaseJsonResponse`).
- IDs **UUID** (string), generados por la app (`HasUuids`).
- Envoltorio de listado: `{ data: [...], meta: { currentPage, lastPage, perPage, total } }`.
- Envoltorio de recurso: `{ data: {...} }`.
- Errores: `{ message, errors? }` con códigos HTTP estándar (400/401/403/404/409/422/500).

## 8. Autenticación y autorización

- **JWT stateless**: access token (1h) + refresh token (30 días), firmados HS256.
- Middleware `auth` resuelve el usuario; middleware `role` restringe por rol.
- **Policies** por modelo (`ClubPolicy`, `ClasePolicy`, …). El rol **ADMIN** (directiva)
  tiene acceso total (bypass en el `Controller::authorize()`).
- Roles: `ADMIN`, `INSTRUCTOR`, `CONSEJERO`, `PADRE`.

## 9. Reglas de negocio críticas

- Máx. **12 integrantes activos** por unidad (validación transaccional con `lockForUpdate`).
- **2 consejeros** por unidad (usuarios con rol CONSEJERO).
- Un integrante, un estado de asistencia por fecha (Fase 3).
- Estados de pago `pendiente → enviado → validado | rechazado` (Fase 4).
- POA de clase editable solo en `borrador` (Fase 2).

## 10. Topología de despliegue (pospuesta, ver docs/deployment.md)

api → AWS ECS Fargate · apps/web → Amplify + CloudFront · apps/mobile → EAS Build ·
servicios gestionados: RDS, Redis, S3 + CloudFront, Secrets Manager, ALB.

## 11. Límite de Lumen 10 (importante)

Lumen 10 **no incluye** `illuminate/foundation`, por lo que:
- No hay `FormRequest` de Laravel → se usa una base propia (`app/Http/Requests/FormRequest`)
  con `FormRequest::validate($request)`.
- No hay helper `now()` → usar `Carbon::now()`.
- Las policies usan `Laravel\Lumen\Auth\Authorizable` (no el trait de Foundation).
