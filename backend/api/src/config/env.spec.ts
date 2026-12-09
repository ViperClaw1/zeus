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

  it('S3: optional outside production, defaults bucket and public URL', () => {
    expect(loadEnv(base).s3).toBeUndefined();
    const s3 = { S3_ENDPOINT: 'http://localhost:9000/', S3_ACCESS_KEY: 'k', S3_SECRET_KEY: 's' };
    expect(loadEnv({ ...base, ...s3 }).s3).toMatchObject({
      bucket: 'zeus-media',
      publicUrl: 'http://localhost:9000/zeus-media',
    });
  });
});
