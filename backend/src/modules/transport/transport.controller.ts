import { Controller, Get, Post, Body, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { TransportService } from './transport.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { UserRole } from '@prisma/client';

@ApiTags('Library & Transport')
@Controller('transport')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth()
export class TransportController {
  constructor(private readonly transportService: TransportService) {}

  @Get('routes')
  @RequirePermissions(Permission.TRANSPORT_READ)
  @ApiOperation({ summary: 'List all bus routes, vehicles, and allocations' })
  async findAllRoutes() {
    return this.transportService.findAllRoutes();
  }

  @Post('allocate')
  @Roles(UserRole.PRINCIPAL, UserRole.TRANSPORT_MANAGER)
  @RequirePermissions(Permission.TRANSPORT_ALLOCATE)
  @ApiOperation({ summary: 'Allocate a bus seat to an enrolled student' })
  async allocateSeat(@Body() data: any) {
    return this.transportService.allocateSeat(data);
  }
}
