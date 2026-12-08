import { CanActivate, ExecutionContext, HttpStatus, Injectable } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { JwtService } from '@nestjs/jwt';
import type { Role } from '@prisma/client';
import { ProblemException } from '../common/problem';
import { AuthUser, IS_PUBLIC, ROLES } from './auth.decorators';

type Req = { headers: { authorization?: string }; user?: AuthUser };

/** Global: Bearer access JWT `{ sub, role }` → `req.user`. */
@Injectable()
export class JwtAuthGuard implements CanActivate {
  constructor(
    private readonly jwt: JwtService,
    private readonly reflector: Reflector,
  ) {}

  async canActivate(ctx: ExecutionContext): Promise<boolean> {
    const targets = [ctx.getHandler(), ctx.getClass()];
    if (this.reflector.getAllAndOverride<boolean>(IS_PUBLIC, targets)) return true;

    const req = ctx.switchToHttp().getRequest<Req>();
    const [scheme, token] = req.headers.authorization?.split(' ') ?? [];
    if (scheme !== 'Bearer' || !token) throw unauthorized();
    try {
      const payload = await this.jwt.verifyAsync<{ sub: string; role: Role }>(token);
      req.user = { id: payload.sub, role: payload.role };
      return true;
    } catch {
      throw unauthorized();
    }
  }
}

/** Global, after JwtAuthGuard: enforces `@Roles(...)` when present. */
@Injectable()
export class RolesGuard implements CanActivate {
  constructor(private readonly reflector: Reflector) {}

  canActivate(ctx: ExecutionContext): boolean {
    const roles = this.reflector.getAllAndOverride<Role[] | undefined>(ROLES, [ctx.getHandler(), ctx.getClass()]);
    if (!roles) return true;
    const user = ctx.switchToHttp().getRequest<Req>().user;
    if (user && roles.includes(user.role)) return true;
    throw new ProblemException(HttpStatus.FORBIDDEN, 'role_mismatch');
  }
}

const unauthorized = () => new ProblemException(HttpStatus.UNAUTHORIZED, 'unauthorized');
