/** Meta de paginación para respuestas de listado. */
export interface PaginationMeta {
  currentPage: number;
  lastPage: number;
  perPage: number;
  total: number;
}

/** Envoltorio de respuesta de recurso único. */
export interface ApiResponse<T> {
  data: T;
}

/** Envoltorio de respuesta de listado paginado. */
export interface ApiListResponse<T> {
  data: T[];
  meta: PaginationMeta;
}

/** Estructura de error de la API. */
export interface ApiError {
  message: string;
  errors?: Record<string, string[]>;
}
