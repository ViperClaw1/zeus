import { Body, Controller, HttpCode, Post } from '@nestjs/common';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { AdminStationsService, type AdminStation } from './admin-stations.service';
import { TariffChangeDto } from './dto/tariff-change.dto';

/** Spec admin-panel «Тарифы»: one price for the chosen stations. The table itself is `GET /admin/stations`. */
@Controller('admin/tariffs')
@Roles('admin')
export class AdminTariffsController {
  constructor(private readonly stations: AdminStationsService) {}

  @Post()
  @HttpCode(200)
  change(@CurrentUser() admin: AuthUser, @Body() body: TariffChangeDto): Promise<AdminStation[]> {
    return this.stations.setPrice(admin.id, body.stationIds, body.pricePerKwh);
  }
}
