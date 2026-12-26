import { loadEnv } from './env';

const base = {
  DATABASE_URL: 'postgresql://x',
  REDIS_URL: 'redis://x',
  JWT_ACCESS_SECRET: 'dev',
  OTP_TEST_MODE: 'true',
};

describe('loadEnv', () => {
  it('parses a valid dev env', () => {
    const env = loadEnv({ ...base, CORS_ORIGINS: 'http://a, http://b' });
    expect(env.port).toBe(3000);
    expect(env.otpTestMode).toBe(true);
    expect(env.corsOrigins).toEqual(['http://a', 'http://b']);
  });

  it('names every missing variable', () => {
    expect(() => loadEnv({ OTP_TEST_MODE: 'true' })).toThrow('Missing env: DATABASE_URL, REDIS_URL, JWT_ACCESS_SECRET');
  });

  it('forbids test OTP and weak secrets in production', () => {
    expect(() => loadEnv({ ...base, NODE_ENV: 'production' })).toThrow(/OTP_TEST_MODE/);
    expect(() => loadEnv({ ...base, NODE_ENV: 'production', OTP_TEST_MODE: 'false' })).toThrow(/JWT_ACCESS_SECRET/);
  });

  it('auth cookie: Secure by default, insecure forbidden in production', () => {
    expect(loadEnv(base).authCookie).toEqual({ path: '/v1/auth', secure: true });
    expect(loadEnv({ ...base, AUTH_COOKIE_PATH: '/api/v1/auth', AUTH_COOKIE_SECURE: 'false' }).authCookie).toEqual({
      path: '/api/v1/auth',
      secure: false,
    });
    const prod = {
      ...base,
      NODE_ENV: 'production',
      OTP_TEST_MODE: 'false',
      JWT_ACCESS_SECRET: 'x'.repeat(32),
      S3_ENDPOINT: 'http://s3',
      S3_ACCESS_KEY: 'k',
      S3_SECRET_KEY: 's',
      AUTH_COOKIE_SECURE: 'false',
    };
    expect(() => loadEnv(prod)).toThrow(/AUTH_COOKIE_SECURE/);
  });

  it('acquirer: none by default, fake only outside production, unknown refused', () => {
    expect(loadEnv(base).acquirer).toBeUndefined();
    expect(loadEnv({ ...base, PAYMENTS_ACQUIRER: 'fake' }).acquirer).toBe('fake');
    expect(() => loadEnv({ ...base, PAYMENTS_ACQUIRER: 'halyk' })).toThrow(/PAYMENTS_ACQUIRER=halyk/);
    const prod = {
      ...base,
      NODE_ENV: 'production',
      OTP_TEST_MODE: 'false',
      JWT_ACCESS_SECRET: 'x'.repeat(32),
      S3_ENDPOINT: 'http://s3',
      S3_ACCESS_KEY: 'k',
      S3_SECRET_KEY: 's',
      PAYMENTS_ACQUIRER: 'fake',
    };
    expect(() => loadEnv(prod)).toThrow(/PAYMENTS_ACQUIRER=fake/);
    expect(() => loadEnv({ ...prod, PAYMENTS_ACQUIRER: undefined, FISCAL_PROVIDER: 'fake' })).toThrow(
      /FISCAL_PROVIDER=fake/,
    );
  });

  it('fiscal: none by default, fake outside production, unknown refused; public API URL defaults to localhost', () => {
    expect(loadEnv(base).fiscal).toBeUndefined();
    expect(loadEnv({ ...base, FISCAL_PROVIDER: 'fake' }).fiscal).toBe('fake');
    expect(() => loadEnv({ ...base, FISCAL_PROVIDER: 'webkassa' })).toThrow(/FISCAL_PROVIDER=webkassa/);
    expect(loadEnv(base).publicApiUrl).toBe('http://localhost:3000');
    expect(loadEnv({ ...base, PUBLIC_API_URL: 'https://zeus.kz/api/' }).publicApiUrl).toBe('https://zeus.kz/api');
  });

  it('review phone: optional, validated, the only fixed code allowed in production', () => {
    expect(loadEnv(base).otpReviewPhone).toBeUndefined();
    expect(loadEnv({ ...base, OTP_REVIEW_PHONE: '+77009990000' }).otpReviewPhone).toBe('+77009990000');
    expect(() => loadEnv({ ...base, OTP_REVIEW_PHONE: '87009990000' })).toThrow(/OTP_REVIEW_PHONE/);
    const prod = {
      ...base,
      NODE_ENV: 'production',
      OTP_TEST_MODE: 'false',
      JWT_ACCESS_SECRET: 'x'.repeat(32),
      S3_ENDPOINT: 'http://s3',
      S3_ACCESS_KEY: 'k',
      S3_SECRET_KEY: 's',
      OTP_REVIEW_PHONE: '+77009990000',
    };
    // Past every production check; stops only at the missing SMS provider (ADR-0014).
    expect(() => loadEnv(prod)).toThrow(/Real SMS provider/);
  });

  it('S3: optional outside production, defaults bucket and public URL', () => {
    expect(loadEnv(base).s3).toBeUndefined();
    const s3 = { S3_ENDPOINT: 'http://localhost:9000/', S3_ACCESS_KEY: 'k', S3_SECRET_KEY: 's' };
    expect(loadEnv({ ...base, ...s3 }).s3).toMatchObject({
      bucket: 'zeus-media',
      publicUrl: 'http://localhost:9000/zeus-media',
    });
  });
});
