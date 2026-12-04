import { ApiProperty } from '@nestjs/swagger';
import { IsEmail, IsNotEmpty } from 'class-validator';

export class ForgotPasswordDto {
  @ApiProperty({ example: 'principal@swissscienceschool.edu.pk' })
  @IsEmail()
  @IsNotEmpty()
  email: string;
}
