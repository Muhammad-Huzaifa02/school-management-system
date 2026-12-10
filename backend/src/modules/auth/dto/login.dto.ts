import { IsNotEmpty, IsOptional, IsString, MinLength } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class LoginDto {
  @ApiProperty({
    example: 'principal@sss.edu.pk',
    description: 'Identifier: Email Address, CNIC Number, Admission Number, or Employee Code',
  })
  @IsString()
  @IsNotEmpty()
  identifier: string;

  @ApiProperty({ example: 'Admin@123' })
  @IsString()
  @IsNotEmpty()
  @MinLength(6)
  password: string;

  @ApiPropertyOptional({ example: '123456', description: 'Optional 6-digit TOTP MFA code' })
  @IsOptional()
  @IsString()
  mfaCode?: string;
}
