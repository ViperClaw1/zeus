import { bullConnection } from './push.service';

describe('bullConnection', () => {
  it('parses REDIS_URL with db, credentials and TLS', () => {
    expect(bullConnection('redis://localhost:6379/15')).toMatchObject({ host: 'localhost', port: 6379, db: 15 });
    expect(bullConnection('rediss://u:p%40ss@r.kz:6380')).toMatchObject({
      host: 'r.kz',
      port: 6380,
      db: 0,
      username: 'u',
      password: 'p@ss',
      tls: {},
      maxRetriesPerRequest: null,
    });
  });
});
