import { Controller, Get, Post, Body, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { LibraryService } from './library.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole } from '@prisma/client';

@ApiTags('Library & Transport')
@Controller('library')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth()
export class LibraryController {
  constructor(private readonly libraryService: LibraryService) {}

  @Get('books')
  @RequirePermissions(Permission.LIBRARY_READ)
  @ApiOperation({ summary: 'List library catalogue books' })
  async findAll(@Query('search') search?: string) {
    return this.libraryService.findAll(search);
  }

  @Get('circulation')
  @RequirePermissions(Permission.LIBRARY_READ)
  @ApiOperation({ summary: 'List book issue and return circulation records' })
  async getCirculation() {
    return this.libraryService.getCirculation();
  }

  @Post('issue')
  @Roles(UserRole.PRINCIPAL, UserRole.LIBRARIAN)
  @RequirePermissions(Permission.LIBRARY_ISSUE)
  @ApiOperation({ summary: 'Issue a book copy to a student or staff' })
  async issueBook(@Body() data: any, @CurrentUser('id') userId: string) {
    return this.libraryService.issueBook(
      {
        bookId: data.bookId,
        studentId: data.studentId,
        staffId: data.staffId,
        dueDate: new Date(data.dueDate),
      },
      userId,
    );
  }
}
