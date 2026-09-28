import {
  CanActivate,
  createParamDecorator,
  ExecutionContext,
  ForbiddenException,
  Injectable,
  SetMetadata,
  UnauthorizedException,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { JwtService } from '@nestjs/jwt';
import { Role } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

export interface AuthUser {
  id: string;
  role: Role;
  phone: string | null;
}

export const ROLES_KEY = 'roles';
export const Roles = (...roles: Role[]) => SetMetadata(ROLES_KEY, roles);

export const CurrentUser = createParamDecorator(
  (_data: unknown, ctx: ExecutionContext): AuthUser => {
    return ctx.switchToHttp().getRequest().user;
  },
);

@Injectable()
export class JwtAuthGuard implements CanActivate {
  constructor(
    private jwt: JwtService,
    private reflector: Reflector,
    private prisma: PrismaService,
  ) {}

  async canActivate(ctx: ExecutionContext): Promise<boolean> {
    const req = ctx.switchToHttp().getRequest();
    const header: string | undefined = req.headers['authorization'];
    const token = header?.startsWith('Bearer ') ? header.slice(7) : undefined;
    if (!token) throw new UnauthorizedException('Login required');
    try {
      const payload = await this.jwt.verifyAsync(token);
      // Only session tokens authenticate. Other signed tokens (e.g. the
      // short-lived file-download links, which carry a `typ`) must not.
      if (!payload.sub || payload.typ) throw new Error('not a session token');
      req.user = {
        id: payload.sub,
        role: payload.role,
        phone: payload.phone,
      } as AuthUser;
    } catch {
      throw new UnauthorizedException('Invalid or expired session');
    }

    const roles = this.reflector.getAllAndOverride<Role[] | undefined>(
      ROLES_KEY,
      [ctx.getHandler(), ctx.getClass()],
    );
    if (roles?.length && !roles.includes(req.user.role)) {
      throw new ForbiddenException('You do not have access to this resource');
    }
    // A banned/deleted user's access token lives for its whole TTL (2h), so
    // every authenticated request re-checks current status rather than
    // waiting for the token to expire naturally.
    const current = await this.prisma.user.findUnique({
      where: { id: req.user.id },
      select: { role: true, bannedAt: true, deletedAt: true },
    });
    if (!current || current.bannedAt || current.deletedAt) {
      throw new ForbiddenException('This account no longer has access');
    }
    // Dashboard access can be revoked (see AdminService.removeTeamMember);
    // the token's role claim lives for its whole TTL, so admin routes
    // re-check the current role.
    if (roles?.includes(Role.ADMIN) && current.role !== Role.ADMIN) {
      throw new ForbiddenException('You do not have access to this resource');
    }
    return true;
  }
}
