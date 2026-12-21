import { Component, inject, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { ApiClient } from '@rigel/api-client';
import type { Clase, UnidadPayload, UnidadTipo, Usuario } from '@rigel/shared-types';
import { UNIDAD_TIPOS } from '@rigel/shared-types';

@Component({
  selector: 'app-unidad-form',
  imports: [ReactiveFormsModule, RouterLink],
  templateUrl: './unidad-form.component.html',
})
export class UnidadFormComponent {
  private readonly api = inject(ApiClient);
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);

  readonly tipos = UNIDAD_TIPOS;
  readonly isEdit = signal(false);
  readonly saving = signal(false);
  readonly error = signal<string | null>(null);
  readonly clases = signal<Clase[]>([]);
  readonly consejeros = signal<Usuario[]>([]);

  readonly form = inject(FormBuilder).group({
    claseId: ['', [Validators.required]],
    nombre: ['', [Validators.required]],
    tipo: ['H', [Validators.required]],
    consejero1: ['', [Validators.required]],
    consejero2: ['', [Validators.required]],
    activo: [true],
  });

  constructor() {
    void this.loadOptions();
    const id = this.route.snapshot.paramMap.get('id');
    if (id) {
      this.isEdit.set(true);
      void this.load(id);
    }
  }

  async loadOptions(): Promise<void> {
    const clasesRes = await this.api.clases.list({ perPage: 200 });
    this.clases.set(clasesRes.data);

    try {
      const usersRes = await this.api.usuarios.list({ rol: 'CONSEJERO', perPage: 200 });
      this.consejeros.set(usersRes.data);
    } catch {
      this.consejeros.set([]);
    }
  }

  async load(id: string): Promise<void> {
    const res = await this.api.unidades.get(id);
    const [c1, c2] = res.data.consejeros;
    this.form.patchValue({
      claseId: res.data.claseId,
      nombre: res.data.nombre,
      tipo: res.data.tipo,
      consejero1: c1?.id ?? '',
      consejero2: c2?.id ?? '',
      activo: res.data.activo,
    });
  }

  async save(): Promise<void> {
    if (this.form.invalid) {
      this.form.markAllAsTouched();
      return;
    }

    this.saving.set(true);
    this.error.set(null);

    const payload: UnidadPayload = {
      claseId: this.form.value.claseId ?? '',
      nombre: this.form.value.nombre ?? '',
      tipo: this.form.value.tipo as UnidadTipo,
      consejeroIds: [this.form.value.consejero1!, this.form.value.consejero2!],
      activo: this.form.value.activo ?? true,
    };

    try {
      const id = this.route.snapshot.paramMap.get('id');
      if (id) {
        await this.api.unidades.update(id, payload);
      } else {
        await this.api.unidades.create(payload);
      }
      await this.router.navigate(['/admin/unidades']);
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al guardar.');
    } finally {
      this.saving.set(false);
    }
  }
}
