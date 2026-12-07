import { colors } from '@/constants/theme';

/** Standard OSM raster. Dark mode inverts this single layer — never stack a second basemap. */
export const OSM_TILE_URL = 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png';
export const OSM_TILE_URL_NATIVE = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
export const OSM_TILE_MAX_ZOOM = 19;
export const OSM_ATTRIBUTION =
  '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors';
export const OSM_ATTRIBUTION_TEXT = '© OpenStreetMap contributors';

export function mapStroke(scheme: 'light' | 'dark', variant: 'live' | 'course') {
  if (scheme === 'light') {
    return {
      route: variant === 'course' ? 'rgba(21,35,59,0.45)' : colors.navy,
      traveled: variant === 'course' ? colors.navy : colors.burgundy,
    };
  }
  return {
    route: variant === 'course' ? 'rgba(247,248,251,0.5)' : colors.cream,
    traveled: variant === 'course' ? colors.cream : colors.burgundy,
  };
}
