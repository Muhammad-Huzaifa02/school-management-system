import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsDateString,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  Max,
  Min,
} from 'class-validator';

export class CreateFeeCategoryDto {
  @ApiProperty({ example: 'TUITION' })
  @IsString()
  @IsNotEmpty()
  code: string;

  @ApiProperty({ example: 'Tuition Fee' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiProperty({ example: 4500.0 })
  @IsNumber()
  @Min(0)
  defaultAmount: number;

  @ApiPropertyOptional({ example: 'Monthly academic tuition charges' })
  @IsOptional()
  @IsString()
  description?: string;
}

export class CreateFeeConcessionDto {
  @ApiProperty({ example: 'student-uuid-123' })
  @IsString()
  @IsNotEmpty()
  studentId: string;

  @ApiProperty({ example: 'MERIT' })
  @IsString()
  @IsNotEmpty()
  concessionType: string;

  @ApiProperty({ example: 50.0 })
  @IsNumber()
  @Min(0)
  @Max(100)
  percentage: number;

  @ApiProperty({ example: 'Top 3 rank holder in annual exams' })
  @IsString()
  @IsNotEmpty()
  reason: string;
}

export class BatchGenerateChallansDto {
  @ApiProperty({ example: 'class-uuid-123' })
  @IsString()
  @IsNotEmpty()
  classId: string;

  @ApiProperty({ example: '2026-11' })
  @IsString()
  @IsNotEmpty()
  billingMonth: string;

  @ApiProperty({ example: '2026-11-10' })
  @IsDateString()
  @IsNotEmpty()
  dueDate: string;
}
