import { Component, inject, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { ApiClient } from '@rigel/api-client';
import type { ClubPayload, ClubTipo } from '@rigel/shared-types';
import { CLUB_TIPOS } from '@rigel/shared-types';

@Component({
  selector: 'app-club-form',
  imports: [ReactiveFormsModule, RouterLink],
  templateUrl: './club-form.component.html',
})
export class ClubFormComponent {
  private readonly api = inject(ApiClient);
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);

  readonly tipos = CLUB_TIPOS;
  readonly isEdit = signal(false);
  readonly saving = signal(false);
  readonly error = signal<string | null>(null);

  readonly form = inject(FormBuilder).group({
    nombre: ['', [Validators.required]],
    tipo: ['conquistadores', [Validators.required]],
    activo: [true],
  });

  constructor() {
    const id = this.route.snapshot.paramMap.get('id');
    if (id) {
      this.isEdit.set(true);
      void this.load(id);
    }
  }

  async load(id: string): Promise<void> {
    const res = await this.api.clubes.get(id);
    this.form.patchValue({
      nombre: res.data.nombre,
      tipo: res.data.tipo,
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

    const payload: ClubPayload = {
      nombre: this.form.value.nombre ?? '',
      tipo: this.form.value.tipo as ClubTipo,
      activo: this.form.value.activo ?? true,
    };

    try {
      const id = this.route.snapshot.paramMap.get('id');
      if (id) {
        await this.api.clubes.update(id, payload);
      } else {
        await this.api.clubes.create(payload);
      }
      await this.router.navigate(['/admin/clubes']);
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al guardar.');
    } finally {
      this.saving.set(false);
    }
  }
}
