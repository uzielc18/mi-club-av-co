# Caso 1 — POA general (Plan Operativo Anual)

> Estado: **implementado**.

## Descripción

La directiva organiza el POA del club (Conquistadores o Aventureros) y sus actividades
por mes. Cada usuario solo accede al club al que pertenece.

## Roles y alcance por club

| Rol | Acceso |
|-----|--------|
| ADMIN | general, único, acceso total |
| DIRECTOR (directiva/admin de club) | gestiona el POA de su club |
| INSTRUCTOR / CONSEJERO / PADRE | por club |

`usuarios.club_id` define el club de cada usuario (ADMIN sin club).

## Modelo de datos

```
poas (cabecera)
├── id, club_id, anio, objetivo, estado
├── meta_participantes, meta_miembros, meta_estudiantes_biblia, meta_bautismos
└── unique(club_id, anio)

poa_directiva (pivot, multi-persona por cargo)
├── id, poa_id, cargo (directora|asociada|secretaria|tesorera), usuario_id

poa_actividades
├── id, poa_id, mes, fecha_inicio, fecha_fin (nullable)
├── nombre, responsable_clave, detalle, presupuesto_estimado

poa_actividad_responsables (pivot, personas específicas)
├── actividad_id, usuario_id
```

## Decisiones

- Responsable = **palabra clave** (`instructor`, `directiva`, `consejeros`,
  `ministerio_infantil`, `padres`, `general`) + personas específicas opcionales (multi).
- **Fecha inicio + fecha fin**; si es un solo día, fecha_fin = null.
- **Presupuesto estimado** (el gasto real con boletas se agrega en otro módulo).

## Endpoints

- `GET/POST /poas` · `GET/PATCH/DELETE /poas/{id}`
- `POST /poas/{id}/actividades` · `PATCH/DELETE /actividades/{id}`

## Wireframes

Ver `docs/casos-de-uso/caso-1-poa.md` (histórico) y la sección correspondiente en el
chat de aprobación.
