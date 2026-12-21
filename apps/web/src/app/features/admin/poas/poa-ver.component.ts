import { Component, computed, inject, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { ApiClient } from '@rigel/api-client';
import type { Mes, Poa, PoaActividad, PoaActividadPayload, PoaActividadTipo } from '@rigel/shared-types';
import { MESES } from '@rigel/shared-types';
import { asignacionesTodasClases, nombresUsuarios, type AsignacionConClase } from './poa-sesiones';

const RESPONSABLE_CLAVES = [
  { value: 'instructor', label: 'Instructor' },
  { value: 'directiva', label: 'Directiva' },
  { value: 'consejeros', label: 'Consejeros' },
  { value: 'ministerio_infantil', label: 'Ministerio Infantil' },
  { value: 'padres', label: 'Padres' },
  { value: 'general', label: 'General' },
];

@Component({
  selector: 'app-poa-ver',
  imports: [ReactiveFormsModule],
  templateUrl: './poa-ver.component.html',
})
export class PoaVerComponent {
  private readonly api = inject(ApiClient);
  private readonly route = inject(ActivatedRoute);
  private readonly router = inject(Router);

  private readonly poaId = this.route.snapshot.paramMap.get('id');

  readonly poa = signal<Poa | null>(null);
  readonly loading = signal(false);
  readonly error = signal<string | null>(null);
  readonly q = signal('');
  readonly filtroMes = signal('');

  readonly mes = MESES;
  readonly responsableClaves = RESPONSABLE_CLAVES;

  readonly actividades = computed(() => {
    const p = this.poa();
    if (!p) return [];
    let list = [...p.actividades];
    list.sort((a, b) => {
      const ma = MESES.indexOf(a.mes);
      const mb = MESES.indexOf(b.mes);
      if (ma !== mb) return ma - mb;
      return a.diaInicio - b.diaInicio;
    });
    const q = this.q().toLowerCase();
    if (q) {
      list = list.filter((a) => a.nombre.toLowerCase().includes(q) || (a.responsableClave ?? '').includes(q));
    }
    if (this.filtroMes()) {
      list = list.filter((a) => a.mes === this.filtroMes());
    }
    return list;
  });

  /** Mapa actividad regular → especialidades asignadas por clase. */
  readonly asignaciones = computed(() => {
    const p = this.poa();
    if (!p) return new Map<string, AsignacionConClase[]>();
    const detalles = p.actividades.flatMap((a) => a.detalles);
    return asignacionesTodasClases(p.actividades, detalles);
  });

  asignacionesDe(a: PoaActividad): AsignacionConClase[] {
    return this.asignaciones().get(a.id) ?? [];
  }

  responsableLabel(clave: string): string {
    return clave === 'consejeros' ? 'Consejeros' : 'Instructor';
  }

  responsablesTexto(asg: AsignacionConClase): string {
    if (asg.responsables?.length) return nombresUsuarios(asg.responsables);
    return this.responsableLabel(asg.responsableClave);
  }

  readonly showModal = signal(false);
  readonly editingActividadId = signal<string | null>(null);
  readonly saving = signal(false);
  readonly mesSeleccionado = signal<Mes>('enero');

  readonly diasSemana = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

  readonly actividadForm = inject(FormBuilder).group({
    tipo: ['general', [Validators.required]],
    mes: ['enero', [Validators.required]],
    diaInicio: [1, [Validators.required, Validators.min(1), Validators.max(31)]],
    diaFin: [null as number | null],
    nombre: ['', [Validators.required]],
    responsableClave: [''],
    detalle: [''],
    presupuestoEstimado: [0],
  });

  /** Calendario del mes seleccionado: semanas de 7 celdas (número o null). */
  readonly calendario = computed(() => {
    const anio = this.poa()?.anio;
    if (!anio) return [];
    const mesNum = MESES.indexOf(this.mesSeleccionado()) + 1;
    const totalDias = new Date(anio, mesNum, 0).getDate();
    const offset = (new Date(anio, mesNum - 1, 1).getDay() + 6) % 7;

    const celdas: (number | null)[] = [];
    for (let i = 0; i < offset; i++) celdas.push(null);
    for (let d = 1; d <= totalDias; d++) celdas.push(d);
    while (celdas.length % 7 !== 0) celdas.push(null);

    const semanas: (number | null)[][] = [];
    for (let i = 0; i < celdas.length; i += 7) semanas.push(celdas.slice(i, i + 7));
    return semanas;
  });

  constructor() {
    if (this.poaId) void this.load(this.poaId);
  }

  async load(id: string): Promise<void> {
    this.loading.set(true);
    this.error.set(null);
    try {
      const res = await this.api.poas.get(id);
      this.poa.set(res.data);
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al cargar el POA.');
    } finally {
      this.loading.set(false);
    }
  }

  mesLabel(m: Mes): string {
    return m.charAt(0).toUpperCase() + m.slice(1);
  }

  responsableClaveLabel(clave: string | null): string {
    return RESPONSABLE_CLAVES.find((r) => r.value === clave)?.label ?? '—';
  }

  /** Día de la semana (español) de una fecha compuesta por año del POA + mes + día. */
  diaSemanaDe(mes: string | null | undefined, dia: number | null | undefined): string {
    if (!dia || !mes) return '';
    const anio = this.poa()?.anio;
    if (!anio) return '';
    const mesNum = MESES.indexOf(mes as Mes) + 1;
    const dias = ['domingo', 'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado'];
    return dias[new Date(anio, mesNum - 1, dia).getDay()];
  }

  get diaSemanaInicio(): string {
    return this.diaSemanaDe(this.actividadForm.value.mes, this.actividadForm.value.diaInicio);
  }

  get diaSemanaFin(): string {
    return this.diaSemanaDe(this.actividadForm.value.mes, this.actividadForm.value.diaFin);
  }

  esFinde(dia: string): boolean {
    return dia === 'sábado' || dia === 'domingo';
  }

  onMesChange(event: Event): void {
    const mes = (event.target as HTMLSelectElement).value as Mes;
    this.mesSeleccionado.set(mes);
    this.actividadForm.patchValue({ mes });
  }

  seleccionarDia(dia: number): void {
    const inicio = this.actividadForm.value.diaInicio;
    const fin = this.actividadForm.value.diaFin;

    if (inicio == null || fin != null) {
      // nueva selección
      this.actividadForm.patchValue({ diaInicio: dia, diaFin: null });
    } else if (dia > inicio) {
      this.actividadForm.patchValue({ diaFin: dia });
    } else if (dia < inicio) {
      this.actividadForm.patchValue({ diaInicio: dia, diaFin: null });
    }
    // si dia === inicio → queda de un solo día (sin fin)
  }

  esInicio(dia: number): boolean {
    return this.actividadForm.value.diaInicio === dia;
  }

  esFin(dia: number): boolean {
    return this.actividadForm.value.diaFin === dia;
  }

  esRango(dia: number): boolean {
    const inicio = this.actividadForm.value.diaInicio;
    const fin = this.actividadForm.value.diaFin;
    return inicio != null && fin != null && dia > inicio && dia < fin;
  }

  esColumnaFinde(col: number): boolean {
    return col === 5 || col === 6; // S = 5, D = 6
  }

  claseDia(dia: number, col: number): string {
    if (this.esInicio(dia) || this.esFin(dia)) return 'bg-brand-600 text-white';
    if (this.esRango(dia)) return 'bg-brand-100 text-brand-700';
    if (this.esColumnaFinde(col)) return 'bg-emerald-50 text-emerald-700';
    return 'text-slate-700 hover:bg-brand-50';
  }

  editarCabecera(): void {
    void this.router.navigate(['/admin/poas', this.poaId, 'editar']);
  }

  onSearch(event: Event): void {
    this.q.set((event.target as HTMLInputElement).value);
  }

  onFilterMes(event: Event): void {
    this.filtroMes.set((event.target as HTMLSelectElement).value);
  }

  openNueva(): void {
    this.editingActividadId.set(null);
    this.mesSeleccionado.set('enero');
    this.actividadForm.reset({ tipo: 'general', mes: 'enero', diaInicio: 1, diaFin: null, nombre: '', responsableClave: '', detalle: '', presupuestoEstimado: 0 });
    this.showModal.set(true);
  }

  openEditar(a: PoaActividad): void {
    this.editingActividadId.set(a.id);
    this.mesSeleccionado.set(a.mes);
    this.actividadForm.patchValue({
      tipo: a.tipo,
      mes: a.mes,
      diaInicio: a.diaInicio,
      diaFin: a.diaFin,
      nombre: a.nombre,
      responsableClave: a.responsableClave ?? '',
      detalle: a.detalle ?? '',
      presupuestoEstimado: a.presupuestoEstimado,
    });
    this.showModal.set(true);
  }

  closeModal(): void {
    this.showModal.set(false);
  }

  async saveActividad(): Promise<void> {
    if (this.actividadForm.invalid) {
      this.actividadForm.markAllAsTouched();
      return;
    }

    this.saving.set(true);
    this.error.set(null);

    const payload: PoaActividadPayload = {
      tipo: this.actividadForm.value.tipo as PoaActividadTipo,
      mes: this.actividadForm.value.mes as Mes,
      diaInicio: Number(this.actividadForm.value.diaInicio),
      diaFin: this.actividadForm.value.diaFin ? Number(this.actividadForm.value.diaFin) : null,
      nombre: this.actividadForm.value.nombre ?? '',
      responsableClave: this.actividadForm.value.responsableClave || null,
      detalle: this.actividadForm.value.detalle || null,
      presupuestoEstimado: Number(this.actividadForm.value.presupuestoEstimado) || 0,
    };

    try {
      const editing = this.editingActividadId();
      if (editing) {
        await this.api.poas.updateActividad(editing, payload);
      } else {
        await this.api.poas.createActividad(this.poaId!, payload);
      }
      this.showModal.set(false);
      await this.load(this.poaId!);
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'Error al guardar la actividad.');
    } finally {
      this.saving.set(false);
    }
  }

  async removeActividad(a: PoaActividad): Promise<void> {
    if (!confirm(`¿Eliminar la actividad "${a.nombre}"?`)) return;
    try {
      await this.api.poas.removeActividad(a.id);
      await this.load(this.poaId!);
    } catch (e) {
      this.error.set(e instanceof Error ? e.message : 'No se pudo eliminar.');
    }
  }
}
