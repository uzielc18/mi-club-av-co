import type { ClubTipo } from '../enums/club-tipo';

/** Club (Conquistadores o Aventureros) de la iglesia. */
export interface Club {
  id: string;
  nombre: string;
  tipo: ClubTipo;
  slug: string;
  activo: boolean;
  createdAt: string;
  updatedAt: string;
}

/** Payload para crear/actualizar un club. */
export interface ClubPayload {
  nombre?: string;
  tipo?: ClubTipo;
  activo?: boolean;
}
