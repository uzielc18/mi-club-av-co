import type { Usuario } from './usuario';

/** Respuesta de login/registro: usuario + tokens JWT. */
export interface AuthResponse {
  user: Usuario;
  accessToken: string;
  refreshToken: string;
}

/** Respuesta de refresh de token. */
export interface RefreshResponse {
  accessToken: string;
}

/** Payload de login. */
export interface LoginRequest {
  email: string;
  password: string;
}

/** Payload de registro (padre/tutor por defecto). */
export interface RegisterRequest {
  nombre: string;
  apellido: string;
  email: string;
  password: string;
}
