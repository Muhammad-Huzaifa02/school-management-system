import { IsNotEmpty, IsString, IsNumber, Min, IsOptional } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class CreateExpenseDto {
  @ApiProperty({ example: 'Science Lab Chemical Reagents & Glassware' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiProperty({ example: 'Academics & Labs' })
  @IsString()
  @IsNotEmpty()
  category: string;

  @ApiProperty({ example: 65000, description: 'Expenses >= 50,000 PKR require Owner approval' })
  @IsNumber()
  @Min(1)
  amount: number;

  @ApiPropertyOptional({ example: 'Annual replenishment of biology and chemistry test kits.' })
  @IsOptional()
  @IsString()
  description?: string;

  @ApiPropertyOptional({ example: 'Lahore Scientific Supplies Corp.' })
  @IsOptional()
  @IsString()
  vendorName?: string;

  @ApiPropertyOptional({ example: 'INV-2026-881' })
  @IsOptional()
  @IsString()
  receiptNumber?: string;
}
