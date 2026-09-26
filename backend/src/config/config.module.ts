import { Global, Module } from '@nestjs/common';
import { ConfigController } from './config.controller';
import { SettingsService } from './settings.service';

@Global()
@Module({
  controllers: [ConfigController],
  providers: [SettingsService],
  exports: [SettingsService],
})
export class PlatformConfigModule {}
