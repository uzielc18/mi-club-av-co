export type EspecialidadArea = 'AM' | 'HD' | 'EN' | 'AR' | 'AE';

export const ESPECIALIDAD_AREAS: readonly { value: EspecialidadArea; label: string }[] = [
  { value: 'AM', label: 'Artes y Manualidades' },
  { value: 'HD', label: 'Habilidades Domésticas' },
  { value: 'EN', label: 'Estudio de la Naturaleza' },
  { value: 'AR', label: 'Actividades Recreativas' },
  { value: 'AE', label: 'Actividades Espirituales' },
] as const;

export interface Especialidad {
  id: string;
  codigo: string;
  nombre: string;
  area: EspecialidadArea;
  areaLabel: string;
  claseId: string | null;
  claseNombre: string | null;
  requisitos: string | null;
  logotipo: string | null;
  logotipoUrl: string | null;
  activo: boolean;
  createdAt: string;
  updatedAt: string;
}
