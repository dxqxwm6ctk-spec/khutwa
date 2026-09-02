import { useState } from 'react';

export type Range = 'week' | 'month' | 'quarter';

/** Shared range-filter state for the header's Week/Month/Quarter toggle. Purely cosmetic in this mock build. */
export function useRange() {
  const [range, setRange] = useState<Range>('month');
  return { range, setRange };
}
