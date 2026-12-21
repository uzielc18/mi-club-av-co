import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { ApiClient } from '@rigel/api-client';
import type { Clase, Unidad } from '@rigel/shared-types';

@Component({
  selector: 'app-unidad-list',
  templateUrl: './unidad-list.component.html',
})
export class UnidadListComponent {
  private readonly api = inject(ApiClient);
  private readonly router = inject(Router);

  readonly unidades = signal<Unidad[]>([]);
  readonly clases = signal<Clase[]>([]);
  readonly loading = signal(false);
  readonly error = signal<string | null>(null);

  readonly q = signal('');
  readonly claseId = signal('');

  constructor() {
    void this.loadClases();
    void this.load();
  }

  async loadClases(): Promise<void> {
    const res = await this.api.clases.list({ perPage: 200 });
    this.clases.set(res.data);
  }

  async load(): Promise<void> {
    this.loading.set(true);
    this.error.set(null);
    try {
      const res = await this.api.unidades.list({
        perPage: 200,
        q: this.q() || undefined,
        claseId: this.claseId() || undefined,
      });
      this.unidades.set(res.data);
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al cargar las unidades.');
    } finally {
      this.loading.set(false);
    }
  }

  consejerosNombres(unidad: Unidad): string {
    return unidad.consejeros.map((c) => `${c.nombre} ${c.apellido}`).join(', ') || '—';
  }

  onSearch(event: Event): void {
    this.q.set((event.target as HTMLInputElement).value);
    void this.load();
  }

  onFilterClase(event: Event): void {
    this.claseId.set((event.target as HTMLSelectElement).value);
    void this.load();
  }

  create(): void {
    void this.router.navigate(['/admin/unidades/new']);
  }

  edit(id: string): void {
    void this.router.navigate(['/admin/unidades', id]);
  }

  async remove(unidad: Unidad): Promise<void> {
    if (!confirm(`¿Eliminar la unidad "${unidad.nombre}"?`)) return;
    try {
      await this.api.unidades.remove(unidad.id);
      await this.load();
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'No se pudo eliminar.');
    }
  }
}
