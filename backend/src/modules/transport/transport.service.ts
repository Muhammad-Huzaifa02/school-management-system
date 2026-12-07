import { Injectable, NotFoundException, BadRequestException, ForbiddenException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import {
  CreateVehicleDto,
  CreateRouteDto,
  AllocateSeatDto,
  CreateMaintenanceLogDto,
} from './dto/transport.dto';
import { UserRole, AuditSeverity } from '@prisma/client';

@Injectable()
export class TransportService {
  constructor(private prisma: PrismaService) {}

  // Vehicles
  async getVehicles() {
    return this.prisma.transportVehicle.findMany({
      include: {
        routes: true,
        maintenanceLogs: { orderBy: { serviceDate: 'desc' }, take: 5 },
      },
      orderBy: { vehicleNumber: 'asc' },
    });
  }

  async createVehicle(dto: CreateVehicleDto, userId: string) {
    const vehicle = await this.prisma.transportVehicle.create({
      data: {
        vehicleNumber: dto.vehicleNumber.toUpperCase().trim(),
        capacity: dto.capacity ?? 45,
        driverName: dto.driverName.trim(),
        driverPhone: dto.driverPhone.trim(),
        driverLicenseNo: dto.driverLicenseNo?.toUpperCase().trim(),
        driverCnic: dto.driverCnic?.trim(),
        fitnessExpiry: dto.fitnessExpiry ? new Date(dto.fitnessExpiry) : undefined,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'TRANSPORT_VEHICLE_CREATED',
        module: 'TRANSPORT',
        resourceId: vehicle.id,
        resourceType: 'TransportVehicle',
        details: { vehicleNumber: vehicle.vehicleNumber, capacity: vehicle.capacity },
        severity: AuditSeverity.LOW,
      },
    });

    return vehicle;
  }

  // Routes
  async findAllRoutes() {
    return this.prisma.transportRoute.findMany({
      include: {
        vehicle: true,
        subscriptions: {
          include: { student: { select: { fullName: true, rollNumber: true } } },
        },
      },
      orderBy: { routeNumber: 'asc' },
    });
  }

  async createRoute(dto: CreateRouteDto, userId: string) {
    const route = await this.prisma.transportRoute.create({
      data: {
        routeNumber: dto.routeNumber,
        routeName: dto.routeName.trim(),
        vehicleId: dto.vehicleId,
        morningTiming: dto.morningTiming,
        afternoonTiming: dto.afternoonTiming,
        stops: dto.stops,
      },
      include: { vehicle: true },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'TRANSPORT_ROUTE_CREATED',
        module: 'TRANSPORT',
        resourceId: route.id,
        resourceType: 'TransportRoute',
        details: { routeNumber: route.routeNumber, routeName: route.routeName },
        severity: AuditSeverity.LOW,
      },
    });

    return route;
  }

  // Seat Allocation & Privacy Protection
  async allocateSeat(dto: AllocateSeatDto, userId: string) {
    const route = await this.prisma.transportRoute.findUnique({
      where: { id: dto.routeId },
      include: { vehicle: true, subscriptions: { where: { status: 'ACTIVE' } } },
    });

    if (!route) {
      throw new NotFoundException(`Transport route ${dto.routeId} not found.`);
    }

    if (!route.vehicle) {
      throw new BadRequestException('Cannot allocate seat: No vehicle assigned to this route.');
    }

    if (route.subscriptions.length >= route.vehicle.capacity) {
      throw new BadRequestException(
        `Vehicle capacity exceeded: Route ${route.routeName} (${route.vehicle.vehicleNumber}) has reached max capacity of ${route.vehicle.capacity} seats.`,
      );
    }

    const sub = await this.prisma.transportSubscription.upsert({
      where: { studentId: dto.studentId },
      update: {
        routeId: dto.routeId,
        pickupStop: dto.pickupStop,
        monthlyFare: dto.monthlyFare ?? 3500.0,
        status: 'ACTIVE',
      },
      create: {
        routeId: dto.routeId,
        studentId: dto.studentId,
        pickupStop: dto.pickupStop,
        monthlyFare: dto.monthlyFare ?? 3500.0,
        startDate: new Date(),
        status: 'ACTIVE',
      },
      include: { route: true, student: true },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'TRANSPORT_SEAT_ALLOCATED',
        module: 'TRANSPORT',
        resourceId: sub.id,
        resourceType: 'TransportSubscription',
        details: { studentId: dto.studentId, routeId: dto.routeId, pickupStop: dto.pickupStop },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return sub;
  }

  async getStudentTransportDetail(studentId: string, userRole: UserRole, currentUserId: string) {
    // Location privacy rule check
    if (
      userRole !== UserRole.OWNER &&
      userRole !== UserRole.PRINCIPAL &&
      userRole !== UserRole.TRANSPORT_MANAGER &&
      userRole !== UserRole.STUDENT &&
      userRole !== UserRole.PARENT
    ) {
      throw new ForbiddenException('Location Privacy Protection: Access to student transit details is restricted.');
    }

    const sub = await this.prisma.transportSubscription.findUnique({
      where: { studentId },
      include: {
        route: { include: { vehicle: true } },
        student: { select: { fullName: true, admissionNumber: true, rollNumber: true } },
      },
    });

    if (!sub) {
      throw new NotFoundException(`No active transport subscription found for student ${studentId}.`);
    }

    return sub;
  }

  // Maintenance & Inspection Logs
  async getMaintenanceLogs(vehicleId?: string) {
    const where = vehicleId ? { vehicleId } : {};
    return this.prisma.vehicleMaintenanceLog.findMany({
      where,
      include: { vehicle: true },
      orderBy: { serviceDate: 'desc' },
    });
  }

  async createMaintenanceLog(dto: CreateMaintenanceLogDto, userId: string) {
    const log = await this.prisma.vehicleMaintenanceLog.create({
      data: {
        vehicleId: dto.vehicleId,
        serviceType: dto.serviceType,
        serviceDate: new Date(dto.serviceDate),
        costPkr: dto.costPkr,
        vendorName: dto.vendorName,
        performedById: userId,
      },
      include: { vehicle: true },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'VEHICLE_MAINTENANCE_LOGGED',
        module: 'TRANSPORT',
        resourceId: log.id,
        resourceType: 'VehicleMaintenanceLog',
        details: { vehicleNumber: log.vehicle.vehicleNumber, serviceType: dto.serviceType, costPkr: dto.costPkr },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return log;
  }
}
