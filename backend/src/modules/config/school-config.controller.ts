import { Controller, Get, Post, Patch, Body, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { SchoolConfigService } from './school-config.service';
import { UpdateSchoolConfigDto } from './dto/update-school-config.dto';
import {
  CreateAcademicYearDto,
  CreateAcademicTermDto,
  CreateDepartmentDto,
  CreateClassDto,
  CreateSectionDto,
  CreateSubjectDto,
} from './dto/school-admin.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole } from '@prisma/client';

@ApiTags('School Configuration & Administration')
@Controller('config')
export class SchoolConfigController {
  constructor(private readonly configService: SchoolConfigService) {}

  @Get()
  @ApiOperation({ summary: 'Retrieve active tenant institutional profile, academic session, and policy thresholds' })
  async getConfig() {
    return this.configService.getConfig();
  }

  @Patch()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.SYSTEM_ADMINISTRATOR)
  @RequirePermissions(Permission.CONFIG_UPDATE)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update school policy thresholds and configuration (Owner, Principal, SysAdmin)' })
  async updateConfig(@Body() data: UpdateSchoolConfigDto, @CurrentUser('id') userId: string) {
    return this.configService.updateConfig(data, userId);
  }

  // Academic Years
  @Get('academic-years')
  @ApiOperation({ summary: 'List institutional academic years and terms' })
  async getAcademicYears() {
    return this.configService.getAcademicYears();
  }

  @Post('academic-years')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.SYSTEM_ADMINISTRATOR)
  @RequirePermissions(Permission.CONFIG_UPDATE)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create new academic year session' })
  async createAcademicYear(@Body() dto: CreateAcademicYearDto, @CurrentUser('id') userId: string) {
    return this.configService.createAcademicYear(dto, userId);
  }

  // Academic Terms
  @Get('academic-terms')
  @ApiOperation({ summary: 'List academic terms' })
  async getAcademicTerms(@Query('academicYearId') academicYearId?: string) {
    return this.configService.getAcademicTerms(academicYearId);
  }

  @Post('academic-terms')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.SYSTEM_ADMINISTRATOR)
  @RequirePermissions(Permission.CONFIG_UPDATE)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create academic term' })
  async createAcademicTerm(@Body() dto: CreateAcademicTermDto, @CurrentUser('id') userId: string) {
    return this.configService.createAcademicTerm(dto, userId);
  }

  // Departments
  @Get('departments')
  @ApiOperation({ summary: 'List school departments' })
  async getDepartments() {
    return this.configService.getDepartments();
  }

  @Post('departments')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.SYSTEM_ADMINISTRATOR)
  @RequirePermissions(Permission.CONFIG_UPDATE)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create school department' })
  async createDepartment(@Body() dto: CreateDepartmentDto, @CurrentUser('id') userId: string) {
    return this.configService.createDepartment(dto, userId);
  }

  // Classes
  @Get('classes')
  @ApiOperation({ summary: 'List academic classes and sections' })
  async getClasses() {
    return this.configService.getClasses();
  }

  @Post('classes')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.SYSTEM_ADMINISTRATOR)
  @RequirePermissions(Permission.CONFIG_UPDATE)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create academic class' })
  async createClass(@Body() dto: CreateClassDto, @CurrentUser('id') userId: string) {
    return this.configService.createClass(dto, userId);
  }

  // Sections
  @Get('sections')
  @ApiOperation({ summary: 'List class sections' })
  async getSections(@Query('classId') classId?: string) {
    return this.configService.getSections(classId);
  }

  @Post('sections')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.SYSTEM_ADMINISTRATOR)
  @RequirePermissions(Permission.CONFIG_UPDATE)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create class section' })
  async createSection(@Body() dto: CreateSectionDto, @CurrentUser('id') userId: string) {
    return this.configService.createSection(dto, userId);
  }

  // Subjects
  @Get('subjects')
  @ApiOperation({ summary: 'List academic subjects' })
  async getSubjects() {
    return this.configService.getSubjects();
  }

  @Post('subjects')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.SYSTEM_ADMINISTRATOR)
  @RequirePermissions(Permission.CONFIG_UPDATE)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create academic subject' })
  async createSubject(@Body() dto: CreateSubjectDto, @CurrentUser('id') userId: string) {
    return this.configService.createSubject(dto, userId);
  }
}
