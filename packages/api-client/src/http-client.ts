import type { ApiError } from '@rigel/shared-types';
import { API_BASE_URL } from './endpoints';

/** Error tipado lanzado cuando la API responde con status no-2xx. */
export class ApiClientError extends Error {
  readonly status: number;
  readonly errors?: Record<string, string[]>;

  constructor(message: string, status: number, errors?: Record<string, string[]>) {
    super(message);
    this.name = 'ApiClientError';
    this.status = status;
    this.errors = errors;
  }

  /** Mensaje de error de validación para un campo, si existe. */
  fieldError(field: string): string | undefined {
    return this.errors?.[field]?.[0];
  }
}

export interface ApiClientConfig {
  baseUrl?: string;
  getAccessToken?: () => string | null;
}

type QueryValue = string | number | boolean | null | undefined;

/** Cliente HTTP ligero (fetch) con soporte de token JWT y errores tipados. */
export class HttpClient {
  private readonly baseUrl: string;
  private readonly getAccessToken: () => string | null;

  constructor(config: ApiClientConfig = {}) {
    this.baseUrl = (config.baseUrl ?? API_BASE_URL).replace(/\/$/, '');
    this.getAccessToken = config.getAccessToken ?? (() => null);
  }

  private buildUrl(path: string, params?: object): string {
    const url = `${this.baseUrl}${path.startsWith('/') ? path : `/${path}`}`;
    if (!params) return url;
    const qs = Object.entries(params)
      .filter(([, v]) => v !== undefined && v !== null && v !== '')
      .map(([k, v]) => `${encodeURIComponent(k)}=${encodeURIComponent(String(v as QueryValue))}`)
      .join('&');
    return qs ? `${url}?${qs}` : url;
  }

  private async request<T>(method: string, path: string, body?: unknown, params?: object): Promise<T> {
    const headers: Record<string, string> = { Accept: 'application/json' };
    if (body !== undefined) headers['Content-Type'] = 'application/json';

    const token = this.getAccessToken();
    if (token) headers['Authorization'] = `Bearer ${token}`;

    const response = await fetch(this.buildUrl(path, params), {
      method,
      headers,
      body: body !== undefined ? JSON.stringify(body) : undefined,
    });

    const text = await response.text();
    const data: unknown = text ? JSON.parse(text) : null;

    if (!response.ok) {
      const err = data as Partial<ApiError> | null;
      throw new ApiClientError(
        err?.message ?? `Error ${response.status}`,
        response.status,
        err?.errors,
      );
    }

    return data as T;
  }

  get<T>(path: string, params?: object): Promise<T> {
    return this.request<T>('GET', path, undefined, params);
  }

  post<T>(path: string, body?: unknown): Promise<T> {
    return this.request<T>('POST', path, body);
  }

  patch<T>(path: string, body?: unknown): Promise<T> {
    return this.request<T>('PATCH', path, body);
  }

  put<T>(path: string, body?: unknown): Promise<T> {
    return this.request<T>('PUT', path, body);
  }

  /** Envío multipart (FormData) para subir archivos. */
  async upload<T>(path: string, formData: FormData): Promise<T> {
    const headers: Record<string, string> = { Accept: 'application/json' };
    const token = this.getAccessToken();
    if (token) headers['Authorization'] = `Bearer ${token}`;

    const response = await fetch(this.buildUrl(path), {
      method: 'POST',
      headers,
      body: formData,
    });

    const text = await response.text();
    const data: unknown = text ? JSON.parse(text) : null;

    if (!response.ok) {
      const err = data as Partial<ApiError> | null;
      throw new ApiClientError(
        err?.message ?? `Error ${response.status}`,
        response.status,
        err?.errors,
      );
    }

    return data as T;
  }

  delete<T>(path: string): Promise<T> {
    return this.request<T>('DELETE', path);
  }
}
