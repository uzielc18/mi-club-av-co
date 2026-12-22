import { Component, computed, inject, signal } from '@angular/core';
import { ApiClient } from '@rigel/api-client';
import type { Clase, Especialidad } from '@rigel/shared-types';
import { ESPECIALIDAD_AREAS } from '@rigel/shared-types';
import { AuthService } from '../../../core/auth/auth.service';
import { convertirASvg } from './imagen-to-svg';

@Component({
  selector: 'app-especialidad-list',
  templateUrl: './especialidad-list.component.html',
})
export class EspecialidadListComponent {
  private readonly api = inject(ApiClient);
  private readonly auth = inject(AuthService);

  readonly puedeSubir = computed(() => {
    const rol = this.auth.currentRol();
    return rol === 'ADMIN' || rol === 'DIRECTOR';
  });

  readonly especialidades = signal<Especialidad[]>([]);
  readonly clases = signal<Clase[]>([]);
  readonly loading = signal(false);
  readonly saving = signal(false);
  readonly error = signal<string | null>(null);
  readonly q = signal('');
  readonly area = signal('');
  readonly areas = ESPECIALIDAD_AREAS;
  readonly detalle = signal<Especialidad | null>(null);
  readonly editRequisitos = signal('');
  readonly editClaseId = signal('');

  constructor() {
    void this.load();
    void this.loadClases();
  }

  async loadClases(): Promise<void> {
    try {
      const res = await this.api.clases.list({ perPage: 200 });
      this.clases.set(res.data);
    } catch {
      /* sin clases no se puede asignar, se ignora */
    }
  }

  async load(): Promise<void> {
    this.loading.set(true);
    this.error.set(null);
    try {
      const res = await this.api.especialidades.list({
        perPage: 500,
        q: this.q() || undefined,
        area: this.area() || undefined,
      });
      this.especialidades.set(res.data);
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al cargar las especialidades.');
    } finally {
      this.loading.set(false);
    }
  }

  onSearch(event: Event): void {
    this.q.set((event.target as HTMLInputElement).value);
    void this.load();
  }

  onArea(event: Event): void {
    this.area.set((event.target as HTMLSelectElement).value);
    void this.load();
  }

  verDetalle(esp: Especialidad): void {
    this.detalle.set(esp);
    this.editRequisitos.set(esp.requisitos ?? '');
    this.editClaseId.set(esp.claseId ?? '');
  }

  async guardar(esp: Especialidad): Promise<void> {
    this.saving.set(true);
    this.error.set(null);
    try {
      const res = await this.api.especialidades.update(esp.id, {
        requisitos: this.editRequisitos(),
        claseId: this.editClaseId() || null,
      });
      this.especialidades.update((list) => list.map((e) => (e.id === esp.id ? res.data : e)));
      this.detalle.set(res.data);
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al guardar la especialidad.');
    } finally {
      this.saving.set(false);
    }
  }

  onClaseChange(event: Event): void {
    this.editClaseId.set((event.target as HTMLSelectElement).value);
  }

  onRequisitosInput(event: Event): void {
    this.editRequisitos.set((event.target as HTMLTextAreaElement).value);
  }

  async onUpload(event: Event, esp: Especialidad): Promise<void> {
    const file = (event.target as HTMLInputElement).files?.[0];
    if (!file) return;

    this.error.set(null);
    try {
      // Convierte JPG/PNG a SVG vectorizado antes de subir.
      const svg = await convertirASvg(file);
      const res = await this.api.especialidades.uploadLogotipo(esp.id, svg);
      this.especialidades.update((list) => list.map((e) => (e.id === esp.id ? res.data : e)));
      if (this.detalle()?.id === esp.id) {
        this.detalle.set(res.data);
      }
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al subir el logotipo.');
    }
  }

  cerrarDetalle(): void {
    this.detalle.set(null);
  }
}
