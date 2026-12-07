import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsArray,
  IsBoolean,
  IsDateString,
  IsInt,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  Max,
  Min,
  ValidateNested,
} from 'class-validator';
import { Type } from 'class-transformer';

export class CreateExamScheduleDto {
  @ApiProperty({ example: 'Mid-Term Examination 2026' })
  @IsString()
  @IsNotEmpty()
  term: string;

  @ApiPropertyOptional({ example: '2026-2027' })
  @IsOptional()
  @IsString()
  academicYear?: string;

  @ApiProperty({ example: 'class-uuid-123' })
  @IsString()
  @IsNotEmpty()
  classId: string;

  @ApiProperty({ example: 'subject-uuid-123' })
  @IsString()
  @IsNotEmpty()
  subjectId: string;

  @ApiPropertyOptional({ example: 'staff-invigilator-uuid-123' })
  @IsOptional()
  @IsString()
  invigilatorId?: string;

  @ApiProperty({ example: '2026-11-25' })
  @IsDateString()
  @IsNotEmpty()
  examDate: string;

  @ApiPropertyOptional({ example: '09:00 AM - 12:00 PM' })
  @IsOptional()
  @IsString()
  timeSlot?: string;

  @ApiPropertyOptional({ example: 75 })
  @IsOptional()
  @IsInt()
  @Min(10)
  totalMarks?: number;

  @ApiPropertyOptional({ example: 25 })
  @IsOptional()
  @IsInt()
  @Min(5)
  passingMarks?: number;

  @ApiProperty({ example: 'Hall A (Main Block)' })
  @IsString()
  @IsNotEmpty()
  roomHall: string;
}

export class RecordStudentMarkItemDto {
  @ApiProperty({ example: 'student-uuid-123' })
  @IsString()
  @IsNotEmpty()
  studentId: string;

  @ApiProperty({ example: 68.5 })
  @IsNumber()
  @Min(0)
  marksObtained: number;

  @ApiPropertyOptional({ example: 'Passed with Distinction in Numericals' })
  @IsOptional()
  @IsString()
  remarks?: string;
}

export class BatchRecordMarksDto {
  @ApiProperty({ example: 'schedule-uuid-123' })
  @IsString()
  @IsNotEmpty()
  scheduleId: string;

  @ApiProperty({ type: [RecordStudentMarkItemDto] })
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => RecordStudentMarkItemDto)
  records: RecordStudentMarkItemDto[];
}

export class LockTermResultsDto {
  @ApiProperty({ example: 'Mid-Term Examination 2026' })
  @IsString()
  @IsNotEmpty()
  term: string;

  @ApiPropertyOptional({ example: '2026-2027' })
  @IsOptional()
  @IsString()
  academicYear?: string;

  @ApiProperty({ example: 'class-uuid-123' })
  @IsString()
  @IsNotEmpty()
  classId: string;

  @ApiPropertyOptional({ example: true })
  @IsOptional()
  @IsBoolean()
  isLocked?: boolean;
}
