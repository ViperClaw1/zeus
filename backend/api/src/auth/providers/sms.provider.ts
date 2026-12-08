import { Injectable, Logger } from '@nestjs/common';

/** ADR-0014: the only external SMS call. Real KZ provider comes after the contract. */
export abstract class SmsProvider {
  abstract send(phone: string, text: string): Promise<void>;
}

/** OTP_TEST_MODE: nothing is sent. Never logs the phone (PII). */
@Injectable()
export class FakeSmsProvider extends SmsProvider {
  private readonly logger = new Logger('FakeSms');

  async send(): Promise<void> {
    this.logger.log('OTP_TEST_MODE: SMS not sent, code is 000000');
  }
}
