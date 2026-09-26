import { api } from './api';
import type {
  ApiAppointment,
  ApiAppointmentStatus,
  ApiFinance,
  ApiInsights,
  ApiSettings,
  ApiTeamMember,
  ApiZone,
  ApiVerificationQueueItem,
} from '../types';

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

/** Records one session's commission as received. */
export function settleCommission(commissionId: string) {
  return api.post<unknown>(`/api/admin/commissions/entry/${commissionId}/settle`, {});
}

export function fetchZones() {
  return api.get<ApiZone[]>('/api/admin/zones');
}

export function setZoneActive(id: string, active: boolean) {
  return api.patch<ApiZone>(`/api/admin/zones/${id}`, { active });
}

export function addZone(nameAr: string, nameEn: string) {
  return api.post<ApiZone>('/api/admin/zones', { nameAr, nameEn });
}

export function fetchTeam() {
  return api.get<ApiTeamMember[]>('/api/admin/team');
}

export function inviteTeamMember(name: string, phone: string) {
  return api.post<ApiTeamMember>('/api/admin/team', { name, phone });
}

export function removeTeamMember(id: string) {
  return api.delete<{ ok: boolean }>(`/api/admin/team/${id}`);
}
