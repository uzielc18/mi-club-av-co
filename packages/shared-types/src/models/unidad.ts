import type { UnidadTipo } from '../enums/unidad-tipo';
import type { Usuario } from './usuario';

/** Unidad (subgrupo de una clase). Tiene máximo 12 integrantes activos. */
export interface Unidad {
  id: string;
  claseId: string;
  nombre: string;
  tipo: UnidadTipo;
  consejeros: Usuario[];
  activo: boolean;
  createdAt: string;
  updatedAt: string;
}

/** Payload para crear/actualizar una unidad. */
export interface UnidadPayload {
  claseId?: string;
  nombre?: string;
  tipo?: UnidadTipo;
  /** Exactamente 2 consejeros (usuarios con rol CONSEJERO). */
  consejeroIds?: string[];
  activo?: boolean;
}
