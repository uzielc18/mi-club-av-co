import type { Rol } from '@rigel/shared-types';

export interface MenuItem {
  label: string;
  route: string;
  icon: string;
  roles: Rol[];
}

/** Menú lateral del layout, filtrado por rol. */
export const MENU_ITEMS: MenuItem[] = [
  { label: 'Inicio', route: '/', icon: 'bi-house', roles: ['ADMIN', 'INSTRUCTOR', 'CONSEJERO', 'PADRE'] },
  { label: 'Clubes', route: '/admin/clubes', icon: 'bi-flag', roles: ['ADMIN', 'INSTRUCTOR', 'CONSEJERO', 'PADRE'] },
  { label: 'Clases', route: '/admin/clases', icon: 'bi-mortarboard', roles: ['ADMIN', 'INSTRUCTOR', 'CONSEJERO'] },
  { label: 'Unidades', route: '/admin/unidades', icon: 'bi-people', roles: ['ADMIN', 'INSTRUCTOR', 'CONSEJERO'] },
  { label: 'Integrantes', route: '/admin/integrantes', icon: 'bi-person-badge', roles: ['ADMIN', 'INSTRUCTOR', 'CONSEJERO'] },
  { label: 'Usuarios', route: '/admin/usuarios', icon: 'bi-person-gear', roles: ['ADMIN'] },
  { label: 'POA', route: '/admin/poas', icon: 'bi-calendar3', roles: ['ADMIN', 'DIRECTOR'] },
  { label: 'Mis regulares', route: '/mis-regulares', icon: 'bi-calendar-check', roles: ['ADMIN', 'DIRECTOR', 'INSTRUCTOR', 'CONSEJERO'] },
  { label: 'Especialidades', route: '/especialidades', icon: 'bi-patch-check', roles: ['ADMIN', 'DIRECTOR', 'INSTRUCTOR', 'CONSEJERO'] },
];
