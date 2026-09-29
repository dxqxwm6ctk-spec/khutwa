import { API_BASE, api } from './api';
import type {
  ApiAdminNotification,
  ApiAppointment,
  ApiPendingPhoto,
  ApiAppointmentStatus,
  ApiFinance,
  ApiInsights,
  ApiSettings,
  ApiSupportMessage,
  ApiSupportThread,
  ApiTherapistDetail,
  ApiTeamMember,
  ApiUser,
  ApiUserRole,
  ApiUsersPage,
  ApiWhatsappStatus,
  ApiZone,
  ApiVerificationQueueItem,
  SupportThreadStatus,
} from '../types';

export function fetchAppointments(status?: ApiAppointmentStatus) {
  const qs = status ? `?status=${encodeURIComponent(status)}` : '';
  return api.get<ApiAppointment[]>(`/api/admin/appointments${qs}`);
}

export function fetchVerificationQueue() {
  return api.get<ApiVerificationQueueItem[]>('/api/admin/verification-queue');
}

export type VerificationStage = 'NEW' | 'REVIEW' | 'DOCS_MISSING' | 'APPROVED' | 'REJECTED';

/** [note] is shown to the therapist; required for DOCS_MISSING and REJECTED. */
export function updateVerificationStage(therapistId: string, stage: VerificationStage, note?: string) {
  return api.patch<ApiVerificationQueueItem>(`/api/admin/verification-queue/${therapistId}`, { stage, note });
}

/** [month] is "YYYY-MM"; balances are always what is outstanding now. */
/** A 10-minute URL that opens a therapist's document without a login. */
export async function documentLink(documentId: string) {
  const { url } = await api.post<{ url: string }>(`/api/admin/documents/${documentId}/link`, {});
  return { url: `${API_BASE}${url}` };
}

export function fetchFinance(month?: string) {
  return api.get<ApiFinance>(`/api/admin/finance${month ? `?month=${month}` : ''}`);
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

/** Lets the therapist off one session's commission; [note] says why. */
export function waiveCommission(commissionId: string, note: string) {
  return api.post<unknown>(`/api/admin/commissions/entry/${commissionId}/waive`, { note });
}

/** Puts a commission marked received or waived by mistake back to owed. */
export function reopenCommission(commissionId: string) {
  return api.post<unknown>(`/api/admin/commissions/entry/${commissionId}/reopen`, {});
}

// ----- therapist management -----

export function fetchTherapist(id: string) {
  return api.get<ApiTherapistDetail>(`/api/admin/therapists/${id}`);
}

export function suspendTherapist(id: string, reason?: string) {
  return api.post<{ ok: boolean }>(`/api/admin/therapists/${id}/suspend`, { reason: reason || undefined });
}

export function unsuspendTherapist(id: string) {
  return api.post<{ ok: boolean }>(`/api/admin/therapists/${id}/unsuspend`, {});
}

/** [pct] null goes back to the platform-wide rates. */
export function setTherapistCommission(id: string, pct: number | null) {
  return api.patch<{ ok: boolean }>(`/api/admin/therapists/${id}/commission`, { pct });
}

export function fetchWhatsapp() {
  return api.get<ApiWhatsappStatus>('/api/admin/whatsapp');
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

export function fetchUsers(opts: { role?: ApiUserRole; search?: string; page: number; pageSize: number }) {
  const qs = new URLSearchParams();
  if (opts.role) qs.set('role', opts.role);
  if (opts.search) qs.set('search', opts.search);
  qs.set('page', String(opts.page));
  qs.set('pageSize', String(opts.pageSize));
  return api.get<ApiUsersPage>(`/api/admin/users?${qs}`);
}

export function updateUser(id: string, patch: { name?: string; nameEn?: string; phone?: string }) {
  return api.patch<ApiUser>(`/api/admin/users/${id}`, patch);
}

export function banUser(id: string, reason?: string) {
  return api.post<{ ok: boolean }>(`/api/admin/users/${id}/ban`, { reason: reason || undefined });
}

export function unbanUser(id: string) {
  return api.post<{ ok: boolean }>(`/api/admin/users/${id}/unban`, {});
}

export function deleteUser(id: string) {
  return api.delete<{ ok: boolean }>(`/api/admin/users/${id}`);
}

export function fetchAdminNotifications() {
  return api.get<ApiAdminNotification[]>('/api/admin/notifications');
}

export function fetchAdminNotificationsUnreadCount() {
  return api.get<number>('/api/admin/notifications/unread-count');
}

export function markAdminNotificationRead(id: string) {
  return api.patch<ApiAdminNotification>(`/api/admin/notifications/${id}/read`, {});
}

export function markAllAdminNotificationsRead() {
  return api.patch<{ ok: boolean; count: number }>('/api/admin/notifications/read-all', {});
}

export function fetchTeam() {
  return api.get<ApiTeamMember[]>('/api/admin/team');
}

export function inviteTeamMember(name: string, nameEn: string, phone: string) {
  return api.post<ApiTeamMember>('/api/admin/team', { name, nameEn: nameEn || undefined, phone });
}

export function removeTeamMember(id: string) {
  return api.delete<{ ok: boolean }>(`/api/admin/team/${id}`);
}

export function fetchSupportThreads(status?: SupportThreadStatus) {
  const qs = status ? `?status=${status}` : '';
  return api.get<ApiSupportThread[]>(`/api/support/threads${qs}`);
}

export function fetchSupportThread(id: string) {
  return api.get<ApiSupportThread>(`/api/support/threads/${id}`);
}

export function acceptSupportThread(id: string) {
  return api.patch<ApiSupportThread>(`/api/support/threads/${id}/accept`, {});
}

export function sendSupportMessage(id: string, text: string) {
  return api.post<ApiSupportMessage>(`/api/support/threads/${id}/messages`, { text });
}

export function closeSupportThread(id: string) {
  return api.patch<ApiSupportThread>(`/api/support/threads/${id}/close`, {});
}

// ----- therapist profile photos -----

export function fetchPendingPhotos() {
  return api.get<ApiPendingPhoto[]>('/api/admin/photos');
}

/** A 10-minute URL for a pending photo (an <img> can't send the bearer token). */
export async function pendingPhotoLink(therapistId: string) {
  const { url } = await api.post<{ url: string }>(`/api/admin/photos/${therapistId}/link`, {});
  return `${API_BASE}${url}`;
}

/** The photo patients see now; the version keeps a replaced photo from showing from cache. */
export function publishedPhotoUrl(therapistId: string, photoUpdatedAt: string) {
  return `${API_BASE}/api/therapists/${therapistId}/photo?v=${new Date(photoUpdatedAt).getTime()}`;
}

export function approvePhoto(therapistId: string) {
  return api.post<{ ok: boolean }>(`/api/admin/photos/${therapistId}/approve`, {});
}

export function rejectPhoto(therapistId: string, note: string) {
  return api.post<{ ok: boolean }>(`/api/admin/photos/${therapistId}/reject`, { note });
}
