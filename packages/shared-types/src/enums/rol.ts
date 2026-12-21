/** Rol de un usuario dentro de Club Rigel. */
export type Rol = 'ADMIN' | 'DIRECTOR' | 'INSTRUCTOR' | 'CONSEJERO' | 'PADRE';

export const ROLES: readonly Rol[] = [
  'ADMIN',
  'DIRECTOR',
  'INSTRUCTOR',
  'CONSEJERO',
  'PADRE',
] as const;

export const ROL_LABELS: Record<Rol, string> = {
  ADMIN: 'Admin general',
  DIRECTOR: 'Directiva',
  INSTRUCTOR: 'Instructor',
  CONSEJERO: 'Consejero',
  PADRE: 'Padre / Tutor',
};
