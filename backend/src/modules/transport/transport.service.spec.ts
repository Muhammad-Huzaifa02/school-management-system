import { TransportService } from './transport.service';
import { UserRole } from '@prisma/client';
import { BadRequestException, ForbiddenException } from '@nestjs/common';

describe('TransportService (Phase 14 - Transport & Fleet Operations)', () => {
  let service: TransportService;
  let prisma: any;

  beforeEach(() => {
    prisma = {
      transportVehicle: {
        findMany: jest.fn().mockResolvedValue([
          { id: 'veh-1', vehicleNumber: 'LES-2026-88', capacity: 45, driverName: 'Muhammad Aslam' },
        ]),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'veh-new', ...data })),
      },
      transportRoute: {
        findMany: jest.fn().mockResolvedValue([]),
        findUnique: jest.fn().mockImplementation(async ({ where }) => {
          if (where.id === 'route-1') {
            return {
              id: 'route-1',
              routeNumber: 1,
              routeName: 'Gulberg Express',
              vehicle: { vehicleNumber: 'LES-2026-88', capacity: 2 }, // capacity = 2 for testing limit
              subscriptions: [{ id: 'sub-1' }],
            };
          }
          return null;
        }),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'route-new', ...data })),
      },
      transportSubscription: {
        findUnique: jest.fn().mockImplementation(async ({ where }) => {
          if (where.studentId === 'std-1') {
            return {
              id: 'sub-1',
              studentId: 'std-1',
              routeId: 'route-1',
              pickupStop: 'Kalma Chowk',
              status: 'ACTIVE',
            };
          }
          return null;
        }),
        upsert: jest.fn().mockImplementation(async ({ create, update }) => ({ id: 'sub-1', ...create, ...update })),
      },
      vehicleMaintenanceLog: {
        findMany: jest.fn().mockResolvedValue([]),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'log-1', ...data, vehicle: { vehicleNumber: 'LES-2026-88' } })),
      },
      auditLog: {
        create: jest.fn().mockResolvedValue({}),
      },
    };

    service = new TransportService(prisma);
  });

  it('registers new fleet transport vehicle & driver licensing', async () => {
    const veh = await service.createVehicle(
      {
        vehicleNumber: 'LES-2026-88',
        capacity: 45,
        driverName: 'Muhammad Aslam',
        driverPhone: '+92 300 5556677',
      },
      'usr-tm-1',
    );

    expect(veh.vehicleNumber).toBe('LES-2026-88');
    expect(prisma.transportVehicle.create).toHaveBeenCalled();
  });

  it('allocates bus seat and enforces vehicle capacity limits', async () => {
    const sub = await service.allocateSeat(
      {
        routeId: 'route-1',
        studentId: 'std-2',
        pickupStop: 'Kalma Chowk',
      },
      'usr-tm-1',
    );

    expect(sub.studentId).toBe('std-2');

    // Next allocation should exceed capacity (capacity = 2, already 2 filled)
    prisma.transportRoute.findUnique.mockResolvedValueOnce({
      id: 'route-1',
      routeName: 'Gulberg Express',
      vehicle: { vehicleNumber: 'LES-2026-88', capacity: 2 },
      subscriptions: [{ id: 'sub-1' }, { id: 'sub-2' }],
    });

    await expect(
      service.allocateSeat(
        {
          routeId: 'route-1',
          studentId: 'std-3',
          pickupStop: 'Kalma Chowk',
        },
        'usr-tm-1',
      ),
    ).rejects.toThrow(BadRequestException);
  });

  it('enforces location privacy rules on student transport location details', async () => {
    // Authorized Transport Manager can view
    const detail = await service.getStudentTransportDetail('std-1', UserRole.TRANSPORT_MANAGER, 'usr-tm-1');
    expect(detail.pickupStop).toBe('Kalma Chowk');

    // Unauthorized role (e.g. Teacher) is blocked by location privacy rules
    await expect(
      service.getStudentTransportDetail('std-1', UserRole.TEACHER, 'usr-tchr-1'),
    ).rejects.toThrow(ForbiddenException);
  });

  it('logs vehicle maintenance and service costs in PKR', async () => {
    const log = await service.createMaintenanceLog(
      {
        vehicleId: 'veh-1',
        serviceType: 'OIL_CHANGE',
        serviceDate: '2026-11-20',
        costPkr: 14500,
        vendorName: 'Shell Auto Care',
      },
      'usr-tm-1',
    );

    expect(log.serviceType).toBe('OIL_CHANGE');
    expect(prisma.vehicleMaintenanceLog.create).toHaveBeenCalled();
  });
});
