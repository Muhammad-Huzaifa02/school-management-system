import { Module } from '@nestjs/common';
import { AiSentinelController } from './ai-sentinel.controller';
import { AiSentinelService } from './ai-sentinel.service';

@Module({
  controllers: [AiSentinelController],
  providers: [AiSentinelService],
  exports: [AiSentinelService],
})
export class AiSentinelModule {}
