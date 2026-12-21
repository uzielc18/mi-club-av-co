import type { Usuario } from './usuario';

/** Clase (por rango de edad) dentro de un club. */
export interface Clase {
  id: string;
  clubId: string;
  nombre: string;
  edadMin: number;
  edadMax: number;
  instructorId: string | null;
  instructor: Usuario | null;
  activo: boolean;
  createdAt: string;
  updatedAt: string;
}

/** Payload para crear/actualizar una clase. */
export interface ClasePayload {
  clubId?: string;
  nombre?: string;
  edadMin?: number;
  edadMax?: number;
  instructorId?: string | null;
  activo?: boolean;
}
