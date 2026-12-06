import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsDateString,
  IsEmail,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  Min,
} from 'class-validator';

export class CreateStaffDto {
  @ApiProperty({ example: 'Dr. Muhammad Naveed' })
  @IsString()
  @IsNotEmpty()
  fullName: string;

  @ApiProperty({ example: 'Senior Physics Faculty' })
  @IsString()
  @IsNotEmpty()
  designation: string;

  @ApiProperty({ example: 'Academics' })
  @IsString()
  @IsNotEmpty()
  department: string;

  @ApiProperty({ example: 'M.Sc Physics (Punjab University), B.Ed' })
  @IsString()
  @IsNotEmpty()
  qualification: string;

  @ApiProperty({ example: '2020-09-01' })
  @IsDateString()
  @IsNotEmpty()
  joiningDate: string;

  @ApiProperty({ example: '+92 300 4445566' })
  @IsString()
  @IsNotEmpty()
  phone: string;

  @ApiProperty({ example: 'm.naveed@model.edu.pk' })
  @IsEmail()
  @IsNotEmpty()
  email: string;

  @ApiProperty({ example: '35202-7654321-1' })
  @IsString()
  @IsNotEmpty()
  cnic: string;

  @ApiProperty({ example: 85000 })
  @IsNumber()
  @Min(0)
  basicSalary: number;

  @ApiPropertyOptional({ example: 'usr-uuid-123' })
  @IsOptional()
  @IsString()
  userId?: string;
}

export class ApplyLeaveDto {
  @ApiProperty({ example: 'staff-uuid-123' })
  @IsString()
  @IsNotEmpty()
  staffId: string;

  @ApiProperty({ example: 'CASUAL' })
  @IsString()
  @IsNotEmpty()
  leaveType: string;

  @ApiProperty({ example: '2026-11-20' })
  @IsDateString()
  @IsNotEmpty()
  startDate: string;

  @ApiProperty({ example: '2026-11-22' })
  @IsDateString()
  @IsNotEmpty()
  endDate: string;

  @ApiProperty({ example: 'Family urgent matters in Faisalabad' })
  @IsString()
  @IsNotEmpty()
  reason: string;
}

export class ProcessPayrollDto {
  @ApiProperty({ example: 'staff-uuid-123' })
  @IsString()
  @IsNotEmpty()
  staffId: string;

  @ApiProperty({ example: '2026-11' })
  @IsString()
  @IsNotEmpty()
  salaryMonth: string;

  @ApiProperty({ example: 85000 })
  @IsNumber()
  @Min(0)
  basicSalary: number;

  @ApiPropertyOptional({ example: 12000 })
  @IsOptional()
  @IsNumber()
  @Min(0)
  allowances?: number;

  @ApiPropertyOptional({ example: 3500 })
  @IsOptional()
  @IsNumber()
  @Min(0)
  deductions?: number;
}
