import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsDateString,
  IsInt,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  Max,
  Min,
} from 'class-validator';

export class CreateSyllabusUnitDto {
  @ApiProperty({ example: 'class-uuid-123' })
  @IsString()
  @IsNotEmpty()
  classId: string;

  @ApiProperty({ example: 'subject-uuid-123' })
  @IsString()
  @IsNotEmpty()
  subjectId: string;

  @ApiProperty({ example: 1 })
  @IsInt()
  @Min(1)
  unitNumber: number;

  @ApiProperty({ example: 'Unit 1: Classical Mechanics & Newton Laws' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiPropertyOptional({ example: 'Covers kinematics, dynamics, and friction laws' })
  @IsOptional()
  @IsString()
  description?: string;

  @ApiPropertyOptional({ example: 6 })
  @IsOptional()
  @IsInt()
  @Min(1)
  estimatedHours?: number;
}

export class CreateLessonPlanDto {
  @ApiProperty({ example: 'class-uuid-123' })
  @IsString()
  @IsNotEmpty()
  classId: string;

  @ApiProperty({ example: 'subject-uuid-123' })
  @IsString()
  @IsNotEmpty()
  subjectId: string;

  @ApiProperty({ example: 'staff-uuid-123' })
  @IsString()
  @IsNotEmpty()
  teacherId: string;

  @ApiProperty({ example: 'Newton\'s Second Law & Momentum Applications' })
  @IsString()
  @IsNotEmpty()
  topicTitle: string;

  @ApiProperty({ example: '2026-11-20' })
  @IsDateString()
  @IsNotEmpty()
  lessonDate: string;

  @ApiProperty({ example: 'Students will solve 3 numerical problems on F=ma' })
  @IsString()
  @IsNotEmpty()
  learningObjectives: string;

  @ApiPropertyOptional({ example: 'Interactive white-board demonstration & group problem solving' })
  @IsOptional()
  @IsString()
  teachingMethodology?: string;

  @ApiPropertyOptional({ example: 'Physics Lab Weights & Spring Balance' })
  @IsOptional()
  @IsString()
  resourcesNeeded?: string;
}

export class SubmitHomeworkDto {
  @ApiProperty({ example: 'hw-uuid-123' })
  @IsString()
  @IsNotEmpty()
  homeworkId: string;

  @ApiProperty({ example: 'student-uuid-123' })
  @IsString()
  @IsNotEmpty()
  studentId: string;

  @ApiPropertyOptional({ example: 'Solved questions 1 through 5 from Chapter 3.' })
  @IsOptional()
  @IsString()
  content?: string;

  @ApiPropertyOptional({ example: 'https://storage.model.edu.pk/hw/submission-104.pdf' })
  @IsOptional()
  @IsString()
  fileUrl?: string;
}

export class EvaluateHomeworkDto {
  @ApiProperty({ example: 'sub-uuid-123' })
  @IsString()
  @IsNotEmpty()
  submissionId: string;

  @ApiProperty({ example: 95.0 })
  @IsNumber()
  @Min(0)
  @Max(100)
  score: number;

  @ApiPropertyOptional({ example: 'Excellent derivation of momentum conservation formula.' })
  @IsOptional()
  @IsString()
  feedback?: string;
}
