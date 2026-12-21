import type { Rol } from '../enums/rol';

/** Usuario del sistema (autenticado, con rol). */
export interface Usuario {
  id: string;
  nombre: string;
  apellido: string;
  email: string;
  rol: Rol;
  clubId: string | null;
  telefono: string | null;
  activo: boolean;
  createdAt: string;
  updatedAt: string;
}

/** Payload para crear/actualizar un usuario (admin). */
export interface UsuarioPayload {
  nombre?: string;
  apellido?: string;
  email?: string;
  password?: string;
  rol?: Rol;
  clubId?: string | null;
  telefono?: string | null;
  activo?: boolean;
}
