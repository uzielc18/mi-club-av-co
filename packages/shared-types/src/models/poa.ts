import type { Usuario } from './usuario';

export type Mes =
  | 'enero' | 'febrero' | 'marzo' | 'abril' | 'mayo' | 'junio'
  | 'julio' | 'agosto' | 'septiembre' | 'octubre' | 'noviembre' | 'diciembre';

export const MESES: readonly Mes[] = [
  'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
  'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
] as const;

export type PoaEstado = 'borrador' | 'enviado' | 'aprobado' | 'rechazado';

export const POA_ESTADOS: readonly PoaEstado[] = ['borrador', 'enviado', 'aprobado', 'rechazado'] as const;

export type CargoDirectiva = 'directora' | 'asociada' | 'secretaria' | 'tesorera';

export const CARGOS_DIRECTIVA: readonly CargoDirectiva[] = ['directora', 'asociada', 'secretaria', 'tesorera'] as const;

export interface PoaDirectivaItem {
  cargo: CargoDirectiva;
  usuario: Usuario;
}

export type PoaActividadTipo = 'general' | 'regular';

export type ResponsableSesion = 'instructor' | 'consejeros';

export interface PoaActividadDetalle {
  id: string;
  actividadId: string;
  claseId: string;
  claseNombre: string | null;
  especialidadId: string;
  especialidad: string | null;
  especialidadCodigo: string | null;
  numSesiones: number;
  responsableClave: ResponsableSesion;
  responsables: Usuario[];
  createdAt: string;
  updatedAt: string;
}

export interface PoaActividad {
  id: string;
  poaId: string;
  tipo: PoaActividadTipo;
  mes: Mes;
  diaInicio: number;
  diaFin: number | null;
  fechaInicio: string | null;
  fechaFin: string | null;
  diaSemana: string | null;
  nombre: string;
  responsableClave: string | null;
  detalle: string | null;
  presupuestoEstimado: number;
  responsables: Usuario[];
  detalles: PoaActividadDetalle[];
  createdAt: string;
  updatedAt: string;
}

export interface Poa {
  id: string;
  clubId: string;
  anio: number;
  objetivo: string | null;
  metaParticipantes: number;
  metaMiembros: number;
  metaEstudiantesBiblia: number;
  metaBautismos: number;
  estado: PoaEstado;
  actividadesCount: number;
  directiva: PoaDirectivaItem[];
  actividades: PoaActividad[];
  createdAt: string;
  updatedAt: string;
}

export interface PoaDirectivaPayload {
  cargo: CargoDirectiva;
  usuarioId: string;
}

export interface PoaPayload {
  clubId?: string;
  anio?: number;
  objetivo?: string | null;
  metaParticipantes?: number;
  metaMiembros?: number;
  metaEstudiantesBiblia?: number;
  metaBautismos?: number;
  estado?: PoaEstado;
  directiva?: PoaDirectivaPayload[];
}

export interface PoaActividadPayload {
  mes?: Mes;
  tipo?: PoaActividadTipo;
  diaInicio?: number;
  diaFin?: number | null;
  nombre?: string;
  responsableClave?: string | null;
  responsableIds?: string[];
  detalle?: string | null;
  presupuestoEstimado?: number;
}

export interface PoaActividadDetallePayload {
  claseId: string;
  especialidadId: string;
  numSesiones: number;
  responsableClave?: ResponsableSesion;
}
