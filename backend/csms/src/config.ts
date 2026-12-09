/** Validated runtime config. The adapter refuses to start with a bad env. */
export interface Config {
  redisUrl: string;
  steveApiUrl: string;
  steveApiUser: string;
  steveApiPassword: string;
  /** Read-only MariaDB user: connector statuses with vendor error codes. */
  steveDbUrl: string;
  pollMs: number;
  healthPort: number;
}

export function loadConfig(source: NodeJS.ProcessEnv): Config {
  const missing: string[] = [];
  const req = (name: string): string => {
    const value = source[name];
    if (!value) missing.push(name);
    return value ?? '';
  };
  const config: Config = {
    redisUrl: req('REDIS_URL'),
    steveApiUrl: req('STEVE_API_URL').replace(/\/$/, ''),
    steveApiUser: req('STEVE_API_USER'),
    steveApiPassword: req('STEVE_API_PASSWORD'),
    steveDbUrl: req('STEVE_DB_URL'),
    pollMs: Number(source['CSMS_POLL_MS'] ?? 2000),
    healthPort: Number(source['CSMS_HEALTH_PORT'] ?? 8181),
  };
  if (missing.length) throw new Error(`Missing env: ${missing.join(', ')}`);
  return config;
}
