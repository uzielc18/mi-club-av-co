import { Component, computed, inject, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { ApiClient, ApiClientError } from '@rigel/api-client';
import type { Clase, Especialidad, Poa, PoaActividad, PoaActividadDetalle, ResponsableSesion } from '@rigel/shared-types';
import { ESPECIALIDAD_AREAS } from '@rigel/shared-types';
import { asignacionesPorActividad, nombresUsuarios, type DomingoAsignacion } from './poa-sesiones';

@Component({
  selector: 'app-mis-regulares',
  imports: [ReactiveFormsModule],
  templateUrl: './mis-regulares.component.html',
})
export class MisRegularesComponent {
  private readonly api = inject(ApiClient);

  readonly clases = signal<Clase[]>([]);
  readonly poas = signal<Poa[]>([]);
  readonly poa = signal<Poa | null>(null);
  readonly especialidades = signal<Especialidad[]>([]);
  readonly areas = ESPECIALIDAD_AREAS;
  readonly selectedClaseId = signal('');
  readonly selectedPoaId = signal('');
  readonly loading = signal(false);
  readonly error = signal<string | null>(null);

  readonly regularActivities = computed(() =>
    (this.poa()?.actividades ?? []).filter((a) => a.tipo === 'regular'),
  );

  /** Mapa domingo → especialidad asignada (para la clase seleccionada). */
  readonly asignaciones = computed(() => {
    const p = this.poa();
    if (!p) return new Map<string, DomingoAsignacion>();
    const detalles = p.actividades.flatMap((a) => a.detalles);
    return asignacionesPorActividad(p.actividades, detalles, this.selectedClaseId());
  });

  // Modal de edición
  readonly showModal = signal(false);
  readonly editingActividad = signal<PoaActividad | null>(null);
  readonly saving = signal(false);
  readonly form = inject(FormBuilder).group({
    especialidadId: ['', [Validators.required]],
    numSesiones: [2, [Validators.required, Validators.min(1)]],
    responsableClave: ['instructor' as ResponsableSesion, [Validators.required]],
  });

  constructor() {
    void this.init();
  }

  async init(): Promise<void> {
    this.loading.set(true);
    this.error.set(null);
    try {
      const [clasesRes, poasRes, espRes] = await Promise.all([
        this.api.clases.mine(),
        this.api.poas.list({ perPage: 50 }),
        this.api.especialidades.list({ perPage: 500 }),
      ]);
      this.clases.set(clasesRes.data);
      this.poas.set(poasRes.data);
      this.especialidades.set(espRes.data);

      if (clasesRes.data.length > 0) {
        this.selectedClaseId.set(clasesRes.data[0].id);
      }
      if (poasRes.data.length > 0) {
        this.selectedPoaId.set(poasRes.data[0].id);
        await this.loadPoa(poasRes.data[0].id);
      }
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al cargar.');
    } finally {
      this.loading.set(false);
    }
  }

  async loadPoa(poaId: string): Promise<void> {
    if (!poaId) return;
    this.selectedPoaId.set(poaId);
    const res = await this.api.poas.get(poaId);
    this.poa.set(res.data);
  }

  onClaseChange(event: Event): void {
    this.selectedClaseId.set((event.target as HTMLSelectElement).value);
  }

  onPoaChange(event: Event): void {
    void this.loadPoa((event.target as HTMLSelectElement).value);
  }

  detalleDe(actividad: PoaActividad): PoaActividadDetalle | undefined {
    return actividad.detalles.find((d) => d.claseId === this.selectedClaseId());
  }

  asignacionDe(actividad: PoaActividad): DomingoAsignacion | undefined {
    return this.asignaciones().get(actividad.id);
  }

  responsableLabel(clave: string): string {
    return clave === 'consejeros' ? 'Consejeros' : 'Instructor';
  }

  responsablesTexto(detalle: PoaActividadDetalle): string {
    if (detalle.responsables?.length) return nombresUsuarios(detalle.responsables);
    return this.responsableLabel(detalle.responsableClave);
  }

  especialidadesDe(area: string): Especialidad[] {
    return this.especialidades().filter((e) => e.area === area);
  }

  openEdit(actividad: PoaActividad): void {
    const detalle = this.detalleDe(actividad);
    this.editingActividad.set(actividad);
    this.form.patchValue({
      especialidadId: detalle?.especialidadId ?? '',
      numSesiones: detalle?.numSesiones ?? 2,
      responsableClave: detalle?.responsableClave ?? 'instructor',
    });
    this.showModal.set(true);
  }

  closeModal(): void {
    this.showModal.set(false);
  }

  async save(): Promise<void> {
    const actividad = this.editingActividad();
    if (!actividad || this.form.invalid) return;

    this.saving.set(true);
    this.error.set(null);
    try {
      await this.api.poas.saveDetalle(actividad.id, {
        claseId: this.selectedClaseId(),
        especialidadId: this.form.value.especialidadId ?? '',
        numSesiones: Number(this.form.value.numSesiones) || 1,
        responsableClave: (this.form.value.responsableClave as ResponsableSesion) ?? 'instructor',
      });
      this.showModal.set(false);
      await this.loadPoa(this.selectedPoaId());
    } catch (e) {
      const msg = e instanceof ApiClientError
        ? (e.fieldError('numSesiones') ?? e.fieldError('actividadId') ?? e.message)
        : (e instanceof Error ? e.message : 'Error al guardar.');
      this.error.set(msg);
    } finally {
      this.saving.set(false);
    }
  }

  async remove(actividad: PoaActividad): Promise<void> {
    if (!confirm('¿Quitar la especialidad de esta actividad?')) return;
    try {
      await this.api.poas.removeDetalle(actividad.id, this.selectedClaseId());
      await this.loadPoa(this.selectedPoaId());
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'No se pudo quitar.');
    }
  }
}
