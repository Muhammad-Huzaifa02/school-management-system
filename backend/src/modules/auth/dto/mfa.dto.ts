import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, Length, Matches } from 'class-validator';

export class MfaVerifyDto {
  @ApiProperty({ example: '123456', description: '6-digit TOTP code from authenticator app' })
  @IsString()
  @IsNotEmpty()
  @Length(6, 6)
  @Matches(/^\d{6}$/, { message: 'MFA code must be exactly 6 numeric digits' })
  code: string;
}

export class MfaEnableDto extends MfaVerifyDto {
  @ApiProperty({ example: 'JBSWY3DPEHPK3PXP', description: 'TOTP secret key generated during setup' })
  @IsString()
  @IsNotEmpty()
  secret: string;
}
