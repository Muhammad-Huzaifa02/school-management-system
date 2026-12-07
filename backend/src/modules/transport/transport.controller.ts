import { Controller, Get, Post, Param, Body, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { TransportService } from './transport.service';
import {
  CreateVehicleDto,
  CreateRouteDto,
  AllocateSeatDto,
  CreateMaintenanceLogDto,
} from './dto/transport.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole } from '@prisma/client';

@ApiTags('Transport & Fleet Operations')
@Controller('transport')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth()
export class TransportController {
  constructor(private readonly transportService: TransportService) {}

  // Vehicles
  @Get('vehicles')
  @RequirePermissions(Permission.TRANSPORT_READ)
  @ApiOperation({ summary: 'List fleet vehicles, drivers, and fitness inspection dates' })
  async getVehicles() {
    return this.transportService.getVehicles();
  }

  @Post('vehicles')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.TRANSPORT_MANAGER)
  @RequirePermissions(Permission.TRANSPORT_ALLOCATE)
  @ApiOperation({ summary: 'Register a new fleet transport vehicle & driver licensing' })
  async createVehicle(@Body() dto: CreateVehicleDto, @CurrentUser('id') userId: string) {
    return this.transportService.createVehicle(dto, userId);
  }

  // Routes
  @Get('routes')
  @RequirePermissions(Permission.TRANSPORT_READ)
  @ApiOperation({ summary: 'List all bus routes, timings, stops, and allocations' })
  async findAllRoutes() {
    return this.transportService.findAllRoutes();
  }

  @Post('routes')
  @Roles(UserRole.PRINCIPAL, UserRole.TRANSPORT_MANAGER)
  @RequirePermissions(Permission.TRANSPORT_ALLOCATE)
  @ApiOperation({ summary: 'Create new bus route with morning/afternoon timings and stops' })
  async createRoute(@Body() dto: CreateRouteDto, @CurrentUser('id') userId: string) {
    return this.transportService.createRoute(dto, userId);
  }

  // Seat Allocation & Privacy Protection
  @Post('allocate')
  @Roles(UserRole.PRINCIPAL, UserRole.TRANSPORT_MANAGER)
  @RequirePermissions(Permission.TRANSPORT_ALLOCATE)
  @ApiOperation({ summary: 'Allocate a bus seat to a student (Strict vehicle capacity check enforced)' })
  async allocateSeat(@Body() dto: AllocateSeatDto, @CurrentUser('id') userId: string) {
    return this.transportService.allocateSeat(dto, userId);
  }

  @Get('student/:studentId')
  @RequirePermissions(Permission.TRANSPORT_READ)
  @ApiOperation({ summary: 'Get student transport subscription details (Location Privacy Rules Enforced)' })
  async getStudentTransportDetail(
    @Param('studentId') studentId: string,
    @CurrentUser('role') userRole: UserRole,
    @CurrentUser('id') currentUserId: string,
  ) {
    return this.transportService.getStudentTransportDetail(studentId, userRole, currentUserId);
  }

  // Maintenance Logs
  @Get('maintenance')
  @RequirePermissions(Permission.TRANSPORT_READ)
  @ApiOperation({ summary: 'List vehicle maintenance and repair logs' })
  async getMaintenanceLogs(@Query('vehicleId') vehicleId?: string) {
    return this.transportService.getMaintenanceLogs(vehicleId);
  }

  @Post('maintenance')
  @Roles(UserRole.PRINCIPAL, UserRole.TRANSPORT_MANAGER)
  @RequirePermissions(Permission.TRANSPORT_ALLOCATE)
  @ApiOperation({ summary: 'Log vehicle maintenance/service cost in PKR' })
  async createMaintenanceLog(
    @Body() dto: CreateMaintenanceLogDto,
    @CurrentUser('id') userId: string,
  ) {
    return this.transportService.createMaintenanceLog(dto, userId);
  }
}
