import { Global, Module } from '@nestjs/common';
import { ConfigController, HealthController } from './config.controller';
import { SettingsService } from './settings.service';

@Global()
@Module({
  controllers: [ConfigController, HealthController],
  providers: [SettingsService],
  exports: [SettingsService],
})
export class PlatformConfigModule {}
