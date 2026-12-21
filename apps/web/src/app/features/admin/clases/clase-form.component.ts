import { Component, inject, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { ApiClient } from '@rigel/api-client';
import type { ClasePayload, Club, Usuario } from '@rigel/shared-types';

@Component({
  selector: 'app-clase-form',
  imports: [ReactiveFormsModule, RouterLink],
  templateUrl: './clase-form.component.html',
})
export class ClaseFormComponent {
  private readonly api = inject(ApiClient);
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);

  readonly isEdit = signal(false);
  readonly saving = signal(false);
  readonly error = signal<string | null>(null);
  readonly clubs = signal<Club[]>([]);
  readonly instructores = signal<Usuario[]>([]);

  readonly form = inject(FormBuilder).group({
    clubId: ['', [Validators.required]],
    nombre: ['', [Validators.required]],
    edadMin: [10, [Validators.required, Validators.min(1)]],
    edadMax: [10, [Validators.required, Validators.min(1)]],
    instructorId: [''],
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
    const clubsRes = await this.api.clubes.list({ perPage: 100 });
    this.clubs.set(clubsRes.data);

    try {
      const usersRes = await this.api.usuarios.list({ rol: 'INSTRUCTOR', perPage: 100 });
      this.instructores.set(usersRes.data);
    } catch {
      // Sin permiso para listar usuarios (rol no ADMIN): el instructor queda vacío.
      this.instructores.set([]);
    }
  }

  async load(id: string): Promise<void> {
    const res = await this.api.clases.get(id);
    this.form.patchValue({
      clubId: res.data.clubId,
      nombre: res.data.nombre,
      edadMin: res.data.edadMin,
      edadMax: res.data.edadMax,
      instructorId: res.data.instructorId ?? '',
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

    const payload: ClasePayload = {
      clubId: this.form.value.clubId ?? '',
      nombre: this.form.value.nombre ?? '',
      edadMin: Number(this.form.value.edadMin),
      edadMax: Number(this.form.value.edadMax),
      instructorId: this.form.value.instructorId || null,
      activo: this.form.value.activo ?? true,
    };

    try {
      const id = this.route.snapshot.paramMap.get('id');
      if (id) {
        await this.api.clases.update(id, payload);
      } else {
        await this.api.clases.create(payload);
      }
      await this.router.navigate(['/admin/clases']);
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al guardar.');
    } finally {
      this.saving.set(false);
    }
  }
}
