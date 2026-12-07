import { apiUrl, ApiError } from '@/lib/api';

export type SpectatorTarget = { name: string; bibNumber: string };
export type SpectatorPosition = { lat: number; lng: number; updatedAt: string };

export async function lookupSpectatorPosition(target: SpectatorTarget, signal: AbortSignal) {
  const response = await fetch(`${apiUrl}/api/spectator/live`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(target),
    credentials: 'omit',
    signal,
  });
  if (!response.ok) {
    throw new ApiError(response.status, 'Live position is unavailable.');
  }
  const { position } = (await response.json()) as { position: SpectatorPosition | null };
  return position;
}
