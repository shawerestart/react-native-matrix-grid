import type { ColumnDef } from '../types';

describe('types', () => {
  it('accepts column definitions', () => {
    const columns: ColumnDef[] = [
      {
        id: 'name',
        title: '名称',
        width: 96,
        cellType: 'text',
      },
    ];

    expect(columns[0]?.id).toBe('name');
  });
});
