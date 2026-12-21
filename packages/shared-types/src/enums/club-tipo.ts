/** Tipo de club soportado por el sistema. */
export type ClubTipo = 'conquistadores' | 'aventureros';

export const CLUB_TIPOS: readonly ClubTipo[] = [
  'conquistadores',
  'aventureros',
] as const;

export const CLUB_TIPO_LABELS: Record<ClubTipo, string> = {
  conquistadores: 'Conquistadores',
  aventureros: 'Aventureros',
};
