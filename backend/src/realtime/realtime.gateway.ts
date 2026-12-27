import { Logger } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import {
  OnGatewayConnection,
  OnGatewayDisconnect,
  WebSocketGateway,
  WebSocketServer,
} from '@nestjs/websockets';
import type { Namespace, Socket } from 'socket.io';
import { PrismaService } from '../prisma/prisma.service';

// Mobile apps aren't subject to CORS; this only matters for browser clients
// (Flutter web). Same rule as the HTTP API: explicit list in production.
const origins = process.env.CORS_ORIGINS?.split(',').map((o) => o.trim()).filter(Boolean);

/**
 * Live push to signed-in apps over socket.io (namespace /realtime).
 * Clients authenticate with their session access token in the handshake
 * (`auth: { token }`) and join a private room per user. Presence is kept in
 * memory, so it's per API instance — fine for a single instance; a Redis
 * adapter would be needed to scale out.
 */
@WebSocketGateway({ namespace: '/realtime', cors: { origin: origins?.length ? origins : true } })
export class RealtimeGateway implements OnGatewayConnection, OnGatewayDisconnect {
  private readonly logger = new Logger(RealtimeGateway.name);
  private connections = new Map<string, number>();

  @WebSocketServer() server!: Namespace;

  constructor(
    private jwt: JwtService,
    private prisma: PrismaService,
  ) {}

  async handleConnection(client: Socket) {
    const token = (client.handshake.auth as { token?: string } | undefined)?.token;
    let userId: string;
    try {
      const payload = await this.jwt.verifyAsync(token ?? '');
      if (!payload.sub || payload.typ) throw new Error('not a session token');
      userId = payload.sub as string;
      // As on the HTTP side: the token outlives a ban or a revoked admin role.
      const current = await this.prisma.user.findUnique({
        where: { id: userId },
        select: { role: true, bannedAt: true, deletedAt: true },
      });
      if (!current || current.bannedAt || current.deletedAt) throw new Error('no access');
      client.data.userId = userId;
      // Admin dashboard sessions also join a shared room so support pushes
      // (new pending threads, messages) reach every admin, not one assignee.
      if (current.role === 'ADMIN') await client.join('role:ADMIN');
    } catch {
      client.emit('auth_error', { message: 'Invalid or expired session' });
      client.disconnect(true);
      return;
    }
    await client.join(`user:${userId}`);
    this.connections.set(userId, (this.connections.get(userId) ?? 0) + 1);
  }

  handleDisconnect(client: Socket) {
    const userId = client.data.userId as string | undefined;
    if (!userId) return;
    const left = (this.connections.get(userId) ?? 1) - 1;
    if (left <= 0) this.connections.delete(userId);
    else this.connections.set(userId, left);
  }

  isOnline(userId: string) {
    return (this.connections.get(userId) ?? 0) > 0;
  }

  /** Sends [event] to every open connection of [userId]. */
  emitToUser(userId: string, event: string, payload: unknown) {
    try {
      this.server?.to(`user:${userId}`).emit(event, payload);
    } catch (e) {
      // Live push is best-effort; the data is already saved.
      this.logger.warn(`emit ${event} failed: ${e}`);
    }
  }

  /** Sends [event] to every connected dashboard session with role ADMIN
   * (support isn't assigned to one admin — all of them see it live). */
  emitToRole(role: 'ADMIN', event: string, payload: unknown) {
    try {
      this.server?.to(`role:${role}`).emit(event, payload);
    } catch (e) {
      this.logger.warn(`emit ${event} failed: ${e}`);
    }
  }
}
