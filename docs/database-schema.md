# Esquema de Base de Datos (PostgreSQL)

> Fase 1. Convención: tablas y columnas en **snake_case**, tablas en plural.

## Convenciones globales

| Aspecto | Decisión |
| --- | --- |
| Motor | PostgreSQL 16 (local: docker-compose). Tests: SQLite `:memory:`. |
| Clave primaria | **UUID** (string), generada por la app (`HasUuids` de Eloquent). |
| Enums | `varchar` + `CHECK` (via `$table->enum()`), validados también en la app. |
| Timestamps | `created_at` + `updated_at` en toda tabla mutable. |
| Soft delete | `integrantes` usa `activo=false` (preserva historial). |
| FKs | `CASCADE` para hijos dependientes (clases→clube, unidades→clase, consejeros); `RESTRICT` para `integrantes.unidad_id`; `SET NULL` para `clases.instructor_id`. |

## Diagrama de entidades

```text
clubes ─┬─< clases ──< unidades ──< integrantes
        │               │
        │               └──< consejeros >── usuarios (CONSEJERO)
        │
        └── usuarios (roles: ADMIN | INSTRUCTOR | CONSEJERO | PADRE)

clases.instructor_id ──> usuarios (INSTRUCTOR)
```

## Tablas

### `clubes`
| Columna | Tipo | Notas |
| --- | --- | --- |
| id | uuid PK | |
| nombre | varchar | |
| tipo | varchar + CHECK | `conquistadores` \| `aventureros` |
| slug | varchar UNIQUE | generado desde `nombre` |
| activo | boolean | default true |
| created_at / updated_at | timestamps | |

### `usuarios`
| Columna | Tipo | Notas |
| --- | --- | --- |
| id | uuid PK | |
| nombre / apellido | varchar | |
| email | varchar UNIQUE | |
| password | varchar | bcrypt |
| rol | varchar + CHECK | `ADMIN` \| `INSTRUCTOR` \| `CONSEJERO` \| `PADRE` |
| telefono | varchar NULL | |
| activo | boolean | default true |
| created_at / updated_at | timestamps | |

### `clases`
| Columna | Tipo | Notas |
| --- | --- | --- |
| id | uuid PK | |
| club_id | uuid FK → clubes | ON DELETE CASCADE |
| nombre | varchar | |
| edad_min / edad_max | integer | rango de edad (1 clase por edad) |
| instructor_id | uuid FK → usuarios NULL | ON DELETE SET NULL |
| activo | boolean | default true |
| created_at / updated_at | timestamps | |

### `unidades`
| Columna | Tipo | Notas |
| --- | --- | --- |
| id | uuid PK | |
| clase_id | uuid FK → clases | ON DELETE CASCADE |
| nombre | varchar | |
| tipo | varchar + CHECK | `H` \| `M` \| `Mixta` |
| activo | boolean | default true |
| created_at / updated_at | timestamps | |

### `consejeros` (pivot usuario ↔ unidad)
| Columna | Tipo | Notas |
| --- | --- | --- |
| unidad_id | uuid FK → unidades | ON DELETE CASCADE · PK compuesta |
| usuario_id | uuid FK → usuarios | ON DELETE CASCADE · PK compuesta |
| created_at / updated_at | timestamps | |

> Regla de dominio: **exactamente 2** consejeros (rol CONSEJERO) por unidad.

### `integrantes`
| Columna | Tipo | Notas |
| --- | --- | --- |
| id | uuid PK | |
| unidad_id | uuid FK → unidades | ON DELETE RESTRICT |
| nombre / apellido | varchar | |
| fecha_nacimiento | date | |
| genero | varchar + CHECK | `M` \| `F` |
| activo | boolean | default true |
| created_at / updated_at | timestamps | |

> Regla de dominio: **máx. 12 integrantes activos** por unidad. Se valida en
> `IntegranteService` (transacción + `lockForUpdate`). Un trigger a nivel de BD es
> un hardening opcional (Postgres-only, no cubierto por los tests SQLite).

