/**
 * URL base de la API.
 * En desarrollo apunta a la API Lumen local (ver proxy.conf.json de apps/web).
 * En producción se configura por entorno (Amplify / EAS).
 */
export const API_BASE_URL = 'http://localhost:8000/api/v1';

/** Construye una ruta absoluta dentro de /api/v1. */
export function endpoint(path: string): string {
  return `${API_BASE_URL}${path.startsWith('/') ? path : `/${path}`}`;
}
