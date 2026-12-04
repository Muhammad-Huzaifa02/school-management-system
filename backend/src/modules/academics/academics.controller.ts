import { Controller, Get, Post, Body, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { AcademicsService } from './academics.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole } from '@prisma/client';

@ApiTags('Academics')
@Controller('academics')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth()
export class AcademicsController {
  constructor(private readonly academicsService: AcademicsService) {}

  @Get('timetable')
  @RequirePermissions(Permission.TIMETABLE_READ)
  @ApiOperation({ summary: 'Get class timetable slots' })
  async getTimetable(@Query('classId') classId?: string, @Query('day') day?: number) {
    return this.academicsService.getTimetable(classId, day !== undefined ? Number(day) : undefined);
  }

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
