import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';
import { buildPaginatedResponse, PaginationQueryDto } from './pagination-query.dto';

describe('PaginationQueryDto & buildPaginatedResponse', () => {
  it('validates page and limit boundaries', async () => {
    const valid = plainToInstance(PaginationQueryDto, { page: '2', limit: '25' });
    expect(await validate(valid)).toHaveLength(0);

    const invalid = plainToInstance(PaginationQueryDto, { page: '0', limit: '500' });
    const errors = await validate(invalid);
    expect(errors.length).toBeGreaterThanOrEqual(2);
  });

  it('computes pagination metadata accurately', () => {
    const res = buildPaginatedResponse(['a', 'b'], 45, 2, 20);
    expect(res.meta).toEqual({
      total: 45,
      page: 2,
      limit: 20,
      totalPages: 3,
      hasNextPage: true,
      hasPreviousPage: true,
    });
  });
});
