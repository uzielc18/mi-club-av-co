import { Component, inject, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { ApiClient } from '@rigel/api-client';
import type { Rol, UsuarioPayload } from '@rigel/shared-types';
import { ROLES, ROL_LABELS } from '@rigel/shared-types';

@Component({
  selector: 'app-usuario-form',
  imports: [ReactiveFormsModule, RouterLink],
  templateUrl: './usuario-form.component.html',
})
export class UsuarioFormComponent {
  private readonly api = inject(ApiClient);
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);

  private readonly editId = this.route.snapshot.paramMap.get('id');
  readonly isEdit = signal(!!this.editId);
  readonly saving = signal(false);
  readonly error = signal<string | null>(null);
  readonly roles = ROLES;

  readonly form = inject(FormBuilder).group({
    nombre: ['', [Validators.required]],
    apellido: ['', [Validators.required]],
    email: ['', [Validators.required, Validators.email]],
    password: ['', this.editId ? [] : [Validators.required, Validators.minLength(8)]],
    rol: ['PADRE', [Validators.required]],
    telefono: [''],
    activo: [true],
  });

  constructor() {
    if (this.editId) {
      void this.load(this.editId);
    }
  }

  rolLabel(rol: string): string {
    return ROL_LABELS[rol as Rol];
  }

  async load(id: string): Promise<void> {
    const res = await this.api.usuarios.get(id);
    this.form.patchValue({
      nombre: res.data.nombre,
      apellido: res.data.apellido,
      email: res.data.email,
      rol: res.data.rol,
      telefono: res.data.telefono ?? '',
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

    const payload: UsuarioPayload = {
      nombre: this.form.value.nombre ?? '',
      apellido: this.form.value.apellido ?? '',
      email: this.form.value.email ?? '',
      rol: this.form.value.rol as Rol,
      telefono: this.form.value.telefono || null,
      activo: this.form.value.activo ?? true,
    };
    if (this.form.value.password) {
      payload.password = this.form.value.password;
    }

    try {
      if (this.editId) {
        await this.api.usuarios.update(this.editId, payload);
      } else {
        await this.api.usuarios.create(payload);
      }
      await this.router.navigate(['/admin/usuarios']);
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al guardar.');
    } finally {
      this.saving.set(false);
    }
  }
}
