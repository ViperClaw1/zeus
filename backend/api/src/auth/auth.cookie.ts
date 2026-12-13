import { HttpStatus } from '@nestjs/common';
import type { CookieOptions, Request } from 'express';
import { ProblemException } from '../common/problem';
import type { Env } from '../config/env';
import { REFRESH_TTL_MS } from './auth.service';

/** Admin refresh token cookie (ADR-0015). */
export const REFRESH_COOKIE = 'zeus_rt';

/** Reads one cookie from the `Cookie` header; no cookie-parser (ADR-0015). */
export function readCookie(header: string | undefined, name: string): string | undefined {
  for (const part of (header ?? '').split(';')) {
    const eq = part.indexOf('=');
    if (eq < 0 || part.slice(0, eq).trim() !== name) continue;
    const value = part.slice(eq + 1).trim();
    return value.length > 1 && value.startsWith('"') && value.endsWith('"') ? value.slice(1, -1) : value;
  }
  return undefined;
}

export function refreshCookieOptions(env: Env, maxAgeMs = REFRESH_TTL_MS): CookieOptions {
  return {
    httpOnly: true,
    secure: env.authCookie.secure,
    sameSite: 'strict',
    path: env.authCookie.path,
    maxAge: maxAgeMs,
  };
}

/** CSRF guard for cookie-authenticated requests: Origin must be ours or listed in CORS_ORIGINS. */
export function assertCookieOrigin(req: Request, env: Env): void {
  const origin = req.get('origin');
  const own = `${req.protocol}://${req.get('host')}`;
  if (!origin || (origin !== own && !env.corsOrigins.includes(origin))) {
    throw new ProblemException(HttpStatus.FORBIDDEN, 'origin_forbidden');
  }
}