## Datos sembrados (`DatabaseSeeder`)

- 2 clubes: Conquistadores Rigel, Aventureros Rigel.
- Clases Conquistadores: Amigo (10), Compañero (11), Explorador (12), Pionero (13),
  Excursionista (14), Guía (15).
- Clases Aventureros: Abejitas (6), Rayitos (7), Constructores (8), Manos Ayudadoras (9).
- 2 unidades por clase (Hombres/Mujeres) con 2 consejeros cada una.
- Integrantes de prueba (respetando máx. 12).
- Roles: ADMIN (global), DIRECTOR por club, INSTRUCTOR por clase, CONSEJERO por unidad.
- Login demo: `admin@rigel.org` / `password`, `director-aventureros@rigel.org`, `director-conquistadores@rigel.org`.

## Módulo POA (Fase 2)

### `poas`
| Columna | Tipo | Notas |
| --- | --- | --- |
| id | uuid PK | |
| club_id | uuid FK → clubes | ON DELETE CASCADE |
| anio | integer | unique(club_id, anio) |
| objetivo | text NULL | |
| meta_participantes / meta_miembros / meta_estudiantes_biblia / meta_bautismos | integer | |
| estado | varchar + CHECK | borrador \| enviado \| aprobado \| rechazado |
| created_at / updated_at | timestamps | |

### `poa_directiva` (pivot multi-persona por cargo)
| Columna | Tipo |
| --- | --- |
| id | uuid PK |
| poa_id | uuid FK → poas (CASCADE) |
| cargo | varchar + CHECK (directora \| asociada \| secretaria \| tesorera) |
| usuario_id | uuid FK → usuarios (CASCADE) |

### `poa_actividades`
| Columna | Tipo | Notas |
| --- | --- | --- |
| id | uuid PK | |
| poa_id | uuid FK → poas (CASCADE) | |
| tipo | varchar + CHECK | general \| regular |
| mes | varchar + CHECK | enero..diciembre |
| dia_inicio | integer | 1-31 |
| dia_fin | integer NULL | null = un solo día |
| nombre | varchar | |
| responsable_clave | varchar NULL | palabra clave del responsable |
| detalle | text NULL | |
| presupuesto_estimado | decimal(12,2) | |

> La fecha completa se deriva del `poas.anio` + `mes` + `dia_inicio/dia_fin`; la API
> devuelve `fechaInicio`/`fechaFin` y `diaSemana` (ej. "domingo") para poder contar
> cuántos domingos hubo actividades regulares.

### `poa_actividad_responsables` (pivot personas específicas)
| Columna | Tipo |
| --- | --- |
| actividad_id | uuid FK → poa_actividades (CASCADE) · PK |
| usuario_id | uuid FK → usuarios (CASCADE) · PK |

### `especialidades` (catálogo de especialidades del manual)
| Columna | Tipo |
| --- | --- |
| id | uuid PK |
| codigo | varchar UNIQUE (ej. "AM 001") |
| nombre | varchar |
| area | varchar + CHECK (AM \| HD \| EN \| AR \| AE) |
| clase_id | uuid FK → clases (SET NULL, nullable) |
| requisitos | text NULL |
| logotipo | varchar NULL (nombre de archivo de la insignia) |
| activo | boolean |

### `poa_actividad_detalles` (especialidad por clase, en actividades "regular")
| Columna | Tipo |
| --- | --- |
| id | uuid PK |
| actividad_id | uuid FK → poa_actividades (CASCADE) |
| clase_id | uuid FK → clases (CASCADE) |
| especialidad_id | uuid FK → especialidades (RESTRICT) |
| num_sesiones | integer |

> unique(actividad_id, clase_id). Visibilidad: directiva → todo el club · instructor → su clase ·
> consejero → la clase de su unidad (regla en `User::puedeGestionarClase`).
