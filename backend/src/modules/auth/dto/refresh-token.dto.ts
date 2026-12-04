import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, MinLength } from 'class-validator';

export class RefreshTokenDto {
  @ApiProperty({ description: 'Opaque refresh token issued on login or previous refresh' })
  @IsString()
  @IsNotEmpty()
  @MinLength(20)
  refreshToken: string;
}
