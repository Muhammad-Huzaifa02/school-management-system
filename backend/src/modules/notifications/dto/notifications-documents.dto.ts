import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsBoolean,
  IsEnum,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  Min,
} from 'class-validator';
import { UserRole, NotificationPriority } from '@prisma/client';

export class BroadcastNotificationDto {
  @ApiProperty({ example: 'Annual Sports Gala Announcement' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiProperty({ example: 'Annual Sports Gala will be held on Friday at 9:00 AM.' })
  @IsString()
  @IsNotEmpty()
  message: string;

  @ApiPropertyOptional({ enum: UserRole, example: UserRole.TEACHER })
  @IsOptional()
  @IsEnum(UserRole)
  targetRole?: UserRole;

  @ApiPropertyOptional({ example: 'usr-uuid-123' })
  @IsOptional()
  @IsString()
  recipientId?: string;

  @ApiPropertyOptional({ example: 'WHATSAPP', description: 'IN_APP, WHATSAPP, EMAIL, SMS' })
  @IsOptional()
  @IsString()
  channel?: string;

  @ApiPropertyOptional({ enum: NotificationPriority, example: NotificationPriority.NORMAL })
  @IsOptional()
  @IsEnum(NotificationPriority)
  priority?: NotificationPriority;
}

export class UploadDocumentDto {
  @ApiProperty({ example: 'admission-guidelines-2026.pdf' })
  @IsString()
  @IsNotEmpty()
  fileName: string;

  @ApiProperty({ example: 1048576, description: 'Size in bytes' })
  @IsInt()
  @Min(1)
  fileSize: number;

  @ApiProperty({ example: 'application/pdf' })
  @IsString()
  @IsNotEmpty()
  mimeType: string;

  @ApiPropertyOptional({ example: false })
  @IsOptional()
  @IsBoolean()
  isPublic?: boolean;
}
