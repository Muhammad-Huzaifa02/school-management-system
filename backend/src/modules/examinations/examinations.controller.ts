import { Controller, Get, Post, Body, Query, Param, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { ExaminationsService } from './examinations.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole } from '@prisma/client';

@ApiTags('Examinations')
@Controller('examinations')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth()
export class ExaminationsController {
  constructor(private readonly examinationsService: ExaminationsService) {}

  @Get('schedules')
  @RequirePermissions(Permission.EXAMINATION_SCHEDULE_READ)
  @ApiOperation({ summary: 'List published examination schedules' })
  async getSchedules(@Query('term') term?: string, @Query('year') year?: string) {
    return this.examinationsService.getSchedules(term, year);
  }

  @Get('report-card/:studentId')
  @RequirePermissions(Permission.EXAMINATION_RESULTS_READ)
  @ApiOperation({ summary: 'Generate official term report card gazette computation' })
  async getReportCard(
    @Param('studentId') studentId: string,
    @Query('term') term = 'Mid-Term Examination 2025-26',
    @Query('year') year = '2025-2026',
  ) {
    return this.examinationsService.getGazetteReportCard(studentId, term, year);
  }

  @Post('results')
  @Roles(
    UserRole.PRINCIPAL,
    UserRole.EXAM_CONTROLLER,
    UserRole.EXAMINATION_CONTROLLER,
    UserRole.TEACHER,
  )
  @RequirePermissions(Permission.EXAMINATION_MARKS_ENTER)
  @ApiOperation({ summary: 'Submit student examination marks and grade' })
  async recordResult(@Body() data: any, @CurrentUser('id') userId: string) {
    return this.examinationsService.recordResult(data, userId);
  }
}
