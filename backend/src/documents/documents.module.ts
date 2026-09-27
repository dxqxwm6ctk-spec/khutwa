import { Module } from '@nestjs/common';
import { AdminDocumentsController, DocumentDownloadController, MyDocumentsController } from './documents.controller';
import { DocumentsService } from './documents.service';

@Module({
  controllers: [MyDocumentsController, AdminDocumentsController, DocumentDownloadController],
  providers: [DocumentsService],
})
export class DocumentsModule {}
