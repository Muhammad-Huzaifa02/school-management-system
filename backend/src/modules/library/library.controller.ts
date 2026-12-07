import { Controller, Get, Post, Body, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { LibraryService } from './library.service';
import { CreateBookDto, IssueBookDto, ReturnBookDto, LogBookLossDto } from './dto/library.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole } from '@prisma/client';

@ApiTags('Library Operations')
@Controller('library')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth()
export class LibraryController {
  constructor(private readonly libraryService: LibraryService) {}

  @Get('books')
  @RequirePermissions(Permission.LIBRARY_READ)
  @ApiOperation({ summary: 'List library catalogue books with text search' })
  async findAll(@Query('search') search?: string) {
    return this.libraryService.findAll(search);
  }

  @Post('books')
  @Roles(UserRole.PRINCIPAL, UserRole.LIBRARIAN)
  @RequirePermissions(Permission.LIBRARY_BOOK_CREATE)
  @ApiOperation({ summary: 'Add a new book title to library catalogue' })
  async createBook(@Body() dto: CreateBookDto, @CurrentUser('id') userId: string) {
    return this.libraryService.createBook(dto, userId);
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
  @ApiOperation({ summary: 'Issue a book copy to a student or staff (Max 3 books limit enforced)' })
  async issueBook(@Body() dto: IssueBookDto, @CurrentUser('id') userId: string) {
    return this.libraryService.issueBook(dto, userId);
  }

  @Post('return')
  @Roles(UserRole.PRINCIPAL, UserRole.LIBRARIAN)
  @RequirePermissions(Permission.LIBRARY_RETURN)
  @ApiOperation({ summary: 'Return borrowed book copy and calculate PKR overdue fine' })
  async returnBook(@Body() dto: ReturnBookDto, @CurrentUser('id') userId: string) {
    return this.libraryService.returnBook(dto, userId);
  }

  @Get('overdue')
  @RequirePermissions(Permission.LIBRARY_READ)
  @ApiOperation({ summary: 'List overdue circulation records with daily PKR fine calculation' })
  async getOverdueBooks() {
    return this.libraryService.getOverdueBooks();
  }

  @Post('loss-logs')
  @Roles(UserRole.PRINCIPAL, UserRole.LIBRARIAN)
  @RequirePermissions(Permission.LIBRARY_BOOK_CREATE)
  @ApiOperation({ summary: 'Log lost or damaged book copy with replacement fine' })
  async logBookLoss(@Body() dto: LogBookLossDto, @CurrentUser('id') userId: string) {
    return this.libraryService.logBookLoss(dto, userId);
  }
}
