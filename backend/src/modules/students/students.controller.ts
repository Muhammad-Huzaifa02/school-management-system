import { Controller, Get, Post, Patch, Param, Body, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { StudentsService } from './students.service';
import { CreateStudentDto } from './dto/create-student.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole, StudentStatus } from '@prisma/client';

@ApiTags('Students & Admissions')
@Controller('students')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth()
export class StudentsController {
  constructor(private readonly studentsService: StudentsService) {}

  @Get()
  @Roles(
    UserRole.OWNER,
    UserRole.PRINCIPAL,
    UserRole.VICE_PRINCIPAL,
    UserRole.ADMISSIONS_OFFICER,
    UserRole.ACCOUNTANT,
    UserRole.EXAM_CONTROLLER,
    UserRole.EXAMINATION_CONTROLLER,
    UserRole.TEACHER,
    UserRole.ACADEMIC_COORDINATOR,
    UserRole.DEPARTMENT_HEAD,
    UserRole.AUDITOR,
  )
  @RequirePermissions(Permission.STUDENT_READ)
  @ApiOperation({ summary: 'List all students with optional status, class, or text search' })
  async findAll(
    @Query('status') status?: StudentStatus,
    @Query('classId') classId?: string,
    @Query('search') search?: string,
  ) {
    return this.studentsService.findAll({ status, classId, search });
  }

  @Get(':id')
  @Roles(
    UserRole.OWNER,
    UserRole.PRINCIPAL,
    UserRole.VICE_PRINCIPAL,
    UserRole.ADMISSIONS_OFFICER,
    UserRole.ACCOUNTANT,
    UserRole.EXAM_CONTROLLER,
    UserRole.EXAMINATION_CONTROLLER,
    UserRole.TEACHER,
    UserRole.ACADEMIC_COORDINATOR,
    UserRole.DEPARTMENT_HEAD,
    UserRole.AUDITOR,
  )
  @RequirePermissions(Permission.STUDENT_READ)
  @ApiOperation({ summary: 'Get full student profile with fees, attendance, and exam records' })
  async findOne(@Param('id') id: string) {
    return this.studentsService.findOne(id);
  }

  @Post('admission')
  @Roles(UserRole.PRINCIPAL, UserRole.ADMISSIONS_OFFICER)
  @RequirePermissions(Permission.STUDENT_CREATE)
  @ApiOperation({ summary: 'Register a new student admission application' })
  async createAdmission(@Body() dto: CreateStudentDto, @CurrentUser('id') userId: string) {
    return this.studentsService.createAdmission(dto, userId);
  }

  @Patch(':id/status')
  @Roles(UserRole.PRINCIPAL)
  @RequirePermissions(Permission.STUDENT_ENROLL)
  @ApiOperation({ summary: 'Update student enrollment status (Enrolled, Suspended, Graduated, Withdrawn)' })
  async updateStatus(
    @Param('id') id: string,
    @Body('status') status: StudentStatus,
    @CurrentUser('id') userId: string,
  ) {
    return this.studentsService.updateStatus(id, status, userId);
  }
}
