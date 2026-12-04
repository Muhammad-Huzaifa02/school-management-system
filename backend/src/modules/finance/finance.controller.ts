import { Controller, Get, Post, Patch, Param, Body, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { FinanceService } from './finance.service';
import { CreateChallanDto } from './dto/create-challan.dto';
import { RecordPaymentDto } from './dto/record-payment.dto';
import { CreateExpenseDto } from './dto/create-expense.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole, ChallanStatus } from '@prisma/client';

@ApiTags('Finance & Fee Challans')
@Controller('finance')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth()
export class FinanceController {
  constructor(private readonly financeService: FinanceService) {}

  @Get('challans')
  @Roles(
    UserRole.OWNER,
    UserRole.PRINCIPAL,
    UserRole.ACCOUNTANT,
    UserRole.AUDITOR,
    UserRole.STUDENT,
    UserRole.PARENT,
  )
  @RequirePermissions(Permission.FINANCE_CHALLAN_READ)
  @ApiOperation({ summary: 'List student fee challans with status, month or search filter' })
  async findAllChallans(
    @Query('status') status?: ChallanStatus,
    @Query('billingMonth') billingMonth?: string,
    @Query('search') search?: string,
  ) {
    return this.financeService.findAllChallans({ status, billingMonth, search });
  }

  @Post('challans')
  @Roles(UserRole.PRINCIPAL, UserRole.ACCOUNTANT)
  @RequirePermissions(Permission.FINANCE_CHALLAN_CREATE)
  @ApiOperation({ summary: 'Generate a new monthly 3-copy fee challan' })
  async createChallan(@Body() dto: CreateChallanDto, @CurrentUser('id') userId: string) {
    return this.financeService.createChallan(dto, userId);
  }

  @Post('challans/:id/pay')
  @Roles(UserRole.ACCOUNTANT)
  @RequirePermissions(Permission.FINANCE_PAYMENT_RECORD)
  @ApiOperation({ summary: 'Record payment collection for a fee challan' })
  async recordPayment(
    @Param('id') challanId: string,
    @Body() dto: RecordPaymentDto,
    @CurrentUser('id') userId: string,
  ) {
    return this.financeService.recordPayment(challanId, dto, userId);
  }

  @Get('expenses')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.ACCOUNTANT, UserRole.AUDITOR)
  @RequirePermissions(Permission.FINANCE_EXPENSE_READ)
  @ApiOperation({ summary: 'List institutional operational expenses' })
  async findAllExpenses() {
    return this.financeService.findAllExpenses();
  }

  @Post('expenses')
  @Roles(UserRole.PRINCIPAL, UserRole.ACCOUNTANT)
  @RequirePermissions(Permission.FINANCE_EXPENSE_CREATE)
  @ApiOperation({ summary: 'Record an expense (amounts >= threshold flagged for Owner approval)' })
  async createExpense(
    @Body() dto: CreateExpenseDto,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') userRole: UserRole,
  ) {
    return this.financeService.createExpense(dto, userId, userRole);
  }

  @Patch('expenses/:id/approve')
  @Roles(UserRole.OWNER)
  @RequirePermissions(Permission.FINANCE_EXPENSE_APPROVE)
  @ApiOperation({ summary: 'Approve large institutional expense (Owner authority strictly enforced)' })
  async approveExpense(
    @Param('id') expenseId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') userRole: UserRole,
  ) {
    return this.financeService.approveExpense(expenseId, userId, userRole);
  }
}
