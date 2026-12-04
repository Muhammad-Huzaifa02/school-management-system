import { IsNotEmpty, IsString, IsOptional, IsEnum, IsNumber, Min } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Gender, StudentStatus, AdmissionStage } from '@prisma/client';

export class CreateStudentDto {
  @ApiProperty({ example: 'Muhammad Ali' })
  @IsString()
  @IsNotEmpty()
  fullName: string;

  @ApiProperty({ example: 'MALE', enum: Gender })
  @IsEnum(Gender)
  gender: Gender;

  @ApiProperty({ example: '2010-05-15' })
  @IsString()
  @IsNotEmpty()
  dateOfBirth: string;

  @ApiProperty({ example: 'Tariq Mehmood' })
  @IsString()
  @IsNotEmpty()
  guardianName: string;

  @ApiProperty({ example: '0300-1234567' })
  @IsString()
  @IsNotEmpty()
  guardianPhone: string;

  @ApiPropertyOptional({ example: 'tariq@gmail.com' })
  @IsOptional()
  @IsString()
  guardianEmail?: string;

  @ApiProperty({ example: '35201-1234567-1' })
  @IsString()
  @IsNotEmpty()
  guardianCnic: string;

  @ApiProperty({ example: 'House #12, Mall Road, Lahore' })
  @IsString()
  @IsNotEmpty()
  residentialAddress: string;

  @ApiProperty({ example: 'uuid-class-id' })
  @IsString()
  @IsNotEmpty()
  classId: string;

  @ApiPropertyOptional({ example: 'uuid-section-id' })
  @IsOptional()
  @IsString()
  sectionId?: string;

  @ApiPropertyOptional({ example: 4500 })
  @IsOptional()
  @IsNumber()
  @Min(0)
  customTuitionFee?: number;
}
