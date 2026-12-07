import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsArray,
  IsDateString,
  IsInt,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  Min,
} from 'class-validator';

export class CreateVehicleDto {
  @ApiProperty({ example: 'LES-2026-88' })
  @IsString()
  @IsNotEmpty()
  vehicleNumber: string;

  @ApiPropertyOptional({ example: 45 })
  @IsOptional()
  @IsInt()
  @Min(10)
  capacity?: number;

  @ApiProperty({ example: 'Muhammad Aslam' })
  @IsString()
  @IsNotEmpty()
  driverName: string;

  @ApiProperty({ example: '+92 300 5556677' })
  @IsString()
  @IsNotEmpty()
  driverPhone: string;

  @ApiPropertyOptional({ example: 'LHR-LIC-98421' })
  @IsOptional()
  @IsString()
  driverLicenseNo?: string;

  @ApiPropertyOptional({ example: '35202-5432109-1' })
  @IsOptional()
  @IsString()
  driverCnic?: string;

  @ApiPropertyOptional({ example: '2027-06-30' })
  @IsOptional()
  @IsDateString()
  fitnessExpiry?: string;
}

export class CreateRouteDto {
  @ApiProperty({ example: 1 })
  @IsInt()
  @Min(1)
  routeNumber: number;

  @ApiProperty({ example: 'Route 1 - Gulberg & Model Town Express' })
  @IsString()
  @IsNotEmpty()
  routeName: string;

  @ApiPropertyOptional({ example: 'veh-uuid-123' })
  @IsOptional()
  @IsString()
  vehicleId?: string;

  @ApiProperty({ example: '07:15 AM' })
  @IsString()
  @IsNotEmpty()
  morningTiming: string;

  @ApiProperty({ example: '01:45 PM' })
  @IsString()
  @IsNotEmpty()
  afternoonTiming: string;

  @ApiProperty({ example: ['Main Gate', 'Kalma Chowk', 'Model Town Park'] })
  @IsArray()
  @IsString({ each: true })
  stops: string[];
}

export class AllocateSeatDto {
  @ApiProperty({ example: 'route-uuid-123' })
  @IsString()
  @IsNotEmpty()
  routeId: string;

  @ApiProperty({ example: 'student-uuid-123' })
  @IsString()
  @IsNotEmpty()
  studentId: string;

  @ApiProperty({ example: 'Kalma Chowk' })
  @IsString()
  @IsNotEmpty()
  pickupStop: string;

  @ApiPropertyOptional({ example: 3500.0 })
  @IsOptional()
  @IsNumber()
  @Min(0)
  monthlyFare?: number;
}

export class CreateMaintenanceLogDto {
  @ApiProperty({ example: 'veh-uuid-123' })
  @IsString()
  @IsNotEmpty()
  vehicleId: string;

  @ApiProperty({ example: 'OIL_CHANGE' })
  @IsString()
  @IsNotEmpty()
  serviceType: string;

  @ApiProperty({ example: '2026-11-20' })
  @IsDateString()
  @IsNotEmpty()
  serviceDate: string;

  @ApiProperty({ example: 14500.0 })
  @IsNumber()
  @Min(0)
  costPkr: number;

  @ApiPropertyOptional({ example: 'Shell Auto Care Workshop' })
  @IsOptional()
  @IsString()
  vendorName?: string;
}
