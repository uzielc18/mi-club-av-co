import type { ApiListResponse, ApiResponse, Especialidad } from '@rigel/shared-types';
import type { HttpClient } from '../http-client';

export interface EspecialidadListParams {
  area?: string;
  claseId?: string;
  q?: string;
  perPage?: number;
  page?: number;
}

/** Recurso del catálogo de especialidades. */
export class EspecialidadResource {
  constructor(private readonly http: HttpClient) {}

  list(params: EspecialidadListParams = {}): Promise<ApiListResponse<Especialidad>> {
    return this.http.get<ApiListResponse<Especialidad>>('/especialidades', params);
  }

  get(id: string): Promise<ApiResponse<Especialidad>> {
    return this.http.get<ApiResponse<Especialidad>>(`/especialidades/${id}`);
  }

  update(
    id: string,
    body: Partial<Pick<Especialidad, 'nombre' | 'area' | 'claseId' | 'requisitos' | 'activo'>>,
  ): Promise<ApiResponse<Especialidad>> {
    return this.http.put<ApiResponse<Especialidad>>(`/especialidades/${id}`, body);
  }

  uploadLogotipo(id: string, file: File): Promise<ApiResponse<Especialidad>> {
    const formData = new FormData();
    formData.append('logotipo', file);
    return this.http.upload<ApiResponse<Especialidad>>(`/especialidades/${id}/logotipo`, formData);
  }
}
