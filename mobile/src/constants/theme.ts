import { Platform, type TextStyle } from 'react-native';

export const colors = {
  navy: '#15233B',
  navyDeep: '#0C1628',
  navyTab: '#1A2744',
  navyMuted: '#2A3C5C',
  blue: '#0C4076',
  route: '#1B3A6B',
  red: '#C6363C',
  burgundy: '#8E1C32',
  live: '#E11D2E',
  white: '#FFFFFF',
  cream: '#F7F8FB',
  block: '#E8EAF1',
  blockAlt: '#DDE0EA',
  text: '#15233B',
  muted: '#8B93A7',
  line: '#D5DAE6',
  overlay: 'rgba(255,255,255,0.94)',
};

export type ColorSchemeName = 'light' | 'dark';

export function uiColors(scheme: ColorSchemeName) {
  if (scheme === 'dark') {
    return {
      bg: colors.navyDeep,
      surface: colors.navy,
      text: colors.cream,
      muted: 'rgba(247,248,251,0.62)',
      line: colors.navyMuted,
      accent: colors.burgundy,
      inverse: colors.navy,
    };
  }
  return {
    bg: colors.cream,
    surface: colors.white,
    text: colors.navy,
    muted: colors.muted,
    line: colors.line,
    accent: colors.burgundy,
    inverse: colors.cream,
  };
}

/** Legal SF stack: system fonts only — never vendor San Francisco files. */
export const systemFontStack =
  '-apple-system, BlinkMacSystemFont, "SF Pro Text", "SF Pro Display", "SF Pro", "Segoe UI", system-ui, sans-serif';

/** Undefined on native so iOS uses SF and Android uses Roboto. */
export const fontFamily: TextStyle['fontFamily'] =
  Platform.OS === 'web' ? systemFontStack : undefined;

function ui(fontWeight: NonNullable<TextStyle['fontWeight']>): TextStyle {
  return fontFamily ? { fontFamily, fontWeight } : { fontWeight };
}

export const fonts = {
  display: ui('700'),
  displaySemi: ui('600'),
  displayRegular: ui('400'),
  body: ui('400'),
  bodyMedium: ui('500'),
  bodySemi: ui('600'),
  /** Live HUD condensed sports face — timer, pace, and distance. */
  timer: {
    fontFamily: 'Oswald_600SemiBold',
  } as TextStyle,
};
