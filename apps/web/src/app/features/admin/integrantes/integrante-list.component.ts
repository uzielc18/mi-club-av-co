import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { ApiClient } from '@rigel/api-client';
import type { Clase, Integrante } from '@rigel/shared-types';

@Component({
  selector: 'app-integrante-list',
  templateUrl: './integrante-list.component.html',
})
export class IntegranteListComponent {
  private readonly api = inject(ApiClient);
  private readonly router = inject(Router);

  readonly integrantes = signal<Integrante[]>([]);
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
      const res = await this.api.integrantes.list({
        perPage: 200,
        q: this.q() || undefined,
        claseId: this.claseId() || undefined,
      });
      this.integrantes.set(res.data);
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al cargar los integrantes.');
    } finally {
      this.loading.set(false);
    }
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
    void this.router.navigate(['/admin/integrantes/new']);
  }

  edit(id: string): void {
    void this.router.navigate(['/admin/integrantes', id]);
  }

  async remove(integrante: Integrante): Promise<void> {
    if (!confirm(`¿Desactivar a ${integrante.nombre} ${integrante.apellido}?`)) return;
    try {
      await this.api.integrantes.remove(integrante.id);
      await this.load();
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'No se pudo desactivar.');
    }
  }
}
