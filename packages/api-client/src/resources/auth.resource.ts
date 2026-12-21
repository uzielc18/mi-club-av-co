import type {
  ApiResponse,
  AuthResponse,
  LoginRequest,
  RefreshResponse,
  RegisterRequest,
  Usuario,
} from '@rigel/shared-types';
import type { HttpClient } from '../http-client';

/** Recurso de autenticación (login, registro, refresh, sesión). */
export class AuthResource {
  constructor(private readonly http: HttpClient) {}

  login(body: LoginRequest): Promise<AuthResponse> {
    return this.http.post<AuthResponse>('/auth/login', body);
  }

  register(body: RegisterRequest): Promise<AuthResponse> {
    return this.http.post<AuthResponse>('/auth/register', body);
  }

  refresh(refreshToken: string): Promise<RefreshResponse> {
    return this.http.post<RefreshResponse>('/auth/refresh', { refreshToken });
  }

  logout(): Promise<{ message: string }> {
    return this.http.post<{ message: string }>('/auth/logout');
  }

  me(): Promise<ApiResponse<Usuario>> {
    return this.http.get<ApiResponse<Usuario>>('/auth/me');
  }
}
