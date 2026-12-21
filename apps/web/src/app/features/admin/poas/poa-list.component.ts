import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { ApiClient } from '@rigel/api-client';
import type { Poa, PoaEstado } from '@rigel/shared-types';

@Component({
  selector: 'app-poa-list',
  templateUrl: './poa-list.component.html',
})
export class PoaListComponent {
  private readonly api = inject(ApiClient);
  private readonly router = inject(Router);

  readonly poas = signal<Poa[]>([]);
  readonly loading = signal(false);
  readonly error = signal<string | null>(null);

  constructor() {
    void this.load();
  }

  async load(): Promise<void> {
    this.loading.set(true);
    this.error.set(null);
    try {
      const res = await this.api.poas.list({ perPage: 50 });
      this.poas.set(res.data);
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al cargar los POAs.');
    } finally {
      this.loading.set(false);
    }
  }

  estadoLabel(estado: PoaEstado): string {
    return { borrador: 'Borrador', enviado: 'Enviado', aprobado: 'Aprobado', rechazado: 'Rechazado' }[estado];
  }

  estadoColor(estado: PoaEstado): string {
    return {
      borrador: 'bg-slate-100 text-slate-600',
      enviado: 'bg-blue-100 text-blue-700',
      aprobado: 'bg-emerald-100 text-emerald-700',
      rechazado: 'bg-red-100 text-red-700',
    }[estado];
  }

  create(): void {
    void this.router.navigate(['/admin/poas/new']);
  }

  edit(id: string): void {
    void this.router.navigate(['/admin/poas', id]);
  }

  async remove(poa: Poa): Promise<void> {
    if (!confirm(`¿Eliminar el POA ${poa.anio}?`)) return;
    try {
      await this.api.poas.remove(poa.id);
      await this.load();
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'No se pudo eliminar.');
    }
  }
}
