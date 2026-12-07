import { Controller, Get, Post, Param, Body, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { ExaminationsService } from './examinations.service';
import {
  CreateExamScheduleDto,
  BatchRecordMarksDto,
  LockTermResultsDto,
} from './dto/exam.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole } from '@prisma/client';

@ApiTags('Examinations & Results')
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

  @Post('schedules')
  @Roles(
    UserRole.OWNER,
    UserRole.PRINCIPAL,
    UserRole.EXAM_CONTROLLER,
    UserRole.EXAMINATION_CONTROLLER,
    UserRole.ACADEMIC_COORDINATOR,
  )
  @RequirePermissions(Permission.EXAMINATION_SCHEDULE_CREATE)
  @ApiOperation({ summary: 'Create new examination schedule / date sheet entry' })
  async createSchedule(
    @Body() dto: CreateExamScheduleDto,
    @CurrentUser('id') userId: string,
  ) {
    return this.examinationsService.createSchedule(dto, userId);
  }

  @Get('eligibility/:studentId')
  @RequirePermissions(Permission.EXAMINATION_SCHEDULE_READ)
  @ApiOperation({ summary: 'Check student exam eligibility (>=75% attendance rate & cleared fee dues)' })
  async checkStudentEligibility(@Param('studentId') studentId: string) {
    return this.examinationsService.checkStudentEligibility(studentId);
  }

  @Get('report-card/:studentId')
  @RequirePermissions(Permission.EXAMINATION_RESULTS_READ)
  @ApiOperation({ summary: 'Generate official term report card gazette computation with BISE grading and class position' })
  async getReportCard(
    @Param('studentId') studentId: string,
    @Query('term') term = 'Mid-Term Examination 2026',
    @Query('year') year = '2026-2027',
  ) {
    return this.examinationsService.getGazetteReportCard(studentId, term, year);
  }

  @Post('results/batch')
  @Roles(
    UserRole.PRINCIPAL,
    UserRole.EXAM_CONTROLLER,
    UserRole.EXAMINATION_CONTROLLER,
    UserRole.TEACHER,
  )
  @RequirePermissions(Permission.EXAMINATION_MARKS_ENTER)
  @ApiOperation({ summary: 'Submit batch student examination marks with BISE grade computation' })
  async batchRecordMarks(
    @Body() dto: BatchRecordMarksDto,
    @CurrentUser('id') userId: string,
  ) {
    return this.examinationsService.batchRecordMarks(dto, userId);
  }

  @Post('results/lock')
  @Roles(
    UserRole.OWNER,
    UserRole.PRINCIPAL,
    UserRole.EXAM_CONTROLLER,
    UserRole.EXAMINATION_CONTROLLER,
  )
  @RequirePermissions(Permission.EXAMINATION_RESULTS_LOCK)
  @ApiOperation({ summary: 'Lock or unlock exam term results for a class (Finalizes marks)' })
  async lockTermResults(
    @Body() dto: LockTermResultsDto,
    @CurrentUser('id') userId: string,
  ) {
    return this.examinationsService.lockTermResults(dto, userId);
  }

  @Post('results')
  @Roles(
    UserRole.PRINCIPAL,
    UserRole.EXAM_CONTROLLER,
    UserRole.EXAMINATION_CONTROLLER,
    UserRole.TEACHER,
  )
  @RequirePermissions(Permission.EXAMINATION_MARKS_ENTER)
  @ApiOperation({ summary: 'Submit single student examination mark' })
  async recordResult(@Body() data: any, @CurrentUser('id') userId: string) {
    return this.examinationsService.recordResult(data, userId);
  }
}
