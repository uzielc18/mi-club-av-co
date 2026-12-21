import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { ApiClient } from '@rigel/api-client';
import type { Rol, Usuario } from '@rigel/shared-types';
import { ROLES, ROL_LABELS } from '@rigel/shared-types';

@Component({
  selector: 'app-usuario-list',
  templateUrl: './usuario-list.component.html',
})
export class UsuarioListComponent {
  private readonly api = inject(ApiClient);
  private readonly router = inject(Router);

  readonly usuarios = signal<Usuario[]>([]);
  readonly loading = signal(false);
  readonly error = signal<string | null>(null);

  readonly q = signal('');
  readonly rol = signal<Rol | ''>('');
  readonly roles = ROLES;

  constructor() {
    void this.load();
  }

  async load(): Promise<void> {
    this.loading.set(true);
    this.error.set(null);
    try {
      const res = await this.api.usuarios.list({
        perPage: 200,
        q: this.q() || undefined,
        rol: this.rol() || undefined,
      });
      this.usuarios.set(res.data);
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al cargar los usuarios.');
    } finally {
      this.loading.set(false);
    }
  }

  rolLabel(rol: string): string {
    return ROL_LABELS[rol as Rol];
  }

  onSearch(event: Event): void {
    this.q.set((event.target as HTMLInputElement).value);
    void this.load();
  }

  onFilterRol(event: Event): void {
    this.rol.set((event.target as HTMLSelectElement).value as Rol | '');
    void this.load();
  }

  create(): void {
    void this.router.navigate(['/admin/usuarios/new']);
  }

  edit(id: string): void {
    void this.router.navigate(['/admin/usuarios', id]);
  }

  async remove(usuario: Usuario): Promise<void> {
    if (!confirm(`¿Eliminar a ${usuario.nombre} ${usuario.apellido}?`)) return;
    try {
      await this.api.usuarios.remove(usuario.id);
      await this.load();
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'No se pudo eliminar.');
    }
  }
}
