import { useState } from 'react';

export type Range = 'week' | 'month' | 'quarter';

/** Shared range-filter state for the header's Week/Month/Quarter toggle —
 * pages pass it to fetchInsights, which reports on the last 7/30/90 days. */
export function useRange() {
  const [range, setRange] = useState<Range>('month');
  return { range, setRange };
}
