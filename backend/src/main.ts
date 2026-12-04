import { NestFactory } from '@nestjs/core';
import { ValidationPipe, Logger } from '@nestjs/common';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import helmet from 'helmet';
import { AppModule } from './app.module';
import { GlobalExceptionFilter } from './common/filters/global-exception.filter';
import { getValidatedEnv } from './config/env.validation';

async function bootstrap() {
  const logger = new Logger('Bootstrap');
  const env = getValidatedEnv();

  const app = await NestFactory.create(AppModule);

  // HTTP Security Headers
  app.use(helmet());

  // Global prefix
  app.setGlobalPrefix('api/v1');

  // Strict CORS allowlist configured via CORS_ORIGINS
  app.enableCors({
    origin: env.CORS_ORIGINS,
    methods: 'GET,HEAD,PUT,PATCH,POST,DELETE,OPTIONS',
    allowedHeaders: [
      'Content-Type',
      'Accept',
      'Authorization',
      'X-Tenant-Slug',
      'X-Correlation-Id',
    ],
    exposedHeaders: ['X-Correlation-Id', 'X-Tenant-Slug'],
    credentials: true,
  });

  // Global exception filter & validation pipe
  app.useGlobalFilters(new GlobalExceptionFilter());
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      transform: true,
      forbidNonWhitelisted: true,
    }),
  );

  // OpenAPI Swagger Documentation
  const config = new DocumentBuilder()
    .setTitle('Autonomous AI-Powered School Management System - SaaS API')
    .setDescription(
      'Multi-tenant Modular Monolith REST & WebSocket API specification (Schema-per-Tenant SaaS).',
    )
    .setVersion('2.0.0')
    .addBearerAuth()
    .addApiKey(
      { type: 'apiKey', name: 'X-Tenant-Slug', in: 'header' },
      'tenant-slug',
    )
    .addTag('Health & Diagnostics', 'Liveness and Dependency Readiness Probes')
    .addTag('SaaS Multi-Tenancy', 'Tenant Branding Resolution & Schema Provisioning')
    .addTag('Auth & RBAC', 'Authentication and Institutional Role Management')
    .addTag('Students & Admissions', 'Student Lifecycle, Admissions Funnel, and Document Verification')
    .addTag('Finance & Fee Challans', 'Challans, Receipts, Expenses, and Owner Approvals')
    .addTag('Academics', 'Timetables, Period Substitutions, Attendance, Homework')
    .addTag('Examinations', 'Exam Schedules, Gazette Computations, Report Cards')
    .addTag('Staff & Payroll', 'Staff Records, Leaves, Monthly Pay Slips')
    .addTag('Library & Transport', 'Book Circulation, Vehicle Fleet, Seat Allocations')
    .addTag('AI Sentinel', 'Governed Automation, Natural Language Commands, Confirmation Tokens')
    .addTag('Approvals & Governance', 'Centralized Workflow Approval Engine')
    .addTag('Notifications & Communication', 'In-App, WhatsApp, Email & Role-Targeted Alerts')
    .addTag('School Configuration', 'Per-Tenant Institutional Profile & Policy Thresholds')
    .addTag('Reporting & Analytics', 'Institutional KPIs, Revenue Series & CSV/PDF Exports')
    .addTag('Audit Logs', 'Immutable Security Audit Trail & Event Logging')
    .build();

  const document = SwaggerModule.createDocument(app, config);
  SwaggerModule.setup('api/docs', app, document);

  await app.listen(env.PORT);
  logger.log('==================================================================');
  logger.log(`School Management SaaS Backend API running on port ${env.PORT} (${env.NODE_ENV})`);
  logger.log(`Default Tenant Slug: ${env.DEFAULT_TENANT_SLUG}`);
  logger.log(`Swagger Docs available at http://localhost:${env.PORT}/api/docs`);
  logger.log(`API Base URL: http://localhost:${env.PORT}/api/v1`);
  logger.log('==================================================================');
}
bootstrap();
