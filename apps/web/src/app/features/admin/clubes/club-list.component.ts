import { Component, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { ApiClient } from '@rigel/api-client';
import type { Club, ClubTipo } from '@rigel/shared-types';
import { CLUB_TIPOS } from '@rigel/shared-types';

@Component({
  selector: 'app-club-list',
  templateUrl: './club-list.component.html',
})
export class ClubListComponent {
  private readonly api = inject(ApiClient);
  private readonly router = inject(Router);

  readonly clubs = signal<Club[]>([]);
  readonly loading = signal(false);
  readonly error = signal<string | null>(null);

  readonly q = signal('');
  readonly tipo = signal<ClubTipo | ''>('');
  readonly tipos = CLUB_TIPOS;

  constructor() {
    void this.load();
  }

  async load(): Promise<void> {
    this.loading.set(true);
    this.error.set(null);
    try {
      const res = await this.api.clubes.list({
        perPage: 100,
        q: this.q() || undefined,
        tipo: this.tipo() || undefined,
      });
      this.clubs.set(res.data);
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al cargar los clubes.');
    } finally {
      this.loading.set(false);
    }
  }

  onSearch(event: Event): void {
    this.q.set((event.target as HTMLInputElement).value);
    void this.load();
  }

  onFilterTipo(event: Event): void {
    this.tipo.set((event.target as HTMLSelectElement).value as ClubTipo | '');
    void this.load();
  }

  create(): void {
    void this.router.navigate(['/admin/clubes/new']);
  }

  edit(id: string): void {
    void this.router.navigate(['/admin/clubes', id]);
  }

  async remove(club: Club): Promise<void> {
    if (!confirm(`¿Eliminar el club "${club.nombre}"?`)) return;
    try {
      await this.api.clubes.remove(club.id);
      await this.load();
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'No se pudo eliminar.');
    }
  }
}
