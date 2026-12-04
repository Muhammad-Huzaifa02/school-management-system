import { IsNotEmpty, IsString, IsNumber, Min, IsEnum, IsOptional } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { PaymentMethod } from '@prisma/client';

export class RecordPaymentDto {
  @ApiProperty({ example: 6200 })
  @IsNumber()
  @Min(1)
  amountPaid: number;

  @ApiProperty({ example: 'BANK_DEPOSIT', enum: PaymentMethod })
  @IsEnum(PaymentMethod)
  paymentMethod: PaymentMethod;

  @ApiPropertyOptional({ example: 'NBP-DEP-99412' })
  @IsOptional()
  @IsString()
  transactionReference?: string;

  @ApiPropertyOptional({ example: 'National Bank of Pakistan, Civil Lines Lahore' })
  @IsOptional()
  @IsString()
  bankName?: string;
}
