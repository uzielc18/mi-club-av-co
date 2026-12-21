import { Component, inject, signal } from '@angular/core';
import { ApiClient } from '@rigel/api-client';
import { AuthService } from '../../core/auth/auth.service';

interface Stat {
  label: string;
  value: number;
  icon: string;
  color: string;
}

@Component({
  selector: 'app-dashboard',
  templateUrl: './dashboard.component.html',
})
export class DashboardComponent {
  private readonly api = inject(ApiClient);
  readonly nombre = inject(AuthService).nombreCompleto;

  readonly stats = signal<Stat[]>([]);

  constructor() {
    void this.load();
  }

  private async load(): Promise<void> {
    const [clubes, clases, unidades, integrantes] = await Promise.all([
      this.api.clubes.list({ perPage: 1 }),
      this.api.clases.list({ perPage: 1 }),
      this.api.unidades.list({ perPage: 1 }),
      this.api.integrantes.list({ perPage: 1 }),
    ]);

    this.stats.set([
      { label: 'Clubes', value: clubes.meta.total, icon: 'bi-flag', color: 'bg-blue-100 text-blue-600' },
      { label: 'Clases', value: clases.meta.total, icon: 'bi-mortarboard', color: 'bg-emerald-100 text-emerald-600' },
      { label: 'Unidades', value: unidades.meta.total, icon: 'bi-people', color: 'bg-amber-100 text-amber-600' },
      { label: 'Integrantes', value: integrantes.meta.total, icon: 'bi-person-badge', color: 'bg-rose-100 text-rose-600' },
    ]);
  }
}
