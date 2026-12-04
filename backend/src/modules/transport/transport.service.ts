import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';

@Injectable()
export class TransportService {
  constructor(private prisma: PrismaService) {}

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

  async allocateSeat(data: { routeId: string; studentId: string; pickupStop: string; monthlyFare: number }) {
    const route = await this.prisma.transportRoute.findUnique({
      where: { id: data.routeId },
      include: { vehicle: true, subscriptions: { where: { status: 'ACTIVE' } } },
    });

    if (!route) throw new NotFoundException('Route not found.');
    if (route.subscriptions.length >= route.vehicle.capacity) {
      throw new BadRequestException('Vehicle capacity exceeded on this route.');
    }

    return this.prisma.transportSubscription.create({
      data: {
        routeId: data.routeId,
        studentId: data.studentId,
        pickupStop: data.pickupStop,
        monthlyFare: data.monthlyFare,
        startDate: new Date(),
        status: 'ACTIVE',
      },
    });
  }
}
