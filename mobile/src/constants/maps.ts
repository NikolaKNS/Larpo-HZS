import { Platform, type ViewStyle } from 'react-native';
import { colors } from '@/constants/theme';

export const mapFillStyle: ViewStyle = {
  width: '100%',
  height: '100%',
};

/**
 * Apple Maps blanks when a parent clips with overflow:hidden + borderRadius.
 * Keep the radius; only clip on Android where OSM tiles still need it.
 */
export const mapClipStyle: ViewStyle =
  Platform.OS === 'ios' ? { overflow: 'visible' } : { overflow: 'hidden' };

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
