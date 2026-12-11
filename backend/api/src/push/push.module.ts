import { Logger, Module } from '@nestjs/common';
import { ENV, Env } from '../config/env';
import { FcmPushProvider } from './providers/fcm.provider';
import { FakePushProvider, PushProvider } from './providers/push.provider';
import { PushController } from './push.controller';
import { PushRepository } from './push.repository';
import { PushService } from './push.service';

@Module({
  controllers: [PushController],
  providers: [
    PushService,
    PushRepository,
    {
      provide: PushProvider,
      inject: [ENV],
      useFactory: (env: Env): PushProvider => {
        if (env.fcm) return new FcmPushProvider(env.fcm);
        if (env.nodeEnv === 'production') new Logger('Push').warn('FCM_* not set: pushes are not sent');
        return new FakePushProvider();
      },
    },
  ],
  exports: [PushService],
})
export class PushModule {}
