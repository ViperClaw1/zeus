import { Injectable, Logger } from '@nestjs/common';

/** What happened; the app maps it to `push_<kind>_title` / `push_<kind>_body` strings (ru/kk). */
export type PushKind =
  | 'charging_started'
  | 'charging_completed'
  | 'charging_low_balance'
  | 'charging_failed'
  | 'support_reply'
  | 'payment_failed'
  | 'station_offline';

/** No personal data: FCM is outside KZ, it may get the token, the kind and ids only (CLAUDE.md rule 5). */
export interface PushMessage {
  kind: PushKind;
  sessionId?: string;
  ticketId?: string;
  topupId?: string;
  stationId?: string;
}

/**
 * The only push call. `gone` — the token will never work again (app removed or
 * reinstalled): the caller drops it. Transient errors throw and are retried.
 */
export abstract class PushProvider {
  abstract send(token: string, msg: PushMessage): Promise<'sent' | 'gone'>;
}

/** No FCM credentials (dev, e2e): records what would be sent. Never logs the token. */
@Injectable()
export class FakePushProvider extends PushProvider {
  private readonly logger = new Logger('FakePush');
  readonly sent: { token: string; msg: PushMessage }[] = [];

  async send(token: string, msg: PushMessage): Promise<'sent'> {
    this.sent.push({ token, msg });
    const id = msg.sessionId ?? msg.ticketId ?? msg.topupId ?? msg.stationId ?? '';
    this.logger.log(`push ${msg.kind} for ${id} not sent: no FCM credentials`);
    return 'sent';
  }
}
