import type {
  ApiListResponse,
  ApiResponse,
  Clase,
  ClasePayload,
} from '@rigel/shared-types';
import type { HttpClient } from '../http-client';
import type { PaginationParams } from '../pagination';

export interface ClaseListParams extends PaginationParams {
  clubId?: string;
}

/** Recurso CRUD de clases. */
export class ClaseResource {
  constructor(private readonly http: HttpClient) {}

  list(params: ClaseListParams = {}): Promise<ApiListResponse<Clase>> {
    return this.http.get<ApiListResponse<Clase>>('/clases', params);
  }

  mine(): Promise<ApiListResponse<Clase>> {
    return this.http.get<ApiListResponse<Clase>>('/clases/mine');
  }

  get(id: string): Promise<ApiResponse<Clase>> {
    return this.http.get<ApiResponse<Clase>>(`/clases/${id}`);
  }

  create(body: ClasePayload): Promise<ApiResponse<Clase>> {
    return this.http.post<ApiResponse<Clase>>('/clases', body);
  }

  update(id: string, body: ClasePayload): Promise<ApiResponse<Clase>> {
    return this.http.patch<ApiResponse<Clase>>(`/clases/${id}`, body);
  }

  remove(id: string): Promise<{ message: string }> {
    return this.http.delete<{ message: string }>(`/clases/${id}`);
  }
}
