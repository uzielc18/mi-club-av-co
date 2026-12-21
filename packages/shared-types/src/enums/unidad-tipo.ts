/** Tipo de unidad. H = hombres, M = mujeres, Mixta = mixta. */
export type UnidadTipo = 'H' | 'M' | 'Mixta';

export const UNIDAD_TIPOS: readonly UnidadTipo[] = ['H', 'M', 'Mixta'] as const;

export const UNIDAD_TIPO_LABELS: Record<UnidadTipo, string> = {
  H: 'Hombres',
  M: 'Mujeres',
  Mixta: 'Mixta',
};
