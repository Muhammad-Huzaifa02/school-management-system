import { Controller, Get, Post, Patch, Param, Body, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { FinanceService } from './finance.service';
import { CreateChallanDto } from './dto/create-challan.dto';
import { RecordPaymentDto } from './dto/record-payment.dto';
import { CreateExpenseDto } from './dto/create-expense.dto';
import {
  CreateFeeCategoryDto,
  CreateFeeConcessionDto,
  BatchGenerateChallansDto,
} from './dto/finance-extensions.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole, ChallanStatus } from '@prisma/client';

@ApiTags('Finance & Fee Operations')
@Controller('finance')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth()
export class FinanceController {
  constructor(private readonly financeService: FinanceService) {}

  // Fee Categories
  @Get('categories')
  @ApiOperation({ summary: 'List institutional fee categories' })
  async getFeeCategories() {
    return this.financeService.getFeeCategories();
  }

  @Post('categories')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.ACCOUNTANT)
  @RequirePermissions(Permission.FINANCE_CHALLAN_CREATE)
  @ApiOperation({ summary: 'Create new fee category' })
  async createFeeCategory(@Body() dto: CreateFeeCategoryDto, @CurrentUser('id') userId: string) {
    return this.financeService.createFeeCategory(dto, userId);
  }

  // Fee Concessions
  @Get('concessions')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.ACCOUNTANT, UserRole.ADMISSIONS_OFFICER)
  @RequirePermissions(Permission.FINANCE_CHALLAN_READ)
  @ApiOperation({ summary: 'List student fee concessions and scholarships' })
  async getConcessions(@Query('studentId') studentId?: string) {
    return this.financeService.getConcessions(studentId);
  }

  @Post('concessions')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL)
  @RequirePermissions(Permission.FINANCE_CHALLAN_CREATE)
  @ApiOperation({ summary: 'Grant student fee concession/scholarship (Owner or Principal approval)' })
  async createConcession(@Body() dto: CreateFeeConcessionDto, @CurrentUser('id') userId: string) {
    return this.financeService.createConcession(dto, userId);
  }

  // Challans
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
  @ApiOperation({ summary: 'Generate a new monthly 3-copy fee challan for single student' })
  async createChallan(@Body() dto: CreateChallanDto, @CurrentUser('id') userId: string) {
    return this.financeService.createChallan(dto, userId);
  }

  @Post('challans/batch')
  @Roles(UserRole.PRINCIPAL, UserRole.ACCOUNTANT)
  @RequirePermissions(Permission.FINANCE_CHALLAN_CREATE)
  @ApiOperation({ summary: 'Batch generate monthly PKR fee challans for an entire class' })
  async batchGenerateChallans(
    @Body() dto: BatchGenerateChallansDto,
    @CurrentUser('id') userId: string,
  ) {
    return this.financeService.batchGenerateChallans(dto, userId);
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

  // Expenses & Approvals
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
  @ApiOperation({ summary: 'Approve large institutional expense (Owner authority strictly enforced with SoD)' })
  async approveExpense(
    @Param('id') expenseId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') userRole: UserRole,
  ) {
    return this.financeService.approveExpense(expenseId, userId, userRole);
  }

  // Summary Analytics & Cashflow Ledger
  @Get('summary')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.ACCOUNTANT, UserRole.AUDITOR)
  @RequirePermissions(Permission.FINANCE_REPORT_READ)
  @ApiOperation({ summary: 'Get financial summary ledger (collections, pending dues, expenses, net cashflow)' })
  async getFinancialSummary(@Query('billingMonth') billingMonth?: string) {
    return this.financeService.getFinancialSummary(billingMonth);
  }
}
