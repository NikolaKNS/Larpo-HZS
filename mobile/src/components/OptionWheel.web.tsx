import { useState, type CSSProperties } from 'react';

export type OptionWheelSide = 'left' | 'right';

export interface OptionWheelProps {
  items?: string[];
  defaultSelected?: number;
  onChange?: (index: number, item: string) => void;
  onPick?: (index: number, item: string) => void;
  textColor?: string;
  activeColor?: string;
  side?: OptionWheelSide;
  fontSize?: number;
  spacing?: number;
  curve?: number;
  tilt?: number;
  blur?: number;
  fade?: number;
  minOpacity?: number;
  smoothing?: number;
  inset?: number;
  radius?: number;
  startAngle?: number;
  sweep?: number;
  loop?: boolean;
  draggable?: boolean;
  soundUrl?: string;
  soundVolume?: number;
  className?: string;
}

const DEFAULT_ITEMS = ['Account', 'Settings', 'Log out'];

const STYLE_ID = 'option-wheel-css';

const WHEEL_CSS = `
.option-wheel {
  --ow-text-color: #f7f8fb;
  --ow-active-color: #ffffff;
  --ow-font-size: 1.15rem;
  position: relative;
  width: 100%;
  height: 100%;
  overflow: visible;
  pointer-events: none;
  user-select: none;
  touch-action: manipulation;
  outline: none;
}
.option-wheel__spoke {
  position: absolute;
  left: 50%;
  top: 50%;
  width: 0;
  height: 0;
  pointer-events: none;
}
.option-wheel__item {
  position: absolute;
  left: 0;
  top: 0;
  display: flex;
  align-items: center;
  min-height: 44px;
  padding: 0 10px;
  white-space: nowrap;
  font-size: var(--ow-font-size);
  line-height: 1;
  font-weight: 600;
  letter-spacing: -0.03em;
  color: var(--ow-text-color);
  cursor: pointer;
  pointer-events: auto;
  filter: none;
  text-shadow: 0 1px 10px rgba(12, 22, 40, 0.5);
}
.option-wheel__item--selected {
  color: var(--ow-active-color);
  font-weight: 700;
}
.option-wheel--hud {
  overflow: visible;
  animation: option-wheel-in 260ms cubic-bezier(0.22, 1, 0.36, 1);
  transform-origin: 50% 50%;
}
.option-wheel__item,
.option-wheel--hud .option-wheel__item {
  font-family: -apple-system, BlinkMacSystemFont, "SF Pro Text", "SF Pro Display", "SF Pro", "Segoe UI", system-ui, sans-serif;
}
.option-wheel--hud .option-wheel__item:hover {
  color: #c6363c;
}
@keyframes option-wheel-in {
  from { opacity: 0; transform: scale(0.94); }
  to { opacity: 1; transform: none; }
}
`;

function ensureStyles() {
  if (typeof document === 'undefined') return;
  let style = document.getElementById(STYLE_ID) as HTMLStyleElement | null;
  if (!style) {
    style = document.createElement('style');
    style.id = STYLE_ID;
    document.head.appendChild(style);
  }
  style.textContent = WHEEL_CSS;
}

function orbitAngle(index: number, count: number, startAngle: number, sweep: number) {
  if (count <= 1) return startAngle + sweep / 2;
  return startAngle + (index / (count - 1)) * sweep;
}

export default function OptionWheel({
  items = DEFAULT_ITEMS,
  defaultSelected = 0,
  onChange,
  onPick,
  textColor = '#F7F8FB',
  activeColor = '#FFFFFF',
  fontSize = 1.15,
  inset = 50,
  radius,
  startAngle = 0,
  sweep = 90,
  className = '',
}: OptionWheelProps) {
  ensureStyles();

  const [selectedIndex, setSelectedIndex] = useState(defaultSelected);
  const orbitRadius = radius ?? inset;

  const handleItemClick = (index: number) => {
    setSelectedIndex(index);
    onChange?.(index, items[index]);
    onPick?.(index, items[index]);
  };

  return (
    <div
      role="listbox"
      aria-label="Account menu"
      className={`option-wheel${className ? ` ${className}` : ''}`}
      style={
        {
          '--ow-text-color': textColor,
          '--ow-active-color': activeColor,
          '--ow-font-size': `${fontSize}rem`,
        } as CSSProperties
      }
    >
      {items.map((label, index) => {
        const angle = orbitAngle(index, items.length, startAngle, sweep);
        return (
          <div
            key={`${label}-${index}`}
            className="option-wheel__spoke"
            style={{ transform: `rotate(${angle}deg)` }}
          >
            <div
              role="option"
              aria-selected={selectedIndex === index}
              className={`option-wheel__item${selectedIndex === index ? ' option-wheel__item--selected' : ''}`}
              style={{ transform: `translate(${orbitRadius}px, -50%)` }}
              onClick={() => handleItemClick(index)}
            >
              {label}
            </div>
          </div>
        );
      })}
    </div>
  );
}
