import type { OpsStatus, Severity, VerifyStage } from '../types';

export function opsStatusTagColor(status: OpsStatus): { bg: string; fg: string } {
  switch (status) {
    case 'live':
    case 'enRoute':
      return { bg: '#F5EBD3', fg: '#B4613D' };
    case 'done':
      return { bg: '#E3EBE5', fg: '#2F5B45' };
    case 'unfilled':
    case 'disputed':
      return { bg: '#F8E2DF', fg: '#B0281F' };
    default:
      return { bg: '#E3EBE5', fg: '#2F5B45' };
  }
}

export function severityTagColor(sev: Severity): { bg: string; fg: string } {
  switch (sev) {
    case 'high':
      return { bg: '#F8E2DF', fg: '#B0281F' };
    case 'med':
      return { bg: '#F5EBD3', fg: '#B4613D' };
    default:
      return { bg: '#EFECE5', fg: '#57534A' };
  }
}

export function severityCardColor(sev: Severity): { bg: string; bd: string } {
  return sev === 'high' ? { bg: '#fff', bd: '#CFC8BB' } : { bg: '#F6F4EF', bd: '#E4DFD5' };
}

export function stageTagColor(stage: VerifyStage): { bg: string; fg: string } {
  switch (stage) {
    case 'docsMissing':
      return { bg: '#F8E2DF', fg: '#B0281F' };
    case 'new':
      return { bg: '#E3EBE5', fg: '#2F5B45' };
    default:
      return { bg: '#F5EBD3', fg: '#B4613D' };
  }
}
