import type { Genero } from '../enums/genero';

/** Integrante (niño/adolescente) de una unidad. */
export interface Integrante {
  id: string;
  unidadId: string;
  nombre: string;
  apellido: string;
  fechaNacimiento: string;
  genero: Genero;
  activo: boolean;
  createdAt: string;
  updatedAt: string;
}

/** Payload para crear/actualizar un integrante. */
export interface IntegrantePayload {
  unidadId?: string;
  nombre?: string;
  apellido?: string;
  fechaNacimiento?: string;
  genero?: Genero;
  activo?: boolean;
}
