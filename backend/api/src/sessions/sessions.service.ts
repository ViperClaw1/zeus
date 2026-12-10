import { Injectable, Logger } from '@nestjs/common';
import type { TransactionEvent } from './session-events';
import { SessionsRepository } from './sessions.repository';

@Injectable()
export class SessionsService {
  private readonly logger = new Logger(SessionsService.name);

  constructor(private readonly repo: SessionsRepository) {}

  /** Station-driven transitions; replays match no row (sessions.repository). */
  async onTransactionEvent(e: TransactionEvent): Promise<void> {
    if (e.type === 'MeterValuesReceived') return void (await this.repo.meter(e));
    if (e.type === 'TransactionStopped') return void (await this.repo.stopped(e));
    // No match: started at the station without the app (RFID, local tag), a replay, or the session already failed.
    // TODO(Н5 PR 3b): RemoteStop a transaction whose session failed on timeout.
    if (!(await this.repo.started(e))) this.logger.warn(`no session for ${e.stationId} tx ${e.transactionId}`);
  }
}
