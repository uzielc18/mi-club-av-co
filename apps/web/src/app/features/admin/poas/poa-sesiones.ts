import type { Mes, PoaActividad, PoaActividadDetalle, Usuario } from '@rigel/shared-types';
import { MESES } from '@rigel/shared-types';

export interface DomingoAsignacion {
  detalle: PoaActividadDetalle;
  /** Nº de sesión dentro de la especialidad (1‑based). */
  sesionIndex: number;
  totalSesiones: number;
}

/** Actividades regulares ordenadas cronológicamente. */
export function regularesOrdenados(actividades: PoaActividad[]): PoaActividad[] {
  return actividades
    .filter((a) => a.tipo === 'regular')
    .sort((a, b) => {
      const ma = MESES.indexOf(a.mes as Mes);
      const mb = MESES.indexOf(b.mes as Mes);
      return ma !== mb ? ma - mb : a.diaInicio - b.diaInicio;
    });
}

export interface AsignacionConClase {
  claseId: string;
  claseNombre: string | null;
  especialidad: string | null;
  especialidadCodigo: string | null;
  responsableClave: string;
  responsables: Usuario[];
  sesionIndex: number;
  totalSesiones: number;
}

/** Mapa actividadId → especialidades asignadas (todas las clases). */
export function asignacionesTodasClases(
  actividades: PoaActividad[],
  detalles: PoaActividadDetalle[],
): Map<string, AsignacionConClase[]> {
  const regulares = regularesOrdenados(actividades);
  const map = new Map<string, AsignacionConClase[]>();

  for (const d of detalles) {
    const idx = regulares.findIndex((a) => a.id === d.actividadId);
    if (idx < 0) continue;
    for (let i = 0; i < d.numSesiones; i++) {
      const a = regulares[idx + i];
      if (!a) break;
      const arr = map.get(a.id) ?? [];
      arr.push({
        claseId: d.claseId,
        claseNombre: d.claseNombre,
        especialidad: d.especialidad,
        especialidadCodigo: d.especialidadCodigo,
        responsableClave: d.responsableClave,
        responsables: d.responsables ?? [],
        sesionIndex: i + 1,
        totalSesiones: d.numSesiones,
      });
      map.set(a.id, arr);
    }
  }

  return map;
}

/** Nombres legibles de los responsables (separados por coma). */
export function nombresUsuarios(usuarios: Usuario[]): string {
  return usuarios.map((u) => `${u.nombre} ${u.apellido ?? ''}`.trim()).join(', ');
}
export function asignacionesPorActividad(
  actividades: PoaActividad[],
  detalles: PoaActividadDetalle[],
  claseId: string,
): Map<string, DomingoAsignacion> {
  const regulares = regularesOrdenados(actividades);
  const map = new Map<string, DomingoAsignacion>();

  for (const d of detalles) {
    if (d.claseId !== claseId) continue;
    const idx = regulares.findIndex((a) => a.id === d.actividadId);
    if (idx < 0) continue;
    for (let i = 0; i < d.numSesiones; i++) {
      const a = regulares[idx + i];
      if (!a) break;
      map.set(a.id, { detalle: d, sesionIndex: i + 1, totalSesiones: d.numSesiones });
    }
  }

  return map;
}
