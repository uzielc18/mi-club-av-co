import type {
  ApiListResponse,
  ApiResponse,
  Club,
  ClubPayload,
  ClubTipo,
} from '@rigel/shared-types';
import type { HttpClient } from '../http-client';
import type { PaginationParams } from '../pagination';

export interface ClubListParams extends PaginationParams {
  tipo?: ClubTipo;
}

/** Recurso CRUD de clubes. */
export class ClubResource {
  constructor(private readonly http: HttpClient) {}

  list(params: ClubListParams = {}): Promise<ApiListResponse<Club>> {
    return this.http.get<ApiListResponse<Club>>('/clubes', params);
  }

  get(id: string): Promise<ApiResponse<Club>> {
    return this.http.get<ApiResponse<Club>>(`/clubes/${id}`);
  }

  create(body: ClubPayload): Promise<ApiResponse<Club>> {
    return this.http.post<ApiResponse<Club>>('/clubes', body);
  }

  update(id: string, body: ClubPayload): Promise<ApiResponse<Club>> {
    return this.http.patch<ApiResponse<Club>>(`/clubes/${id}`, body);
  }

  remove(id: string): Promise<{ message: string }> {
    return this.http.delete<{ message: string }>(`/clubes/${id}`);
  }
}
