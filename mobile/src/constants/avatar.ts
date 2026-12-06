import { fontFamily } from '@/constants/theme';

export const ORGANIZER_CODES = ['BGD-K7R2', 'NX-8841', '40BM-Q9', 'SLAVIJA-18'];

export const DEMO_CODE = ORGANIZER_CODES[0];

export type AvatarStyle = {
  fontId: string;
  background: string;
  textColor: string;
};

export const AVATAR_FONTS: { id: string; label: string; family?: string }[] = [
  { id: 'athletic', label: 'Athletic', family: fontFamily },
  { id: 'bebas', label: 'Race', family: 'BebasNeue_400Regular' },
  { id: 'anton', label: 'Bold', family: 'Anton_400Regular' },
  { id: 'oswald', label: 'Track', family: 'Oswald_700Bold' },
  { id: 'clean', label: 'Clean', family: fontFamily },
  { id: 'mono', label: 'Mono', family: 'SpaceMono' },
];

export const AVATAR_COLORS: { id: string; background: string; textColor: string }[] = [
  { id: 'navy', background: '#15233B', textColor: '#FFFFFF' },
  { id: 'red', background: '#C6363C', textColor: '#FFFFFF' },
  { id: 'burgundy', background: '#8E1C32', textColor: '#FFFFFF' },
  { id: 'blue', background: '#0C4076', textColor: '#FFFFFF' },
  { id: 'gold', background: '#C9A227', textColor: '#15233B' },
  { id: 'cream', background: '#F4EFE4', textColor: '#15233B' },
  { id: 'white', background: '#FFFFFF', textColor: '#15233B' },
  { id: 'black', background: '#111111', textColor: '#FFFFFF' },
];

export const DEFAULT_AVATAR: AvatarStyle = {
  fontId: 'athletic',
  background: '#15233B',
  textColor: '#FFFFFF',
};

export function isValidOrganizerCode(value: string) {
  const normalized = value.trim().toUpperCase().replace(/\s+/g, '');
  return ORGANIZER_CODES.some((code) => code.replace(/\s+/g, '') === normalized);
}

export function avatarFontFamily(fontId: string) {
  return AVATAR_FONTS.find((font) => font.id === fontId)?.family ?? fontFamily;
}
