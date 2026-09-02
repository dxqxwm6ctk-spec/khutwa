import type { OpsStatus, Severity, VerifyStage } from '../types';

export function opsStatusTagColor(status: OpsStatus): { bg: string; fg: string } {
  switch (status) {
    case 'live':
    case 'enRoute':
      return { bg: '#F8E7DB', fg: '#C7622F' };
    case 'done':
      return { bg: '#EDF3EF', fg: '#2F7D5D' };
    case 'unfilled':
    case 'disputed':
      return { bg: '#FBEEEC', fg: '#B3392F' };
    default:
      return { bg: '#E3EDE9', fg: '#0E5F55' };
  }
}

export function severityTagColor(sev: Severity): { bg: string; fg: string } {
  switch (sev) {
    case 'high':
      return { bg: '#FBEEEC', fg: '#B3392F' };
    case 'med':
      return { bg: '#F8E7DB', fg: '#C7622F' };
    default:
      return { bg: '#F1EBE1', fg: '#6B807C' };
  }
}

export function severityCardColor(sev: Severity): { bg: string; bd: string } {
  return sev === 'high' ? { bg: '#fff', bd: '#EFD3C0' } : { bg: '#FBF8F3', bd: '#E8E0D5' };
}

export function stageTagColor(stage: VerifyStage): { bg: string; fg: string } {
  switch (stage) {
    case 'docsMissing':
      return { bg: '#FBEEEC', fg: '#B3392F' };
    case 'new':
      return { bg: '#E3EDE9', fg: '#0E5F55' };
    default:
      return { bg: '#F8E7DB', fg: '#C7622F' };
  }
}
