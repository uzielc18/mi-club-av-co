import type {
  ApiListResponse,
  ApiResponse,
  Rol,
  Usuario,
  UsuarioPayload,
} from '@rigel/shared-types';
import type { HttpClient } from '../http-client';
import type { PaginationParams } from '../pagination';

export interface UsuarioListParams extends PaginationParams {
  rol?: Rol;
}

/** Recurso CRUD de usuarios (solo ADMIN). */
export class UsuarioResource {
  constructor(private readonly http: HttpClient) {}

  list(params: UsuarioListParams = {}): Promise<ApiListResponse<Usuario>> {
    return this.http.get<ApiListResponse<Usuario>>('/usuarios', params);
  }

  get(id: string): Promise<ApiResponse<Usuario>> {
    return this.http.get<ApiResponse<Usuario>>(`/usuarios/${id}`);
  }

  create(body: UsuarioPayload): Promise<ApiResponse<Usuario>> {
    return this.http.post<ApiResponse<Usuario>>('/usuarios', body);
  }

  update(id: string, body: UsuarioPayload): Promise<ApiResponse<Usuario>> {
    return this.http.patch<ApiResponse<Usuario>>(`/usuarios/${id}`, body);
  }

  remove(id: string): Promise<{ message: string }> {
    return this.http.delete<{ message: string }>(`/usuarios/${id}`);
  }
}
