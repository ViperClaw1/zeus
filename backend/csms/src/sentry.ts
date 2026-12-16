import * as Sentry from '@sentry/node';

/**
 * Errors to Sentry (architecture §9). The adapter handles station ids and OCPP
 * statuses, nothing personal; still no default PII and no tracing. The same error
 * goes at most once per 10 min: a dead SteVe fails every poll (2 s).
 * Same idea as backend/api/src/common/sentry.ts (separate builds, no shared lib).
 */
export function initSentry(env: NodeJS.ProcessEnv): void {
  const dsn = env['SENTRY_DSN'];
  if (!dsn) return;
  const repeat = throttle(10 * 60_000);
  Sentry.init({
    dsn,
    environment: env['SENTRY_ENVIRONMENT'] ?? env['NODE_ENV'] ?? 'development',
    ...(env['SENTRY_RELEASE'] ? { release: env['SENTRY_RELEASE'] } : {}),
    initialScope: { tags: { service: 'csms' } },
    sendDefaultPii: false,
    beforeSend: (event) => (repeat(event.exception?.values?.[0]?.value ?? event.message ?? '') ? null : event),
  });
}

/** No-op without SENTRY_DSN. */
export const report = (e: unknown): void => void Sentry.captureException(e);

/** true for a key already seen within `windowMs`. */
export function throttle(windowMs: number, now = () => Date.now()): (key: string) => boolean {
  const seen = new Map<string, number>();
  return (key) => {
    const last = seen.get(key);
    if (last !== undefined && now() - last < windowMs) return true;
    if (seen.size > 1000) seen.clear();
    seen.set(key, now());
    return false;
  };
}
