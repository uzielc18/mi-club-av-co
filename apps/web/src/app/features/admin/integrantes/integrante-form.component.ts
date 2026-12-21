import { Component, inject, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { ApiClient } from '@rigel/api-client';
import type { Genero, IntegrantePayload, Unidad } from '@rigel/shared-types';

@Component({
  selector: 'app-integrante-form',
  imports: [ReactiveFormsModule, RouterLink],
  templateUrl: './integrante-form.component.html',
})
export class IntegranteFormComponent {
  private readonly api = inject(ApiClient);
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);

  readonly isEdit = signal(false);
  readonly saving = signal(false);
  readonly error = signal<string | null>(null);
  readonly unidades = signal<Unidad[]>([]);

  readonly form = inject(FormBuilder).group({
    unidadId: ['', [Validators.required]],
    nombre: ['', [Validators.required]],
    apellido: ['', [Validators.required]],
    fechaNacimiento: ['', [Validators.required]],
    genero: ['M', [Validators.required]],
    activo: [true],
  });

  constructor() {
    void this.loadUnidades();
    const id = this.route.snapshot.paramMap.get('id');
    if (id) {
      this.isEdit.set(true);
      void this.load(id);
    }
  }

  async loadUnidades(): Promise<void> {
    const res = await this.api.unidades.list({ perPage: 200 });
    this.unidades.set(res.data);
  }

  async load(id: string): Promise<void> {
    const res = await this.api.integrantes.get(id);
    this.form.patchValue({
      unidadId: res.data.unidadId,
      nombre: res.data.nombre,
      apellido: res.data.apellido,
      fechaNacimiento: res.data.fechaNacimiento,
      genero: res.data.genero,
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

    const payload: IntegrantePayload = {
      unidadId: this.form.value.unidadId ?? '',
      nombre: this.form.value.nombre ?? '',
      apellido: this.form.value.apellido ?? '',
      fechaNacimiento: this.form.value.fechaNacimiento ?? '',
      genero: this.form.value.genero as Genero,
      activo: this.form.value.activo ?? true,
    };

    try {
      const id = this.route.snapshot.paramMap.get('id');
      if (id) {
        await this.api.integrantes.update(id, payload);
      } else {
        await this.api.integrantes.create(payload);
      }
      await this.router.navigate(['/admin/integrantes']);
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al guardar.');
    } finally {
      this.saving.set(false);
    }
  }
}
