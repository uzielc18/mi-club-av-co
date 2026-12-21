import type {
  ApiListResponse,
  ApiResponse,
  Integrante,
  IntegrantePayload,
} from '@rigel/shared-types';
import type { HttpClient } from '../http-client';
import type { PaginationParams } from '../pagination';

export interface IntegranteListParams extends PaginationParams {
  unidadId?: string;
  claseId?: string;
}

/** Recurso CRUD de integrantes. */
export class IntegranteResource {
  constructor(private readonly http: HttpClient) {}

  list(params: IntegranteListParams = {}): Promise<ApiListResponse<Integrante>> {
    return this.http.get<ApiListResponse<Integrante>>('/integrantes', params);
  }

  get(id: string): Promise<ApiResponse<Integrante>> {
    return this.http.get<ApiResponse<Integrante>>(`/integrantes/${id}`);
  }

  create(body: IntegrantePayload): Promise<ApiResponse<Integrante>> {
    return this.http.post<ApiResponse<Integrante>>('/integrantes', body);
  }

  update(id: string, body: IntegrantePayload): Promise<ApiResponse<Integrante>> {
    return this.http.patch<ApiResponse<Integrante>>(`/integrantes/${id}`, body);
  }

  remove(id: string): Promise<{ message: string }> {
    return this.http.delete<{ message: string }>(`/integrantes/${id}`);
  }
}
