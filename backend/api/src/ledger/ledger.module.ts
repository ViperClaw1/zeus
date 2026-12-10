import { Module } from '@nestjs/common';
import { LedgerService } from './ledger.service';

/** Double-entry ledger (ADR-0007). Import only from money domains (dependency-cruiser `ledger-writers`). */
@Module({ providers: [LedgerService], exports: [LedgerService] })
export class LedgerModule {}
