/** Validated runtime config. The API refuses to start with a bad env. */
export interface Env {
  nodeEnv: string;
  port: number;
  databaseUrl: string;
  redisUrl: string;
  jwtAccessSecret: string;
  /** SMS is not sent; the code is always 000000 (ADR-0014). */
  otpTestMode: boolean;
  corsOrigins: string[];
}

export const ENV = Symbol('ENV');

export function loadEnv(source: NodeJS.ProcessEnv): Env {
  const missing: string[] = [];
  const req = (name: string): string => {
    const value = source[name];
    if (!value) missing.push(name);
    return value ?? '';
  };

  const env: Env = {
    nodeEnv: source['NODE_ENV'] ?? 'development',
    port: Number(source['PORT'] ?? 3000),
    databaseUrl: req('DATABASE_URL'),
    redisUrl: req('REDIS_URL'),
    jwtAccessSecret: req('JWT_ACCESS_SECRET'),
    otpTestMode: source['OTP_TEST_MODE'] === 'true',
    corsOrigins: (source['CORS_ORIGINS'] ?? '')
      .split(',')
      .map((o) => o.trim())
      .filter(Boolean),
  };

  if (missing.length) throw new Error(`Missing env: ${missing.join(', ')}`);
  if (env.nodeEnv === 'production') {
    if (env.otpTestMode) throw new Error('OTP_TEST_MODE=true is forbidden in production (ADR-0014)');
    if (env.jwtAccessSecret.length < 32) throw new Error('JWT_ACCESS_SECRET must be >= 32 chars in production');
  }
  if (!env.otpTestMode) {
    // ponytail: only the fake provider exists until the SMS contract (ADR-0014).
    throw new Error('Real SMS provider is not implemented yet: set OTP_TEST_MODE=true (ADR-0014)');
  }
  return env;
}
