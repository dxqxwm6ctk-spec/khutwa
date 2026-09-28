import { io, type Socket } from 'socket.io-client';
import { API_BASE, getAccessToken } from './api';
import type { ApiAdminNotification } from '../types';

/**
 * Live push from the API (socket.io, namespace /realtime) — mirrors
 * khutwa_physio's lib/core/realtime.dart. Admin sessions join a shared
 * `role:ADMIN` room server-side (see RealtimeGateway.handleConnection), so
 * every open dashboard tab gets support:* pushes, not just one assignee.
 */
let socket: Socket | null = null;

export interface SupportMessageEvent {
  threadId: string;
  userId: string;
  text: string;
  fromAdmin: boolean;
  sender: { id: string; name: string };
}

type SupportUpdateHandler = () => void;
type SupportMessageHandler = (event: SupportMessageEvent) => void;
type AdminNotificationHandler = (notification: ApiAdminNotification) => void;
const supportHandlers = new Set<SupportUpdateHandler>();
const supportMessageHandlers = new Set<SupportMessageHandler>();
const adminNotificationHandlers = new Set<AdminNotificationHandler>();

export function connectRealtime(): void {
  const token = getAccessToken();
  if (socket || !token) return;
  socket = io(`${API_BASE}/realtime`, {
    transports: ['websocket'],
    autoConnect: true,
    reconnection: true,
    reconnectionDelayMax: 15000,
    auth: { token },
  });
  // notifyAdmins only fires this for a *user's* message (see
  // support.service.ts sendMessage) — an admin's own reply goes to the
  // user's room instead, so this never echoes the sender's own send.
  socket.on('support:message', (event: SupportMessageEvent) => {
    supportHandlers.forEach((h) => h());
    supportMessageHandlers.forEach((h) => h(event));
  });
  socket.on('support:accepted', () => supportHandlers.forEach((h) => h()));
  socket.on('support:closed', () => supportHandlers.forEach((h) => h()));
  socket.on('admin:notification', (n: ApiAdminNotification) => adminNotificationHandlers.forEach((h) => h(n)));
}

export function disconnectRealtime(): void {
  socket?.disconnect();
  socket = null;
}

/** Called for any support:* event — the caller decides what to reload;
 * kept generic since a support update always means "refetch". */
export function onSupportUpdate(handler: SupportUpdateHandler): () => void {
  supportHandlers.add(handler);
  return () => supportHandlers.delete(handler);
}

/** Called specifically for a new user message — the one case worth a toast
 * (a badge/refetch alone is easy to miss when the tab isn't focused). */
export function onSupportMessage(handler: SupportMessageHandler): () => void {
  supportMessageHandlers.add(handler);
  return () => supportMessageHandlers.delete(handler);
}

/** Called for every new admin dashboard notification (bell icon) — a new
 * user signed up, a therapist application is pending, etc. */
export function onAdminNotification(handler: AdminNotificationHandler): () => void {
  adminNotificationHandlers.add(handler);
  return () => adminNotificationHandlers.delete(handler);
}
