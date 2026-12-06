import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsBoolean,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  Max,
  Min,
} from 'class-validator';

export class CreatePeriodConfigDto {
  @ApiProperty({ example: 1 })
  @IsInt()
  @Min(1)
  @Max(12)
  periodNumber: number;

  @ApiProperty({ example: 'Period 1' })
  @IsString()
  @IsNotEmpty()
  periodName: string;

  @ApiProperty({ example: '08:00' })
  @IsString()
  @IsNotEmpty()
  startTime: string;

  @ApiProperty({ example: '08:45' })
  @IsString()
  @IsNotEmpty()
  endTime: string;

  @ApiPropertyOptional({ example: false })
  @IsOptional()
  @IsBoolean()
  isBreak?: boolean;
}

export class CreateTimetableSlotDto {
  @ApiProperty({ example: 'class-uuid-123' })
  @IsString()
  @IsNotEmpty()
  classId: string;

  @ApiPropertyOptional({ example: 'sec-uuid-123' })
  @IsOptional()
  @IsString()
  sectionId?: string;

  @ApiProperty({ example: 'sub-uuid-123' })
  @IsString()
  @IsNotEmpty()
  subjectId: string;

  @ApiProperty({ example: 'teacher-staff-uuid-123' })
  @IsString()
  @IsNotEmpty()
  teacherId: string;

  @ApiProperty({ example: 1, description: '1 = Monday, 6 = Saturday' })
  @IsInt()
  @Min(1)
  @Max(6)
  dayOfWeek: number;

  @ApiProperty({ example: 1 })
  @IsInt()
  @Min(1)
  @Max(12)
  periodNumber: number;

  @ApiProperty({ example: 'Room 12 (Science Block)' })
  @IsString()
  @IsNotEmpty()
  roomNumber: string;
}
