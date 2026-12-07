import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsBoolean,
  IsDateString,
  IsInt,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  Min,
} from 'class-validator';

export class CreateBookDto {
  @ApiProperty({ example: 'ACC-98421' })
  @IsString()
  @IsNotEmpty()
  accessionNumber: string;

  @ApiProperty({ example: '978-0-123456-47-9' })
  @IsString()
  @IsNotEmpty()
  isbn: string;

  @ApiProperty({ example: 'Fundamentals of Physics (10th Edition)' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiProperty({ example: 'Halliday & Resnick' })
  @IsString()
  @IsNotEmpty()
  author: string;

  @ApiProperty({ example: 'Science' })
  @IsString()
  @IsNotEmpty()
  category: string;

  @ApiProperty({ example: 'Shelf B4 - Row 2' })
  @IsString()
  @IsNotEmpty()
  shelfLocation: string;

  @ApiProperty({ example: 5 })
  @IsInt()
  @Min(1)
  totalCopies: number;
}

export class IssueBookDto {
  @ApiProperty({ example: 'book-uuid-123' })
  @IsString()
  @IsNotEmpty()
  bookId: string;

  @ApiPropertyOptional({ example: 'student-uuid-123' })
  @IsOptional()
  @IsString()
  studentId?: string;

  @ApiPropertyOptional({ example: 'staff-uuid-123' })
  @IsOptional()
  @IsString()
  staffId?: string;

  @ApiProperty({ example: '2026-12-05' })
  @IsDateString()
  @IsNotEmpty()
  dueDate: string;
}

export class ReturnBookDto {
  @ApiProperty({ example: 'issue-uuid-123' })
  @IsString()
  @IsNotEmpty()
  issueRecordId: string;

  @ApiPropertyOptional({ example: false })
  @IsOptional()
  @IsBoolean()
  finePaid?: boolean;
}

export class LogBookLossDto {
  @ApiProperty({ example: 'book-uuid-123' })
  @IsString()
  @IsNotEmpty()
  bookId: string;

  @ApiPropertyOptional({ example: 'student-uuid-123' })
  @IsOptional()
  @IsString()
  studentId?: string;

  @ApiPropertyOptional({ example: 'staff-uuid-123' })
  @IsOptional()
  @IsString()
  staffId?: string;

  @ApiProperty({ example: 'DAMAGED_PAGES' })
  @IsString()
  @IsNotEmpty()
  reason: string;

  @ApiProperty({ example: 1200.0 })
  @IsNumber()
  @Min(0)
  replacementFine: number;
}
