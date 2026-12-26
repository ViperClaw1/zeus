import { sign } from 'node:crypto';
import type { FcmEnv } from '../../config/env';
import { type PushMessage, PushProvider } from './push.provider';

const SCOPE = 'https://www.googleapis.com/auth/firebase.messaging';
const TOKEN_URL = 'https://oauth2.googleapis.com/token';
const TIMEOUT_MS = 10_000;

/**
 * FCM HTTP v1 (Android, and iOS through the APNs key in Firebase). Text is not
 * sent: the notification carries localization keys the app ships (ru/kk), so the
 * server needs no user language and FCM sees no text.
 */
export function fcmMessage(token: string, { kind, ...ids }: PushMessage): object {
  const title = `push_${kind}_title`;
  const body = `push_${kind}_body`;
  // FCM data values must be strings; absent ids are left out.
  const data = Object.fromEntries(Object.entries(ids).filter(([, v]) => v));
  return {
    token,
    data: { type: kind, ...data },
    android: { priority: 'high', notification: { title_loc_key: title, body_loc_key: body } },
    apns: { payload: { aps: { alert: { 'title-loc-key': title, 'loc-key': body }, sound: 'default' } } },
  };
}

/** Service-account OAuth (JWT bearer, RS256) by hand: no firebase-admin for one POST. */
export class FcmPushProvider extends PushProvider {
  private access: { token: string; until: number } | undefined;

  constructor(private readonly fcm: FcmEnv) {
    super();
  }

  async send(token: string, msg: PushMessage): Promise<'sent' | 'gone'> {
    const res = await fetch(`https://fcm.googleapis.com/v1/projects/${this.fcm.projectId}/messages:send`, {
      method: 'POST',
      headers: { authorization: `Bearer ${await this.accessToken()}`, 'content-type': 'application/json' },
      body: JSON.stringify({ message: fcmMessage(token, msg) }),
      signal: AbortSignal.timeout(TIMEOUT_MS),
    });
    if (res.ok) return 'sent';
    const text = await res.text();
    // UNREGISTERED (404), or a token FCM does not recognise (400 naming the registration token).
    // Any other 400 is our payload: retrying will not help, but the token must stay.
    if (res.status === 404 || (res.status === 400 && /registration token/i.test(text))) return 'gone';
    if (res.status === 401) this.access = undefined;
    throw new Error(`FCM ${res.status}: ${text.slice(0, 200)}`);
  }

  private async accessToken(): Promise<string> {
    if (this.access && this.access.until > Date.now()) return this.access.token;
    const now = Math.floor(Date.now() / 1000);
    const b64 = (o: object) => Buffer.from(JSON.stringify(o)).toString('base64url');
    const claims = { iss: this.fcm.clientEmail, scope: SCOPE, aud: TOKEN_URL, iat: now, exp: now + 3600 };
    const unsigned = `${b64({ alg: 'RS256', typ: 'JWT' })}.${b64(claims)}`;
    const signature = sign('RSA-SHA256', Buffer.from(unsigned), this.fcm.privateKey).toString('base64url');
    const res = await fetch(TOKEN_URL, {
      method: 'POST',
      body: new URLSearchParams({
        grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
        assertion: `${unsigned}.${signature}`,
      }),
      signal: AbortSignal.timeout(TIMEOUT_MS),
    });
    if (!res.ok) throw new Error(`Google OAuth ${res.status}`);
    const { access_token, expires_in } = (await res.json()) as { access_token: string; expires_in: number };
    this.access = { token: access_token, until: Date.now() + (expires_in - 60) * 1000 };
    return access_token;
  }
}
