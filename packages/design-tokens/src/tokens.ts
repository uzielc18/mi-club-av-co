/**
 * Design tokens de Club Rigel.
 *
 * Colores oficiales del club:
 *  - primary  (#C8102E): rojo  → sidebar y navegación
 *  - secondary (#003DA5): azul  → botones y enlaces
 *  - accent   (#FFD100): amarillo → badges y alertas
 *
 * Accesibilidad radical: tipografía base 18px y botones de 60px de alto.
 */

export const colors = {
  primary: '#C8102E',
  primaryContrast: '#FFFFFF',
  secondary: '#003DA5',
  secondaryContrast: '#FFFFFF',
  accent: '#FFD100',
  accentContrast: '#1A1A1A',

  background: '#FFFFFF',
  surface: '#F5F5F5',
  text: '#1A1A1A',
  textMuted: '#6B7280',
  border: '#D1D5DB',

  success: '#16A34A',
  danger: '#DC2626',
  warning: '#D97706',
  info: '#003DA5',
} as const;

export const typography = {
  fontFamily: "'Inter', system-ui, -apple-system, sans-serif",
  fontSizeBase: '18px',
  fontSizeSm: '14px',
  fontSizeLg: '22px',
  fontSizeXl: '28px',
  fontWeightNormal: '400',
  fontWeightMedium: '500',
  fontWeightBold: '700',
  /** Accesibilidad radical: botones de 60px. */
  buttonHeight: '60px',
  buttonHeightSm: '48px',
} as const;

export const spacing = {
  xs: '4px',
  sm: '8px',
  md: '16px',
  lg: '24px',
  xl: '32px',
  xxl: '48px',
} as const;

export const radius = {
  sm: '4px',
  md: '8px',
  lg: '12px',
  round: '9999px',
} as const;

export const tokens = { colors, typography, spacing, radius } as const;

export type Tokens = typeof tokens;
export type ColorToken = keyof typeof colors;
