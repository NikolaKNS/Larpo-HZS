import { useFocusEffect } from 'expo-router';
import { useCallback, useMemo, useState } from 'react';
import { ScrollView, StyleSheet, Text, View, useWindowDimensions } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { BibAvatar } from '@/components/BibAvatar';
import { TopHud } from '@/components/LiveHud';
import { formatPace } from '@/constants/course';
import { avatarForBib, buildLeaderboard, ordinal, type LeaderboardRow } from '@/constants/leaderboard';
import { colors, fonts } from '@/constants/theme';
import { categoryForDistance, useAuth } from '@/context/AuthContext';
import { useRace } from '@/context/RaceContext';
import { api, type BoardRow } from '@/lib/api';

const HUD_ROW = 44;

function rankColor(row: LeaderboardRow) {
  if (row.isYou) return colors.burgundy;
  if (row.rank === 1) return '#C9A227';
  if (row.rank === 2) return '#7B8499';
  if (row.rank === 3) return '#B87333';
  return colors.navy;
}

function fromApi(rows: BoardRow[], liveDistanceKm: number, livePaceSec: number, youBib: string): LeaderboardRow[] {
  return rows.map((row) => {
    const isYou = row.me || row.bibNumber === youBib;
    const distanceKm = isYou ? liveDistanceKm : row.distanceM / 1000;
    const paceSec = isYou ? livePaceSec : row.bestPaceSecPerKm ?? 0;
    return {
      rank: row.rank,
      name: row.name,
      bib: row.bibNumber,
      distanceKm,
      paceSec,
      isYou,
      avatar: avatarForBib(row.bibNumber),
    };
  });
}

export default function LeaderboardScreen() {
  const insets = useSafeAreaInsets();
  const { width, height } = useWindowDimensions();
  const { runner } = useAuth();
  const { distanceKm, elapsedSec, totalKm, paceSec } = useRace();
  const [apiRows, setApiRows] = useState<BoardRow[] | null>(null);

  const category = runner ? categoryForDistance(runner.distance) : 'marathon';

  const refresh = useCallback(async () => {
    try {
      const board = await api.leaderboard('overall', category);
      setApiRows(board.rows);
    } catch {
      setApiRows(null);
    }
  }, [category]);

  useFocusEffect(
    useCallback(() => {
      refresh().catch(() => undefined);
      const poll = setInterval(() => refresh().catch(() => undefined), 4000);
      return () => clearInterval(poll);
    }, [refresh]),
  );

  const rows = useMemo(() => {
    if (!runner) return [];
    if (apiRows && apiRows.length) {
      const mapped = fromApi(apiRows, distanceKm, paceSec, runner.bib);
      if (!mapped.some((row) => row.isYou)) {
        mapped.push({
          rank: mapped.length + 1,
          name: runner.name,
          bib: runner.bib,
          distanceKm,
          paceSec,
          isYou: true,
          avatar: runner.avatar,
        });
        mapped.sort((a, b) => b.distanceKm - a.distanceKm);
        return mapped.map((row, index) => ({ ...row, rank: index + 1 }));
      }
      return mapped.map((row) => (row.isYou ? { ...row, avatar: runner.avatar, distanceKm, paceSec } : row));
    }
    return buildLeaderboard({
      name: runner.name,
      bib: runner.bib,
      avatar: runner.avatar,
      distanceKm,
      paceSec,
      elapsedSec,
      totalKm,
    });
  }, [apiRows, distanceKm, elapsedSec, paceSec, runner, totalKm]);

  const you = rows.find((row) => row.isYou);
  const currentKm = Math.min(Math.floor(distanceKm) + 1, Math.ceil(totalKm));
  const source = apiRows ? 'LARPO FIELD' : 'LIVE FIELD';
  const landscape = width > height;

  return (
    <View style={styles.root}>
      <View style={[styles.header, { paddingTop: insets.top + 8 + HUD_ROW }]}>
        <View style={[
          styles.summary,
          { paddingLeft: insets.left + 20, paddingRight: insets.right + 20 },
          landscape && { marginTop: 2 },
        ]}>
          <View>
            <Text style={styles.summaryLabel}>CURRENT SPLIT</Text>
            <Text style={styles.summaryValue}>{currentKm} km</Text>
          </View>
          <View style={styles.summaryRight}>
            <Text style={styles.summaryLabel}>YOUR RANK</Text>
            <Text style={[styles.summaryValue, styles.summaryRank]}>{you ? ordinal(you.rank) : '—'}</Text>
          </View>
        </View>
      </View>

      <ScrollView contentContainerStyle={[
        styles.list,
        { paddingLeft: insets.left + 16, paddingRight: insets.right + 16 },
      ]}>
        <View style={styles.listHead}>
          <Text style={styles.kicker}>{source}</Text>
          <Text style={styles.fieldMeta}>
            {rows.length} runners · {runner?.distance ?? '42K'}
          </Text>
        </View>

        {rows.map((row) => (
          <View
            key={`runner-${row.bib}-${row.name}`}
            style={[styles.row, row.isYou && styles.rowYou]}
            accessibilityLabel={
              row.isYou
                ? `You, rank ${row.rank}, ${row.name}, bib ${row.bib}`
                : `Rank ${row.rank}, ${row.name}, bib ${row.bib}`
            }
          >
            <Text style={[styles.rank, { color: rankColor(row) }]}>{row.rank}</Text>
            <BibAvatar bib={row.bib} avatar={row.avatar} size={40} />
            <View style={styles.identity}>
              <Text style={[styles.name, row.isYou && styles.nameYou]} numberOfLines={1}>
                {row.name}
              </Text>
              <Text style={styles.bibLine}>
                #{row.bib}
                {row.isYou ? ' · YOU' : ''}
              </Text>
            </View>
            <View style={styles.stats}>
              <Text style={[styles.distance, row.isYou && styles.nameYou]}>{row.distanceKm.toFixed(1)} km</Text>
              <Text style={styles.pace}>{formatPace(row.isYou ? paceSec : row.paceSec)}/km</Text>
            </View>
          </View>
        ))}
      </ScrollView>

      <TopHud />
    </View>
  );
}

