import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsArray,
  IsEnum,
  IsNotEmpty,
  IsOptional,
  IsString,
  ValidateNested,
} from 'class-validator';
import { Type } from 'class-transformer';
import { AttendanceStatus } from '@prisma/client';

export class StudentAttendanceItemDto {
  @ApiProperty({ example: 'student-uuid-123' })
  @IsString()
  @IsNotEmpty()
  studentId: string;

  @ApiProperty({ enum: AttendanceStatus, example: AttendanceStatus.PRESENT })
  @IsEnum(AttendanceStatus)
  status: AttendanceStatus;

  @ApiPropertyOptional({ example: 'Arrived at 08:15 AM' })
  @IsOptional()
  @IsString()
  remarks?: string;
}

export class BatchStudentAttendanceDto {
  @ApiProperty({ example: 'class-uuid-123' })
  @IsString()
  @IsNotEmpty()
  classId: string;

  @ApiProperty({ example: 'sec-uuid-123' })
  @IsString()
  @IsNotEmpty()
  sectionId: string;

  @ApiProperty({ example: '2026-11-20' })
  @IsString()
  @IsNotEmpty()
  date: string;

  @ApiProperty({ type: [StudentAttendanceItemDto] })
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => StudentAttendanceItemDto)
  records: StudentAttendanceItemDto[];
}

export class StaffAttendanceItemDto {
  @ApiProperty({ example: 'staff-uuid-123' })
  @IsString()
  @IsNotEmpty()
  staffId: string;

  @ApiProperty({ enum: AttendanceStatus, example: AttendanceStatus.PRESENT })
  @IsEnum(AttendanceStatus)
  status: AttendanceStatus;

  @ApiPropertyOptional({ example: '07:45 AM' })
  @IsOptional()
  @IsString()
  checkInTime?: string;

  @ApiPropertyOptional({ example: '02:15 PM' })
  @IsOptional()
  @IsString()
  checkOutTime?: string;

  @ApiPropertyOptional({ example: 'Duty on main entrance gate' })
  @IsOptional()
  @IsString()
  remarks?: string;
}

export class BatchStaffAttendanceDto {
  @ApiProperty({ example: '2026-11-20' })
  @IsString()
  @IsNotEmpty()
  date: string;

  @ApiProperty({ type: [StaffAttendanceItemDto] })
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => StaffAttendanceItemDto)
  records: StaffAttendanceItemDto[];
}

export class RequestAttendanceCorrectionDto {
  @ApiPropertyOptional({ example: 'student-uuid-123' })
  @IsOptional()
  @IsString()
  studentId?: string;

  @ApiPropertyOptional({ example: 'staff-uuid-123' })
  @IsOptional()
  @IsString()
  staffId?: string;

  @ApiProperty({ example: '2026-11-18' })
  @IsString()
  @IsNotEmpty()
  attendanceDate: string;

  @ApiProperty({ enum: AttendanceStatus, example: AttendanceStatus.PRESENT })
  @IsEnum(AttendanceStatus)
  requestedStatus: AttendanceStatus;

  @ApiProperty({ example: 'Biometric device sensor glitch at morning gate' })
  @IsString()
  @IsNotEmpty()
  reason: string;
}
