import type {
  ApiListResponse,
  ApiResponse,
  Unidad,
  UnidadPayload,
} from '@rigel/shared-types';
import type { HttpClient } from '../http-client';
import type { PaginationParams } from '../pagination';

export interface UnidadListParams extends PaginationParams {
  claseId?: string;
}

/** Recurso CRUD de unidades. */
export class UnidadResource {
  constructor(private readonly http: HttpClient) {}

  list(params: UnidadListParams = {}): Promise<ApiListResponse<Unidad>> {
    return this.http.get<ApiListResponse<Unidad>>('/unidades', params);
  }

  get(id: string): Promise<ApiResponse<Unidad>> {
    return this.http.get<ApiResponse<Unidad>>(`/unidades/${id}`);
  }

  create(body: UnidadPayload): Promise<ApiResponse<Unidad>> {
    return this.http.post<ApiResponse<Unidad>>('/unidades', body);
  }

  update(id: string, body: UnidadPayload): Promise<ApiResponse<Unidad>> {
    return this.http.patch<ApiResponse<Unidad>>(`/unidades/${id}`, body);
  }

  remove(id: string): Promise<{ message: string }> {
    return this.http.delete<{ message: string }>(`/unidades/${id}`);
  }
}
