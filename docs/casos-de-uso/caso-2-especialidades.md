# Caso 2 — Actividades regulares + especialidades

> Estado: **implementado**.

## Descripción

Dentro del POA general hay domingos "actividades regulares" con dos momentos:

1. **Rincón de unidades** (por unidad): asistencia, control de higiene, etc.
   → corresponde al módulo de **asistencia/checklist** (no forma parte del POA).
2. **Especialidad** (por clase): todas las unidades se juntan a desarrollarla.
   → esto es lo que se refleja en el POA.

## Modelo de datos

```
poa_actividades + tipo: 'general' | 'regular'

poa_actividad_detalles
├── id
├── actividad_id → poa_actividades (la actividad "regular")
├── clase_id → clases
├── especialidad (texto libre)
├── num_sesiones (int, libre: 1, 2, 3, 4…)
└── timestamps
```

## Visibilidad

| Rol | Ve |
|-----|-----|
| Directiva | todas las clases del club |
| Instructor | su clase |
| Consejero | la clase de su unidad |

## Decisiones

- Detalle **por clase** (no por unidad).
- **Especialidad** = texto libre (catálogo por clase, del cuadernillo + libres, se hace después).
- **Nº sesiones** = entero libre (normalmente 2, puede ser 1–4 o más).

## Wireframes

Ver el chat de aprobación (Pantallas A, B, C — detalle por clase).
