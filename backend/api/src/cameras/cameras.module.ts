import { Module } from '@nestjs/common';
import { AdminCamerasController, MediaAuthController } from './cameras.controller';
import { CamerasRepository } from './cameras.repository';
import { CamerasService } from './cameras.service';

@Module({
  controllers: [AdminCamerasController, MediaAuthController],
  providers: [CamerasService, CamerasRepository],
})
export class CamerasModule {}
