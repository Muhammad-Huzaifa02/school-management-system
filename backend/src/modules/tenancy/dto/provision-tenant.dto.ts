import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsEmail, IsHexColor, IsNotEmpty, IsOptional, IsString, Matches, MaxLength, MinLength } from 'class-validator';

export class ProvisionTenantDto {
  @ApiProperty({ example: 'swiss-science', description: 'Unique lowercase tenant slug' })
  @IsString()
  @Matches(/^[a-z0-9][a-z0-9-]{1,38}[a-z0-9]$/, {
    message: 'slug must be 3-40 lowercase alphanumeric characters or hyphens.',
  })
  slug: string;

  @ApiProperty({ example: 'Swiss Science School' })
  @IsString()
  @IsNotEmpty()
  @MinLength(3)
  @MaxLength(160)
  schoolName: string;

  @ApiProperty({ example: 'SSS-MAIN-01' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(32)
  campusCode: string;

  @ApiPropertyOptional({ example: 'Autonomous AI-Powered School Management System' })
  @IsOptional()
  @IsString()
  @MaxLength(200)
  tagline?: string;

  @ApiPropertyOptional({ example: '#1E3A8A' })
  @IsOptional()
  @IsHexColor()
  primaryColorHex?: string;

  @ApiPropertyOptional({ example: 'PKR' })
  @IsOptional()
  @IsString()
  @MaxLength(8)
  currencyCode?: string;

  @ApiPropertyOptional({ example: 'Asia/Karachi' })
  @IsOptional()
  @IsString()
  @MaxLength(64)
  timezone?: string;

  @ApiPropertyOptional({ example: 'info@swissscienceschool.edu.pk' })
  @IsOptional()
  @IsEmail()
  contactEmail?: string;

  @ApiPropertyOptional({ example: '+92 42 0000000' })
  @IsOptional()
  @IsString()
  contactPhone?: string;

  @ApiPropertyOptional({ example: 'Main Campus' })
  @IsOptional()
  @IsString()
  address?: string;

  @ApiPropertyOptional({ example: 'ENTERPRISE' })
  @IsOptional()
  @IsString()
  planCode?: string;
}
