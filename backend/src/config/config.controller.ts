import { Controller, Get } from '@nestjs/common';
import { SettingsService } from './settings.service';

@Controller('config')
export class ConfigController {
  constructor(private settings: SettingsService) {}

  @Get()
  get() {
    return this.settings.publicConfig();
  }
}
