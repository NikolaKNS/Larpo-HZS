import type { Run } from '@/lib/api';

const categoryTitles: Record<string, string> = {
  '5k': '5K',
  '10k': '10K',
  half: 'Half marathon',
  marathon: 'Marathon',
  custom: 'Custom',
};

export function formatRunTitle(run: Pick<Run, 'title' | 'category'>) {
  return run.title || categoryTitles[run.category] || run.category;
}
