import { Controller, Get, Post, Patch, Param, Body, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { AcademicsService } from './academics.service';
import { BatchStaffAttendanceDto, RequestAttendanceCorrectionDto } from './dto/attendance.dto';
import { CreatePeriodConfigDto, CreateTimetableSlotDto } from './dto/timetable.dto';
import {
  CreateSyllabusUnitDto,
  CreateLessonPlanDto,
  SubmitHomeworkDto,
  EvaluateHomeworkDto,
} from './dto/academics-management.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole } from '@prisma/client';

@ApiTags('Academics, Attendance & Timetable')
@Controller('academics')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth()
export class AcademicsController {
  constructor(private readonly academicsService: AcademicsService) {}

  // Syllabus Units
  @Get('syllabus')
  @RequirePermissions(Permission.HOMEWORK_READ)
  @ApiOperation({ summary: 'List syllabus units and topic completion statuses' })
  async getSyllabus(@Query('classId') classId?: string, @Query('subjectId') subjectId?: string) {
    return this.academicsService.getSyllabus(classId, subjectId);
  }

  @Post('syllabus')
  @Roles(UserRole.PRINCIPAL, UserRole.VICE_PRINCIPAL, UserRole.ACADEMIC_COORDINATOR, UserRole.TEACHER)
  @RequirePermissions(Permission.HOMEWORK_CREATE)
  @ApiOperation({ summary: 'Create syllabus unit' })
  async createSyllabusUnit(@Body() dto: CreateSyllabusUnitDto, @CurrentUser('id') userId: string) {
    return this.academicsService.createSyllabusUnit(dto, userId);
  }

  @Patch('syllabus/:id/status')
  @Roles(UserRole.PRINCIPAL, UserRole.TEACHER)
  @RequirePermissions(Permission.HOMEWORK_CREATE)
  @ApiOperation({ summary: 'Update syllabus unit completion status (PLANNED, IN_PROGRESS, COMPLETED)' })
  async updateSyllabusStatus(
    @Param('id') id: string,
    @Body('completionStatus') completionStatus: string,
    @CurrentUser('id') userId: string,
  ) {
    return this.academicsService.updateSyllabusStatus(id, completionStatus, userId);
  }

  // Lesson Plans
  @Get('lesson-plans')
  @RequirePermissions(Permission.HOMEWORK_READ)
  @ApiOperation({ summary: 'List teacher lesson plans' })
  async getLessonPlans(@Query('teacherId') teacherId?: string, @Query('classId') classId?: string) {
    return this.academicsService.getLessonPlans(teacherId, classId);
  }

  @Post('lesson-plans')
  @Roles(UserRole.PRINCIPAL, UserRole.TEACHER)
  @RequirePermissions(Permission.HOMEWORK_CREATE)
  @ApiOperation({ summary: 'Submit new lesson plan' })
  async createLessonPlan(@Body() dto: CreateLessonPlanDto, @CurrentUser('id') userId: string) {
    return this.academicsService.createLessonPlan(dto, userId);
  }

  // Period Configs
  @Get('period-configs')
  @RequirePermissions(Permission.TIMETABLE_READ)
  @ApiOperation({ summary: 'List daily period schedules and break times' })
  async getPeriodConfigs() {
    return this.academicsService.getPeriodConfigs();
  }

  @Post('period-configs')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.VICE_PRINCIPAL, UserRole.ACADEMIC_COORDINATOR)
  @RequirePermissions(Permission.TIMETABLE_CREATE)
  @ApiOperation({ summary: 'Create or update daily period time configuration' })
  async createPeriodConfig(
    @Body() dto: CreatePeriodConfigDto,
    @CurrentUser('id') userId: string,
  ) {
    return this.academicsService.createPeriodConfig(dto, userId);
  }

  // Timetable
  @Get('timetable')
  @RequirePermissions(Permission.TIMETABLE_READ)
  @ApiOperation({ summary: 'Get class timetable slots' })
  async getTimetable(@Query('classId') classId?: string, @Query('day') day?: number) {
    return this.academicsService.getTimetable(classId, day !== undefined ? Number(day) : undefined);
  }

  @Post('timetable/slots')
  @Roles(UserRole.PRINCIPAL, UserRole.VICE_PRINCIPAL, UserRole.ACADEMIC_COORDINATOR)
  @RequirePermissions(Permission.TIMETABLE_CREATE)
  @ApiOperation({ summary: 'Create timetable slot with automatic teacher/room/class conflict detection' })
  async createTimetableSlot(
    @Body() dto: CreateTimetableSlotDto,
    @CurrentUser('id') userId: string,
  ) {
    return this.academicsService.createTimetableSlot(dto, userId);
  }

  @Get('timetable/teacher-workload/:teacherId')
  @RequirePermissions(Permission.TIMETABLE_READ)
  @ApiOperation({ summary: 'Get teacher weekly period workload and relief assignments' })
  async getTeacherWorkload(@Param('teacherId') teacherId: string) {
    return this.academicsService.getTeacherWorkload(teacherId);
  }

  // Student Attendance
  @Post('attendance')
  @Roles(UserRole.PRINCIPAL, UserRole.VICE_PRINCIPAL, UserRole.TEACHER)
  @RequirePermissions(Permission.ATTENDANCE_RECORD)
  @ApiOperation({ summary: 'Record batch attendance for a class section' })
  async recordAttendance(
    @Body('classId') classId: string,
    @Body('sectionId') sectionId: string,
    @Body('date') dateStr: string,
    @Body('records') records: any[],
    @CurrentUser('id') userId: string,
  ) {
    return this.academicsService.recordAttendance(
      classId,
      sectionId,
      new Date(dateStr || Date.now()),
      records,
      userId,
    );
  }

  @Get('attendance/summary')
  @RequirePermissions(Permission.ATTENDANCE_READ)
  @ApiOperation({ summary: 'Get attendance percentage summary and chronic absence indicators (< 75%)' })
  async getStudentAttendanceSummary(@Query('classId') classId?: string) {
    return this.academicsService.getStudentAttendanceSummary(classId);
  }

  @Get('attendance/chronic-alerts')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.VICE_PRINCIPAL, UserRole.ACADEMIC_COORDINATOR)
  @RequirePermissions(Permission.ATTENDANCE_READ)
  @ApiOperation({ summary: 'List chronic absence alerts (< 75% attendance rate)' })
  async getChronicAbsenceAlerts() {
    return this.academicsService.getChronicAbsenceAlerts();
  }

  // Staff Attendance
  @Post('attendance/staff')
  @Roles(UserRole.PRINCIPAL, UserRole.VICE_PRINCIPAL, UserRole.HR_MANAGER)
  @RequirePermissions(Permission.ATTENDANCE_RECORD)
  @ApiOperation({ summary: 'Record batch daily staff attendance and gate times' })
  async recordStaffAttendance(
    @Body() dto: BatchStaffAttendanceDto,
    @CurrentUser('id') userId: string,
  ) {
    return this.academicsService.recordStaffAttendance(dto, userId);
  }

  @Get('attendance/staff')
  @RequirePermissions(Permission.ATTENDANCE_READ)
  @ApiOperation({ summary: 'Get staff attendance log for date' })
  async getStaffAttendance(@Query('date') dateStr?: string) {
    return this.academicsService.getStaffAttendance(dateStr);
  }

  // Attendance Corrections
  @Post('attendance/corrections')
  @RequirePermissions(Permission.ATTENDANCE_RECORD)
  @ApiOperation({ summary: 'Request attendance record correction' })
  async requestCorrection(
    @Body() dto: RequestAttendanceCorrectionDto,
    @CurrentUser('id') userId: string,
  ) {
    return this.academicsService.requestCorrection(dto, userId);
  }

  @Patch('attendance/corrections/:id')
  @Roles(UserRole.PRINCIPAL, UserRole.VICE_PRINCIPAL, UserRole.HR_MANAGER)
  @RequirePermissions(Permission.ATTENDANCE_RECORD)
  @ApiOperation({ summary: 'Approve or reject attendance correction request' })
  async processCorrection(
    @Param('id') id: string,
    @Body('isApproved') isApproved: boolean,
    @CurrentUser('id') userId: string,
  ) {
    return this.academicsService.processCorrection(id, isApproved, userId);
  }

  // Homework Assignments & Submissions
  @Get('homework')
  @RequirePermissions(Permission.HOMEWORK_READ)
  @ApiOperation({ summary: 'List homework assignments' })
  async getHomework(@Query('classId') classId?: string) {
    return this.academicsService.getHomework(classId);
  }

  @Post('homework')
  @Roles(UserRole.PRINCIPAL, UserRole.TEACHER)
  @RequirePermissions(Permission.HOMEWORK_CREATE)
  @ApiOperation({ summary: 'Assign new homework' })
  async createHomework(@Body() data: any, @CurrentUser('id') userId: string) {
    return this.academicsService.createHomework(data, userId);
  }

  @Post('homework/submissions')
  @RequirePermissions(Permission.HOMEWORK_READ)
  @ApiOperation({ summary: 'Submit student homework solution' })
  async submitHomework(@Body() dto: SubmitHomeworkDto, @CurrentUser('id') userId: string) {
    return this.academicsService.submitHomework(dto, userId);
  }

  @Post('homework/evaluate')
  @Roles(UserRole.PRINCIPAL, UserRole.TEACHER)
  @RequirePermissions(Permission.HOMEWORK_CREATE)
  @ApiOperation({ summary: 'Grade & evaluate student homework submission' })
  async evaluateHomework(@Body() dto: EvaluateHomeworkDto, @CurrentUser('id') userId: string) {
    return this.academicsService.evaluateHomework(dto, userId);
  }

  @Get('students/:studentId/progress')
  @RequirePermissions(Permission.STUDENT_READ)
  @ApiOperation({ summary: 'Get student overall learning progress (homework score avg, attendance %, submissions)' })
  async getStudentLearningProgress(@Param('studentId') studentId: string) {
    return this.academicsService.getStudentLearningProgress(studentId);
  }

  // Substitutions
  @Get('substitutions')
  @RequirePermissions(Permission.TIMETABLE_READ)
  @ApiOperation({ summary: 'Get teacher substitutions for date' })
  async getSubstitutions(@Query('date') dateStr?: string) {
    return this.academicsService.getSubstitutions(dateStr ? new Date(dateStr) : undefined);
  }

  @Post('substitutions')
  @Roles(UserRole.PRINCIPAL, UserRole.VICE_PRINCIPAL, UserRole.ACADEMIC_COORDINATOR)
  @RequirePermissions(Permission.TIMETABLE_SUBSTITUTION_CREATE)
  @ApiOperation({ summary: 'Arrange a teacher period relief/substitution' })
  async createSubstitution(@Body() data: any, @CurrentUser('id') userId: string) {
    return this.academicsService.createSubstitution(data, userId);
  }
}
