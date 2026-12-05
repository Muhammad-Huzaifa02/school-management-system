import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsBoolean,
  IsDateString,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  Max,
  Min,
} from 'class-validator';

export class CreateAcademicYearDto {
  @ApiProperty({ example: '2026-2027' })
  @IsString()
  @IsNotEmpty()
  yearCode: string;

  @ApiProperty({ example: 'Academic Session 2026-2027' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiProperty({ example: '2026-04-01' })
  @IsDateString()
  @IsNotEmpty()
  startDate: string;

  @ApiProperty({ example: '2027-03-31' })
  @IsDateString()
  @IsNotEmpty()
  endDate: string;

  @ApiPropertyOptional({ example: true })
  @IsOptional()
  @IsBoolean()
  isCurrent?: boolean;
}

export class CreateAcademicTermDto {
  @ApiProperty({ example: 'ay-uuid-123' })
  @IsString()
  @IsNotEmpty()
  academicYearId: string;

  @ApiProperty({ example: 'TERM-1' })
  @IsString()
  @IsNotEmpty()
  termCode: string;

  @ApiProperty({ example: 'First Term' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiProperty({ example: '2026-04-01' })
  @IsDateString()
  @IsNotEmpty()
  startDate: string;

  @ApiProperty({ example: '2026-09-30' })
  @IsDateString()
  @IsNotEmpty()
  endDate: string;

  @ApiPropertyOptional({ example: true })
  @IsOptional()
  @IsBoolean()
  isCurrent?: boolean;
}

export class CreateDepartmentDto {
  @ApiProperty({ example: 'SCIENCE' })
  @IsString()
  @IsNotEmpty()
  code: string;

  @ApiProperty({ example: 'Faculty of Sciences' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiPropertyOptional({ example: 'Department covering Physics, Chemistry, Biology' })
  @IsOptional()
  @IsString()
  description?: string;
}

export class CreateClassDto {
  @ApiProperty({ example: 'Class 10' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiProperty({ example: 10 })
  @IsInt()
  @Min(1)
  @Max(12)
  gradeLevel: number;
}

export class CreateSectionDto {
  @ApiProperty({ example: 'class-uuid-123' })
  @IsString()
  @IsNotEmpty()
  classId: string;

  @ApiProperty({ example: 'A' })
  @IsString()
  @IsNotEmpty()
  name: string;
}

export class CreateSubjectDto {
  @ApiProperty({ example: 'PHY-10' })
  @IsString()
  @IsNotEmpty()
  code: string;

  @ApiProperty({ example: 'Physics' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiPropertyOptional({ example: 'High School Physics Curriculum' })
  @IsOptional()
  @IsString()
  description?: string;
}
