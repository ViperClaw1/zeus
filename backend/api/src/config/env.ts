/** Validated runtime config. The API refuses to start with a bad env. */
export interface Env {
  nodeEnv: string;
  port: number;
  databaseUrl: string;
  redisUrl: string;
  jwtAccessSecret: string;
  /** SMS is not sent; the code is always 000000 (ADR-0014). */
  otpTestMode: boolean;
  /**
   * App Store / Google Play review account: this one number logs in with 000000, no SMS, no OTP limits,
   * as a client only. Allowed in production (ADR-0014).
   */
  otpReviewPhone: string | undefined;
  corsOrigins: string[];
  /** Admin refresh cookie `zeus_rt` (ADR-0015): path as the browser sees it, behind the proxy prefix. */
  authCookie: { path: string; secure: boolean };
  /** Station photos; `undefined` → uploads answer 503 (required in production). */
  s3: S3Env | undefined;
  /** Push via FCM HTTP v1 (service account); `undefined` → the fake provider only logs. */
  fcm: FcmEnv | undefined;
  /** Card top-ups; `undefined` → POST /wallet/topups answers 503. `fake` — dev/staging only (ADR-0018). */
  acquirer: 'fake' | undefined;
  /** IPs Kaspi calls GET /payments/kaspi from (protocol: 194.187.247.152); empty → every call is 403. */
  kaspiAllowedIps: string[];
  /** Fiscal receipts; `undefined` → none issued (paid sessions wait). `fake` — dev/staging only (ADR-0019). */
  fiscal: 'fake' | undefined;
  /** The API as clients reach it (`https://<domain>/api` behind Caddy): absolute links the API hands out. */
  publicApiUrl: string;
}

export interface FcmEnv {
  projectId: string;
  clientEmail: string;
  /** PEM; `\n` escapes in the env value are turned into newlines. */
  privateKey: string;
}

export interface S3Env {
  endpoint: string;
  region: string;
  accessKey: string;
  secretKey: string;
  bucket: string;
  /** Base of the URLs stored in `stations.photos`: `${publicUrl}/${key}`. */
  publicUrl: string;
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
    otpReviewPhone: reviewPhone(source['OTP_REVIEW_PHONE']),
    corsOrigins: (source['CORS_ORIGINS'] ?? '')
      .split(',')
      .map((o) => o.trim())
      .filter(Boolean),
    authCookie: {
      path: source['AUTH_COOKIE_PATH'] ?? '/v1/auth',
      secure: source['AUTH_COOKIE_SECURE'] !== 'false',
    },
    s3: loadS3(source),
    fcm: loadFcm(source),
    acquirer: onlyFake('PAYMENTS_ACQUIRER', source['PAYMENTS_ACQUIRER'], 'the acquirer contract (ADR-0018)'),
    kaspiAllowedIps: (source['KASPI_ALLOWED_IPS'] ?? '')
      .split(',')
      .map((ip) => ip.trim())
      .filter(Boolean),
    fiscal: onlyFake('FISCAL_PROVIDER', source['FISCAL_PROVIDER'], 'the fiscal contract (ADR-0019)'),
    publicApiUrl: (source['PUBLIC_API_URL'] ?? `http://localhost:${source['PORT'] ?? 3000}`).replace(/\/$/, ''),
  };

  if (missing.length) throw new Error(`Missing env: ${missing.join(', ')}`);
  if (env.nodeEnv === 'production') assertProduction(env);
  if (!env.otpTestMode) {
    // ponytail: only the fake provider exists until the SMS contract (ADR-0014).
    throw new Error('Real SMS provider is not implemented yet: set OTP_TEST_MODE=true (ADR-0014)');
  }
  return env;
}

function assertProduction(env: Env): void {
  if (env.otpTestMode) throw new Error('OTP_TEST_MODE=true is forbidden in production (ADR-0014)');
  if (env.jwtAccessSecret.length < 32) throw new Error('JWT_ACCESS_SECRET must be >= 32 chars in production');
  if (!env.s3) throw new Error('S3_ENDPOINT, S3_ACCESS_KEY, S3_SECRET_KEY are required in production');
  if (!env.authCookie.secure) throw new Error('AUTH_COOKIE_SECURE=false is forbidden in production (ADR-0015)');
  if (env.acquirer === 'fake') throw new Error('PAYMENTS_ACQUIRER=fake is forbidden in production (ADR-0018)');
  if (env.fiscal === 'fake') throw new Error('FISCAL_PROVIDER=fake is forbidden in production (ADR-0019)');
}

function loadS3(source: NodeJS.ProcessEnv): S3Env | undefined {
  const endpoint = source['S3_ENDPOINT']?.replace(/\/$/, '');
  const accessKey = source['S3_ACCESS_KEY'];
  const secretKey = source['S3_SECRET_KEY'];
  if (!endpoint || !accessKey || !secretKey) return undefined;
  const bucket = source['S3_BUCKET'] ?? 'zeus-media';
  return {
    endpoint,
    region: source['S3_REGION'] ?? 'us-east-1',
    accessKey,
    secretKey,
    bucket,
    publicUrl: (source['S3_PUBLIC_URL'] ?? `${endpoint}/${bucket}`).replace(/\/$/, ''),
  };
}

/** The `Phone` schema (same as `PHONE_PATTERN` in auth): a typo must stop the start, not silently disable the account. */
function reviewPhone(value: string | undefined): string | undefined {
  if (!value) return undefined;
  if (!/^(\+7\d{10}|\+996\d{9})$/.test(value)) throw new Error('OTP_REVIEW_PHONE: expected +7XXXXXXXXXX');
  return value;
}

/** Providers without a contract yet: unset or `fake`, anything else is a typo. */
function onlyFake(name: string, value: string | undefined, until: string): 'fake' | undefined {
  if (!value) return undefined;
  if (value === 'fake') return value;
  throw new Error(`${name}=${value}: only "fake" exists until ${until}`);
}

function loadFcm(source: NodeJS.ProcessEnv): FcmEnv | undefined {
  const [projectId, clientEmail, privateKey] = ['FCM_PROJECT_ID', 'FCM_CLIENT_EMAIL', 'FCM_PRIVATE_KEY'].map(
    (n) => source[n],
  );
  if (!projectId && !clientEmail && !privateKey) return undefined;
  if (!projectId || !clientEmail || !privateKey)
    throw new Error('FCM_PROJECT_ID, FCM_CLIENT_EMAIL and FCM_PRIVATE_KEY go together');
  return { projectId, clientEmail, privateKey: privateKey.replace(/\\n/g, '\n') };
}
