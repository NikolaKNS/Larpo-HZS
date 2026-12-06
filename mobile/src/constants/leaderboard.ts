import { AVATAR_COLORS, AVATAR_FONTS, type AvatarStyle } from '@/constants/avatar';

export type FieldAthlete = {
  name: string;
  bib: string;
  paceSec: number;
};

export type LeaderboardRow = {
  rank: number;
  name: string;
  bib: string;
  distanceKm: number;
  paceSec: number;
  isYou: boolean;
  avatar: AvatarStyle;
};

type BuildArgs = {
  name: string;
  bib: string;
  avatar: AvatarStyle;
  distanceKm: number;
  paceSec: number;
  elapsedSec: number;
  totalKm: number;
};

/** Live pack around a ~4:38/km Belgrade Marathon effort. */
export const RACE_FIELD: FieldAthlete[] = [
  { name: 'Kelvin Kipkorir', bib: '2', paceSec: 2 * 60 + 54 },
  { name: 'Dawit Tesfaye', bib: '5', paceSec: 3 * 60 + 2 },
  { name: 'Mercy Jeptoo', bib: '11', paceSec: 3 * 60 + 18 },
  { name: 'Luka Jovanović', bib: '21', paceSec: 3 * 60 + 42 },
  { name: 'Ana Kovačević', bib: '34', paceSec: 4 * 60 + 2 },
  { name: 'Stefan Ilić', bib: '88', paceSec: 4 * 60 + 18 },
  { name: 'Marija Stanković', bib: '102', paceSec: 4 * 60 + 32 },
  { name: 'Petar Đorđević', bib: '215', paceSec: 4 * 60 + 46 },
  { name: 'Jovana Nikolić', bib: '178', paceSec: 4 * 60 + 58 },
  { name: 'Miloš Popović', bib: '401', paceSec: 5 * 60 + 12 },
  { name: 'Ivana Marković', bib: '256', paceSec: 5 * 60 + 28 },
  { name: 'Nemanja Savić', bib: '512', paceSec: 5 * 60 + 45 },
  { name: 'Sara Stojanović', bib: '640', paceSec: 6 * 60 + 2 },
];

export function avatarForBib(bib: string): AvatarStyle {
  const parsed = Number.parseInt(bib, 10);
  const seed = Number.isFinite(parsed) ? parsed : bib.length * 9;
  const color = AVATAR_COLORS[seed % AVATAR_COLORS.length];
  const font = AVATAR_FONTS[seed % Math.max(1, AVATAR_FONTS.length - 1)];
  return {
    fontId: font.id,
    background: color.background,
    textColor: color.textColor,
  };
}

export function buildLeaderboard({
  name,
  bib,
  avatar,
  distanceKm,
  paceSec,
  elapsedSec,
  totalKm,
}: BuildArgs): LeaderboardRow[] {
  const others = RACE_FIELD.filter((athlete) => athlete.bib !== bib).map((athlete) => ({
    name: athlete.name,
    bib: athlete.bib,
    distanceKm: Math.min(totalKm, elapsedSec / athlete.paceSec),
    paceSec: athlete.paceSec,
    isYou: false,
    avatar: avatarForBib(athlete.bib),
  }));

  const pack = [
    ...others,
    {
      name,
      bib,
      distanceKm,
      paceSec,
      isYou: true,
      avatar,
    },
  ];

  pack.sort((a, b) => b.distanceKm - a.distanceKm || a.bib.localeCompare(b.bib, undefined, { numeric: true }));

  return pack.map((row, index) => ({ ...row, rank: index + 1 }));
}

export function ordinal(n: number) {
  const v = n % 100;
  if (v >= 11 && v <= 13) return `${n}th`;
  switch (n % 10) {
    case 1:
      return `${n}st`;
    case 2:
      return `${n}nd`;
    case 3:
      return `${n}rd`;
    default:
      return `${n}th`;
  }
}