const styles = StyleSheet.create({
  root: {
    flex: 1,
    backgroundColor: colors.white,
  },
  header: {
    backgroundColor: colors.cream,
    paddingBottom: 12,
    borderBottomWidth: 1,
    borderBottomColor: colors.line,
  },
  summary: {
    marginTop: 12,
    flexDirection: 'row',
    justifyContent: 'space-between',
  },
  summaryRight: {
    alignItems: 'flex-end',
  },
  summaryLabel: {
    ...fonts.bodyMedium,
    fontSize: 11,
    color: colors.muted,
    letterSpacing: 1.4,
  },
  summaryValue: {
    ...fonts.display,
    fontSize: 32,
    color: colors.navy,
    fontVariant: ['tabular-nums'],
  },
  summaryRank: {
    color: colors.burgundy,
  },
  list: {
    padding: 16,
    paddingBottom: 32,
    gap: 6,
  },
  listHead: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'baseline',
    paddingHorizontal: 4,
    marginBottom: 6,
  },
  kicker: {
    ...fonts.bodyMedium,
    fontSize: 11,
    letterSpacing: 1.5,
    color: colors.burgundy,
  },
  fieldMeta: {
    ...fonts.body,
    fontSize: 12,
    color: colors.muted,
  },
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    minHeight: 64,
    borderRadius: 14,
    paddingHorizontal: 10,
    paddingVertical: 8,
    gap: 10,
    backgroundColor: colors.cream,
  },
  rowYou: {
    backgroundColor: '#F8E9EC',
    borderWidth: 1,
    borderColor: 'rgba(142, 28, 50, 0.22)',
  },
  rank: {
    width: 28,
    ...fonts.display,
    fontSize: 22,
    textAlign: 'center',
    fontVariant: ['tabular-nums'],
  },
  identity: {
    flex: 1,
    minWidth: 0,
    gap: 2,
  },
  name: {
    ...fonts.bodySemi,
    fontSize: 15,
    color: colors.navy,
  },
  nameYou: {
    color: colors.burgundy,
  },
  bibLine: {
    ...fonts.bodyMedium,
    fontSize: 12,
    color: colors.muted,
    letterSpacing: 0.4,
  },
  stats: {
    alignItems: 'flex-end',
    gap: 2,
  },
  distance: {
    ...fonts.displaySemi,
    fontSize: 18,
    color: colors.navy,
    fontVariant: ['tabular-nums'],
  },
  pace: {
    ...fonts.body,
    fontSize: 12,
    color: colors.muted,
  },
});
