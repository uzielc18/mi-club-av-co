import { Injectable, computed, signal } from '@angular/core';
import { ApiClient } from '@rigel/api-client';
import type { RegisterRequest, Rol, Usuario } from '@rigel/shared-types';

const ACCESS_KEY = 'rigel_access_token';
const REFRESH_KEY = 'rigel_refresh_token';
const USER_KEY = 'rigel_user';

@Injectable({ providedIn: 'root' })
export class AuthService {
  private readonly accessToken = signal<string | null>(localStorage.getItem(ACCESS_KEY));
  private readonly user = signal<Usuario | null>(this.loadUser());

  readonly isAuthenticated = computed(() => this.accessToken() !== null);
  readonly currentUser = this.user.asReadonly();
  readonly currentRol = computed<Rol | null>(() => this.user()?.rol ?? null);
  readonly nombreCompleto = computed(() => {
    const u = this.user();
    return u ? `${u.nombre} ${u.apellido}` : '';
  });

  constructor(private readonly api: ApiClient) {}

  async login(email: string, password: string): Promise<void> {
    const res = await this.api.auth.login({ email, password });
    this.persist(res.user, res.accessToken, res.refreshToken);
  }

  async register(payload: RegisterRequest): Promise<void> {
    const res = await this.api.auth.register(payload);
    this.persist(res.user, res.accessToken, res.refreshToken);
  }

  logout(): void {
    localStorage.removeItem(ACCESS_KEY);
    localStorage.removeItem(REFRESH_KEY);
    localStorage.removeItem(USER_KEY);
    this.accessToken.set(null);
    this.user.set(null);
  }

  private persist(user: Usuario, access: string, refresh: string): void {
    localStorage.setItem(ACCESS_KEY, access);
    localStorage.setItem(REFRESH_KEY, refresh);
    localStorage.setItem(USER_KEY, JSON.stringify(user));
    this.accessToken.set(access);
    this.user.set(user);
  }

  private loadUser(): Usuario | null {
    const raw = localStorage.getItem(USER_KEY);
    return raw ? (JSON.parse(raw) as Usuario) : null;
  }
}
