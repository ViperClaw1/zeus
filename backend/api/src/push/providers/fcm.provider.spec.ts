import { generateKeyPairSync, verify } from 'node:crypto';
import { fcmMessage, FcmPushProvider } from './fcm.provider';

const { privateKey, publicKey } = generateKeyPairSync('rsa', { modulusLength: 2048 });
const fcm = {
  projectId: 'zeus-test',
  clientEmail: 'push@zeus-test.iam.gserviceaccount.com',
  privateKey: privateKey.export({ type: 'pkcs8', format: 'pem' }).toString(),
};
const msg = { kind: 'charging_completed' as const, sessionId: 'S1' };

describe('FcmPushProvider', () => {
  const fetchMock = jest.fn();
  beforeEach(() => {
    fetchMock.mockReset();
    global.fetch = fetchMock;
  });

  const oauthOk = () => new Response(JSON.stringify({ access_token: 'AT', expires_in: 3600 }));

  it('signs a service-account JWT, caches the access token, sends loc keys only', async () => {
    fetchMock.mockResolvedValueOnce(oauthOk()).mockResolvedValue(new Response('{}'));
    const p = new FcmPushProvider(fcm);
    expect(await p.send('T1', msg)).toBe('sent');
    expect(await p.send('T2', msg)).toBe('sent');
    expect(fetchMock).toHaveBeenCalledTimes(3); // one OAuth exchange for two sends

    const assertion = new URLSearchParams(String(fetchMock.mock.calls[0][1].body)).get('assertion')!;
    const [h, c, sig] = assertion.split('.');
    expect(verify('RSA-SHA256', Buffer.from(`${h}.${c}`), publicKey, Buffer.from(sig!, 'base64url'))).toBe(true);
    expect(JSON.parse(Buffer.from(c!, 'base64url').toString())).toMatchObject({ iss: fcm.clientEmail });

    const [url, init] = fetchMock.mock.calls[1];
    expect(url).toBe('https://fcm.googleapis.com/v1/projects/zeus-test/messages:send');
    expect(init.headers.authorization).toBe('Bearer AT');
    expect(JSON.parse(init.body)).toEqual({ message: fcmMessage('T1', msg) });
  });

  it('a dead token is gone; other errors throw for a retry and keep the token', async () => {
    const p = new FcmPushProvider(fcm);
    fetchMock.mockResolvedValueOnce(oauthOk()).mockResolvedValueOnce(new Response('UNREGISTERED', { status: 404 }));
    expect(await p.send('T', msg)).toBe('gone');
    fetchMock.mockResolvedValueOnce(
      new Response('The registration token is not a valid FCM registration token', { status: 400 }),
    );
    expect(await p.send('T', msg)).toBe('gone');
    fetchMock.mockResolvedValueOnce(new Response('quota', { status: 429 }));
    await expect(p.send('T', msg)).rejects.toThrow('FCM 429');
    fetchMock.mockResolvedValueOnce(new Response('bad field', { status: 400 }));
    await expect(p.send('T', msg)).rejects.toThrow('FCM 400');
  });

  it('message has no text, only localization keys and ids', () => {
    const m = JSON.stringify(fcmMessage('T', msg));
    expect(m).toContain('push_charging_completed_title');
    expect(m).not.toMatch(/"(title|body)":/);
    expect(fcmMessage('T', { kind: 'support_reply', ticketId: 'K1' })).toMatchObject({
      data: { type: 'support_reply', ticketId: 'K1' },
    });
    expect(JSON.stringify(fcmMessage('T', { kind: 'support_reply', ticketId: 'K1' }))).not.toContain('sessionId');
  });
});
