import type { ApiInsights, ApiSettings } from '../types';

// Low-rating follow-ups and verification checklists are shared team state,
// kept in the PlatformSetting key-value store under these prefixes.

export type FollowUpState = 'escalated' | 'resolved';
export const followUpKey = (appointmentId: string) => `followup:${appointmentId}`;
export const checklistKey = (therapistId: string) => `verify_checks:${therapistId}`;

type LowReview = ApiInsights['quality']['lowReviews'][number];

export function followUpState(settings: ApiSettings | null, appointmentId: string): FollowUpState | null {
  const v = settings?.[followUpKey(appointmentId)];
  return v === 'escalated' || v === 'resolved' ? v : null;
}

/** Ratings of 3 stars or fewer nobody has marked as handled yet. */
export function openFollowUps(reviews: LowReview[], settings: ApiSettings | null): LowReview[] {
  return reviews.filter((r) => followUpState(settings, r.appointmentId) !== 'resolved');
}

/** Ticked checklist items (indices) for an application. */
export function checkedItems(settings: ApiSettings | null, therapistId: string): number[] {
  const raw = settings?.[checklistKey(therapistId)] ?? '';
  return raw
    .split(',')
    .filter(Boolean)
    .map(Number)
    .filter((n) => Number.isInteger(n));
}
