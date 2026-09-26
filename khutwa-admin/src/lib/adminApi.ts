import { api } from './api';
import type {
  ApiAppointment,
  ApiAppointmentStatus,
  ApiFinance,
  ApiInsights,
  ApiOverview,
  ApiSettings,
  ApiVerificationQueueItem,
} from '../types';

export function fetchOverview() {
  return api.get<ApiOverview>('/api/admin/overview');
}

export function fetchAppointments(status?: ApiAppointmentStatus) {
  const qs = status ? `?status=${encodeURIComponent(status)}` : '';
  return api.get<ApiAppointment[]>(`/api/admin/appointments${qs}`);
}

export function fetchVerificationQueue() {
  return api.get<ApiVerificationQueueItem[]>('/api/admin/verification-queue');
}

export type VerificationStage = 'NEW' | 'REVIEW' | 'DOCS_MISSING' | 'APPROVED' | 'REJECTED';

export function updateVerificationStage(therapistId: string, stage: VerificationStage) {
  return api.patch<ApiVerificationQueueItem>(`/api/admin/verification-queue/${therapistId}`, { stage });
}

export function fetchFinance() {
  return api.get<ApiFinance>('/api/admin/finance');
}

export function fetchSettings() {
  return api.get<ApiSettings>('/api/admin/settings');
}

export function updateSettings(patch: ApiSettings) {
  return api.patch<ApiSettings>('/api/admin/settings', patch);
}

export function fetchInsights(range: 'week' | 'month' | 'quarter') {
  return api.get<ApiInsights>(`/api/admin/insights?range=${range}`);
}

/** Records that a therapist paid all the commission they owed. */
export function settleCommissions(therapistId: string) {
  return api.post<{ settledCount: number; settledAmount: number }>(`/api/admin/commissions/${therapistId}/settle`, {});
}
