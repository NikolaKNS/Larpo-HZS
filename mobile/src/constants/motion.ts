import { useEffect, useState } from 'react';
import { AccessibilityInfo, Easing } from 'react-native';

/** Push / overlay duration. Native-stack `animationDuration` is iOS-only for fade + vertical slides. */
export const PUSH_MS = 320;
/** Login ↔ app and other fades. */
export const FADE_MS = 320;
/** Tab cross-fade — short so maps don’t feel like they pan. */
export const TAB_FADE_MS = 180;

/** iOS-like ease-out used by JS-stack timing on web. */
export const iosEase = Easing.bezier(0.32, 0.72, 0, 1);

export const fadeTiming = {
  open: {
    animation: 'timing' as const,
    config: { duration: FADE_MS, easing: iosEase },
  },
  close: {
    animation: 'timing' as const,
    config: { duration: 280, easing: iosEase },
  },
};

export const tabFadeTiming = {
  animation: 'timing' as const,
  config: { duration: TAB_FADE_MS, easing: Easing.inOut(Easing.quad) },
};

export function useReduceMotion() {
  const [reduceMotion, setReduceMotion] = useState(false);

  useEffect(() => {
    let mounted = true;
    const sync = (value: boolean) => {
      if (mounted) setReduceMotion(value);
    };

    AccessibilityInfo.isReduceMotionEnabled().then(sync);
    const sub = AccessibilityInfo.addEventListener('reduceMotionChanged', sync);
    return () => {
      mounted = false;
      sub.remove();
    };
  }, []);

  return reduceMotion;
}
