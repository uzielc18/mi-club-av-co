import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { ApiClient } from '@rigel/api-client';
import type { Clase, Club } from '@rigel/shared-types';

@Component({
  selector: 'app-clase-list',
  templateUrl: './clase-list.component.html',
})
export class ClaseListComponent {
  private readonly api = inject(ApiClient);
  private readonly router = inject(Router);

  readonly clases = signal<Clase[]>([]);
  readonly clubes = signal<Club[]>([]);
  readonly loading = signal(false);
  readonly error = signal<string | null>(null);

  readonly q = signal('');
  readonly clubId = signal('');

  constructor() {
    void this.loadClubes();
    void this.load();
  }

  async loadClubes(): Promise<void> {
    const res = await this.api.clubes.list({ perPage: 100 });
    this.clubes.set(res.data);
  }

  async load(): Promise<void> {
    this.loading.set(true);
    this.error.set(null);
    try {
      const res = await this.api.clases.list({
        perPage: 200,
        q: this.q() || undefined,
        clubId: this.clubId() || undefined,
      });
      this.clases.set(res.data);
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al cargar las clases.');
    } finally {
      this.loading.set(false);
    }
  }

  onSearch(event: Event): void {
    this.q.set((event.target as HTMLInputElement).value);
    void this.load();
  }

  onFilterClub(event: Event): void {
    this.clubId.set((event.target as HTMLSelectElement).value);
    void this.load();
  }

  create(): void {
    void this.router.navigate(['/admin/clases/new']);
  }

  edit(id: string): void {
    void this.router.navigate(['/admin/clases', id]);
  }

  async remove(clase: Clase): Promise<void> {
    if (!confirm(`¿Eliminar la clase "${clase.nombre}"?`)) return;
    try {
      await this.api.clases.remove(clase.id);
      await this.load();
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'No se pudo eliminar.');
    }
  }
}
