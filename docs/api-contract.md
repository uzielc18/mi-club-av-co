# Contrato de API

Fuente de verdad del contrato entre web, mobile y backend. Base URL: `/api/v1`.

## Convenciones

- Rutas en **kebab-case plural**; payloads y respuestas en **camelCase**.
- Autenticación: header `Authorization: Bearer <accessToken>`.
- IDs **UUID** (string).
- Listados: `{ data: [...], meta: { currentPage, lastPage, perPage, total } }`.
- Recurso: `{ data: {...} }`.
- Errores: `{ message, errors? }`.

---

## AUTH

| Método | Ruta | Descripción |
| --- | --- | --- |
| POST | `/auth/login` | Login → tokens JWT |
| POST | `/auth/register` | Registro (rol PADRE) → tokens JWT |
| POST | `/auth/refresh` | Renovar access token |
| POST | `/auth/logout` | Cerrar sesión (cliente descarta token) |
| GET | `/auth/me` | Perfil del autenticado (🔒) |

**POST `/auth/login`**

Payload: `{ email: string, password: string }`

Respuesta `200`:
```json
{
  "user": { "id", "nombre", "apellido", "email", "rol", "telefono", "activo", "createdAt", "updatedAt" },
  "accessToken": "…",
  "refreshToken": "…"
}
```

**POST `/auth/refresh`** — payload `{ refreshToken }` → `200 { accessToken }`.

**GET `/auth/me`** → `200 { data: Usuario }`.

---

## CLUBES (🔒)

| Método | Ruta | Rol | Descripción |
| --- | --- | --- | --- |
| GET | `/clubes` | autenticado | Listar (filtros: `tipo`, `q`) |
| POST | `/clubes` | ADMIN | Crear |
| GET | `/clubes/{id}` | autenticado | Detalle |
| PATCH | `/clubes/{id}` | ADMIN | Editar |
| DELETE | `/clubes/{id}` | ADMIN | Eliminar |

Payload crear/editar: `{ nombre, tipo: conquistadores|aventureros, activo? }`

`Club` = `{ id, nombre, tipo, slug, activo, createdAt, updatedAt }`

---

## CLASES (🔒)

| Método | Ruta | Rol | Descripción |
| --- | --- | --- | --- |
| GET | `/clases` | autenticado | Listar (filtros: `clubId`, `q`) |
| POST | `/clases` | ADMIN, INSTRUCTOR | Crear |
| GET | `/clases/{id}` | autenticado | Detalle |
| PATCH | `/clases/{id}` | ADMIN, INSTRUCTOR | Editar |
| DELETE | `/clases/{id}` | ADMIN, INSTRUCTOR | Eliminar |

Payload crear: `{ clubId, nombre, edadMin, edadMax, instructorId?, activo? }`

`Clase` = `{ id, clubId, nombre, edadMin, edadMax, instructorId, instructor: Usuario|null, activo, createdAt, updatedAt }`

---

## UNIDADES (🔒)

| Método | Ruta | Rol | Descripción |
| --- | --- | --- | --- |
| GET | `/unidades` | autenticado | Listar (filtros: `claseId`, `q`) |
| POST | `/unidades` | ADMIN, INSTRUCTOR, CONSEJERO | Crear |
| GET | `/unidades/{id}` | autenticado | Detalle |
| PATCH | `/unidades/{id}` | ADMIN, INSTRUCTOR, CONSEJERO | Editar |
| DELETE | `/unidades/{id}` | ADMIN, INSTRUCTOR, CONSEJERO | Eliminar |

Payload crear: `{ claseId, nombre, tipo: H|M|Mixta, consejeroIds: string[2], activo? }`

- `consejeroIds` debe tener **exactamente 2** usuarios con rol `CONSEJERO` (regla de dominio).

`Unidad` = `{ id, claseId, nombre, tipo, consejeros: Usuario[], activo, createdAt, updatedAt }`

---

## INTEGRANTES (🔒)

| Método | Ruta | Rol | Descripción |
| --- | --- | --- | --- |
| GET | `/integrantes` | autenticado | Listar (filtros: `unidadId`, `claseId`, `q`) |
| POST | `/integrantes` | ADMIN, INSTRUCTOR, CONSEJERO | Crear |
| GET | `/integrantes/{id}` | autenticado | Detalle |
| PATCH | `/integrantes/{id}` | ADMIN, INSTRUCTOR, CONSEJERO | Editar |
| DELETE | `/integrantes/{id}` | ADMIN, INSTRUCTOR, CONSEJERO | Desactivar (soft) |

Payload crear: `{ unidadId, nombre, apellido, fechaNacimiento, genero: M|F, activo? }`

- **Regla**: máx. **12 integrantes activos** por unidad. Superarlo → `422`
  `{ message, errors: { unidadId: [...] } }`.

`Integrante` = `{ id, unidadId, nombre, apellido, fechaNacimiento, genero, activo, createdAt, updatedAt }`

---

## USUARIOS (🔒 ADMIN)

| Método | Ruta | Descripción |
| --- | --- | --- |
| GET | `/usuarios` | Listar (filtros: `rol`, `q`) |
| POST | `/usuarios` | Crear |
| GET | `/usuarios/{id}` | Detalle |
| PATCH | `/usuarios/{id}` | Editar |
| DELETE | `/usuarios/{id}` | Eliminar |

Payload crear: `{ nombre, apellido, email, password, rol, telefono?, activo? }`

`Usuario` = `{ id, nombre, apellido, email, rol, telefono, activo, createdAt, updatedAt }`

---

## POA (🔒)

| Método | Ruta | Rol | Descripción |
| --- | --- | --- | --- |
| GET | `/poas` | autenticado | Listar (alcance por club) |
| POST | `/poas` | ADMIN, DIRECTOR | Crear POA (con directiva) |
| GET | `/poas/{id}` | autenticado | Detalle (actividades + detalles) |
| PATCH | `/poas/{id}` | ADMIN, DIRECTOR | Editar cabecera + directiva |
| DELETE | `/poas/{id}` | ADMIN, DIRECTOR | Eliminar |
| POST | `/poas/{id}/actividades` | ADMIN, DIRECTOR | Crear actividad |
| PATCH | `/actividades/{id}` | ADMIN, DIRECTOR | Editar actividad |
| DELETE | `/actividades/{id}` | ADMIN, DIRECTOR | Eliminar actividad |
| PUT | `/actividades/{id}/detalle` | staff | Llenar especialidad (por clase) |
| DELETE | `/actividades/{id}/detalle/{claseId}` | staff | Quitar especialidad |
| GET | `/clases/mine` | staff | Clases que gestiona el usuario |
| GET | `/especialidades` | autenticado | Catálogo (filtros: `area`, `claseId`, `q`) |
| GET | `/especialidades/{id}` | autenticado | Detalle (requisitos) |

> `staff` en el detalle = ADMIN, DIRECTOR (su club), INSTRUCTOR (su clase) o CONSEJERO
> (la clase de su unidad) — regla `User::puedeGestionarClase`.

## Roles

`ADMIN` (general, único) · `DIRECTOR` (directiva/admin de club) · `INSTRUCTOR` · `CONSEJERO` · `PADRE`.

> El resto de módulos (presupuesto, calendario, temas, asistencia, checklist,
> red familiar, pagos, notificaciones, dashboard) se agregan en fases posteriores.
