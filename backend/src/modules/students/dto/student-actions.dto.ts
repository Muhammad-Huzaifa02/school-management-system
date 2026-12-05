import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsBoolean,
  IsEmail,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  Max,
  Min,
} from 'class-validator';

export class CreateInquiryDto {
  @ApiProperty({ example: 'Muhammad Ali' })
  @IsString()
  @IsNotEmpty()
  applicantName: string;

  @ApiProperty({ example: 'Usman Ali' })
  @IsString()
  @IsNotEmpty()
  parentName: string;

  @ApiProperty({ example: '+92 300 1234567' })
  @IsString()
  @IsNotEmpty()
  phone: string;

  @ApiPropertyOptional({ example: 'usman@gmail.com' })
  @IsOptional()
  @IsEmail()
  email?: string;

  @ApiProperty({ example: 9 })
  @IsInt()
  @Min(1)
  @Max(12)
  targetGrade: number;

  @ApiPropertyOptional({ example: 'Seeking admission for Grade 9 Science stream' })
  @IsOptional()
  @IsString()
  remarks?: string;
}

export class PromoteStudentDto {
  @ApiProperty({ example: 'class-uuid-target' })
  @IsString()
  @IsNotEmpty()
  targetClassId: string;

  @ApiPropertyOptional({ example: 'sec-uuid-target' })
  @IsOptional()
  @IsString()
  targetSectionId?: string;

  @ApiProperty({ example: '2027-2028' })
  @IsString()
  @IsNotEmpty()
  academicSession: string;
}

export class VerifyDocumentDto {
  @ApiProperty({ example: 'doc-uuid-123' })
  @IsString()
  @IsNotEmpty()
  documentId: string;

  @ApiProperty({ example: true })
  @IsBoolean()
  isVerified: boolean;
}
