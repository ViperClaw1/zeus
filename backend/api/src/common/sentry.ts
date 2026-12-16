import { ConsoleLogger } from '@nestjs/common';
import * as Sentry from '@sentry/node';
import type { Breadcrumb, ErrorEvent } from '@sentry/node';

/**
 * Errors to Sentry (architecture §9). Sentry is outside Kazakhstan, so nothing
 * personal leaves (CLAUDE.md rule 5): no request bodies, headers, cookies, IPs or
 * query strings, and phones, emails, tax ids, bank accounts and tokens are masked
 * in every string of the event. No tracing — errors only.
 */
export function initSentry(service: string, env: NodeJS.ProcessEnv): boolean {
  const dsn = env['SENTRY_DSN'];
  if (!dsn) return false;
  const throttled = throttle(10 * 60_000);
  Sentry.init({
    dsn,
    environment: env['SENTRY_ENVIRONMENT'] ?? env['NODE_ENV'] ?? 'development',
    ...(env['SENTRY_RELEASE'] ? { release: env['SENTRY_RELEASE'] } : {}),
    initialScope: { tags: { service } },
    sendDefaultPii: false,
    beforeBreadcrumb: (b) => (b.category === 'console' ? null : scrubBreadcrumb(b)), // logs may hold names
    beforeSend: (event) => (throttled(event) ? null : scrub(event)),
  });
  return true;
}

/** Nest logger that also sends every `error` to Sentry: 5xx, stream consumers, background jobs. */
export class SentryLogger extends ConsoleLogger {
  override error(message: unknown, ...rest: unknown[]): void {
    super.error(message, ...rest);
    const context = rest.at(-1);
    Sentry.withScope((scope) => {
      if (typeof context === 'string') scope.setTag('context', context);
      if (message instanceof Error) Sentry.captureException(message);
      else Sentry.captureMessage(String(message), 'error');
    });
  }
}

const MASKS: [RegExp, string][] = [
  [/eyJ[\w-]+\.[\w-]+\.[\w-]+/g, '[jwt]'],
  [/Bearer\s+\S+/gi, 'Bearer [token]'],
  [/[\w.+-]+@[\w-]+(\.[\w-]+)+/g, '[email]'],
  [/(?<![\w-])\+?(?:7\d{10}|996\d{9})(?![\w-])/g, '[phone]'],
  [/\b[A-Z]{2}\d{2}[A-Z0-9]{12,30}\b/g, '[account]'],
  [/(?<![\w-])(?:\d{14}|\d{12})(?![\w-])/g, '[tax-id]'],
];

export const mask = (s: string): string => MASKS.reduce((acc, [re, to]) => acc.replace(re, to), s);

/** Every string in a JSON-like value, masked; objects and arrays copied. */
function deep<T>(value: T): T {
  if (typeof value === 'string') return mask(value) as T;
  if (Array.isArray(value)) return value.map(deep) as T;
  if (value && typeof value === 'object') {
    return Object.fromEntries(Object.entries(value).map(([k, v]) => [k, deep(v)])) as T;
  }
  return value;
}

const pathOf = (url: string | undefined) => url?.split('?')[0];

export function scrub(event: ErrorEvent): ErrorEvent {
  const { request, user, ...rest } = event;
  return {
    ...deep(rest),
    // Method and path only: bodies, headers, cookies, query strings and IPs stay here.
    ...(request ? { request: deep({ method: request.method ?? '', url: pathOf(request.url) ?? '' }) } : {}),
    ...(user?.id ? { user: { id: user.id } } : {}),
  };
}

function scrubBreadcrumb(b: Breadcrumb): Breadcrumb {
  const url = typeof b.data?.['url'] === 'string' ? pathOf(b.data['url']) : undefined;
  return deep({ ...b, ...(b.data ? { data: url ? { ...b.data, url } : b.data } : {}) });
}

/**
 * The same error at most once per `windowMs`: a dead Redis or SteVe repeats it
 * every second and would burn the Sentry quota. Returns true for a repeat to drop.
 */
export function throttle(windowMs: number, now = () => Date.now()): (event: ErrorEvent) => boolean {
  const seen = new Map<string, number>();
  return (event) => {
    const ex = event.exception?.values?.[0];
    const key = ex ? `${ex.type}: ${ex.value}` : (event.message ?? '');
    const last = seen.get(key);
    if (last !== undefined && now() - last < windowMs) return true;
    if (seen.size > 1000) seen.clear();
    seen.set(key, now());
    return false;
  };
}
