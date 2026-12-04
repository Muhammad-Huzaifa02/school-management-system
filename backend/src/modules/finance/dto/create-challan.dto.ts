import { IsNotEmpty, IsString, IsNumber, Min, IsOptional } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class CreateChallanDto {
  @ApiProperty({ example: 'uuid-student-id' })
  @IsString()
  @IsNotEmpty()
  studentId: string;

  @ApiProperty({ example: 'March 2026' })
  @IsString()
  @IsNotEmpty()
  billingMonth: string;

  @ApiProperty({ example: '2026-03-10' })
  @IsString()
  @IsNotEmpty()
  dueDate: string;

  @ApiProperty({ example: 4500 })
  @IsNumber()
  @Min(0)
  tuitionFee: number;

  @ApiPropertyOptional({ example: 500 })
  @IsOptional()
  @IsNumber()
  @Min(0)
  labCharges?: number;

  @ApiPropertyOptional({ example: 300 })
  @IsOptional()
  @IsNumber()
  @Min(0)
  libraryCharges?: number;

  @ApiPropertyOptional({ example: 1200 })
  @IsOptional()
  @IsNumber()
  @Min(0)
  transportFee?: number;

  @ApiPropertyOptional({ example: 0 })
  @IsOptional()
  @IsNumber()
  @Min(0)
  arrears?: number;

  @ApiPropertyOptional({ example: 300 })
  @IsOptional()
  @IsNumber()
  @Min(0)
  lateFine?: number;
}
