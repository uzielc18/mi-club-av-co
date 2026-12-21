import { Component, inject, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { ApiClient } from '@rigel/api-client';
import type { CargoDirectiva, Poa, PoaPayload, Usuario } from '@rigel/shared-types';
import { CARGOS_DIRECTIVA } from '@rigel/shared-types';

const CARGO_LABELS: Record<CargoDirectiva, string> = {
  directora: 'Directora',
  asociada: 'Asociada',
  secretaria: 'Secretaria',
  tesorera: 'Tesorera',
};

@Component({
  selector: 'app-poa-form',
  imports: [ReactiveFormsModule, RouterLink],
  templateUrl: './poa-form.component.html',
})
export class PoaFormComponent {
  private readonly api = inject(ApiClient);
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);

  private readonly editId = this.route.snapshot.paramMap.get('id');

  readonly isEdit = signal(!!this.editId);
  readonly saving = signal(false);
  readonly error = signal<string | null>(null);
  readonly usuarios = signal<Usuario[]>([]);
  readonly cargos = CARGOS_DIRECTIVA;
  readonly cargoLabels = CARGO_LABELS;

  readonly directiva = signal<Record<CargoDirectiva, string[]>>({
    directora: [], asociada: [], secretaria: [], tesorera: [],
  });
  readonly seleccionDirectiva = signal<Record<CargoDirectiva, string>>({
    directora: '', asociada: '', secretaria: '', tesorera: '',
  });

  readonly form = inject(FormBuilder).group({
    anio: [new Date().getFullYear(), [Validators.required, Validators.min(2000)]],
    objetivo: [''],
    metaParticipantes: [0],
    metaMiembros: [0],
    metaEstudiantesBiblia: [0],
    metaBautismos: [0],
  });

  constructor() {
    void this.loadUsuarios();
    if (this.editId) {
      void this.load(this.editId);
    }
  }

  async loadUsuarios(): Promise<void> {
    try {
      const res = await this.api.usuarios.list({ perPage: 500 });
      this.usuarios.set(res.data);
    } catch {
      this.usuarios.set([]);
    }
  }

  async load(id: string): Promise<void> {
    try {
      const res = await this.api.poas.get(id);
      const poa: Poa = res.data;
      this.form.patchValue({
        anio: poa.anio,
        objetivo: poa.objetivo ?? '',
        metaParticipantes: poa.metaParticipantes,
        metaMiembros: poa.metaMiembros,
        metaEstudiantesBiblia: poa.metaEstudiantesBiblia,
        metaBautismos: poa.metaBautismos,
      });
      const dir: Record<CargoDirectiva, string[]> = { directora: [], asociada: [], secretaria: [], tesorera: [] };
      for (const d of poa.directiva) {
        dir[d.cargo].push(d.usuario.id);
      }
      this.directiva.set(dir);
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al cargar el POA.');
    }
  }

  usuarioNombre(id: string): string {
    const u = this.usuarios().find((x) => x.id === id);
    return u ? `${u.nombre} ${u.apellido}` : id;
  }

  onSelectDirectiva(cargo: CargoDirectiva, event: Event): void {
    this.seleccionDirectiva.update((s) => ({ ...s, [cargo]: (event.target as HTMLSelectElement).value }));
  }

  addDirectiva(cargo: CargoDirectiva): void {
    const id = this.seleccionDirectiva()[cargo];
    if (!id) return;
    this.directiva.update((d) => (d[cargo].includes(id) ? d : { ...d, [cargo]: [...d[cargo], id] }));
    this.seleccionDirectiva.update((s) => ({ ...s, [cargo]: '' }));
  }

  removeDirectiva(cargo: CargoDirectiva, id: string): void {
    this.directiva.update((d) => ({ ...d, [cargo]: d[cargo].filter((x) => x !== id) }));
  }

  async save(): Promise<void> {
    if (this.form.invalid) {
      this.form.markAllAsTouched();
      return;
    }

    this.saving.set(true);
    this.error.set(null);

    const directivaPayload = this.cargos.flatMap((cargo) =>
      this.directiva()[cargo].map((usuarioId) => ({ cargo, usuarioId })),
    );

    const payload: PoaPayload = {
      anio: Number(this.form.value.anio),
      objetivo: this.form.value.objetivo || null,
      metaParticipantes: Number(this.form.value.metaParticipantes) || 0,
      metaMiembros: Number(this.form.value.metaMiembros) || 0,
      metaEstudiantesBiblia: Number(this.form.value.metaEstudiantesBiblia) || 0,
      metaBautismos: Number(this.form.value.metaBautismos) || 0,
      directiva: directivaPayload,
    };

    try {
      if (this.editId) {
        await this.api.poas.update(this.editId, payload);
        await this.router.navigate(['/admin/poas', this.editId]);
      } else {
        const res = await this.api.poas.create(payload);
        await this.router.navigate(['/admin/poas', res.data.id]);
      }
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al guardar el POA.');
    } finally {
      this.saving.set(false);
    }
  }
}
