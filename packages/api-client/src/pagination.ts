import type { PaginationMeta } from '@rigel/shared-types';

/** Parámetros comunes de paginación aceptados por los listados. */
export interface PaginationParams {
  page?: number;
  perPage?: number;
  q?: string;
}

/** Resultado paginado desenvuelto (data + meta). */
export interface Paginated<T> {
  data: T[];
  meta: PaginationMeta;
}

export { type PaginationMeta };
