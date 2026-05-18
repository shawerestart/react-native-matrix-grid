import type { ColorValue, StyleProp, ViewStyle } from 'react-native';

export type CellType = 'text' | 'number' | 'percent' | 'price';

export type ColumnAlign = 'left' | 'right' | 'center';

export type ColumnDef = {
  id: string;
  title: string;
  width: number;
  align?: ColumnAlign;
  sortable?: boolean;
  cellType?: CellType;
};

export type Row = {
  id: string;
  cells: Record<string, string | number | null>;
};

export type MatrixGridTheme = {
  backgroundColor: ColorValue;
  headerBackgroundColor: ColorValue;
  headerTextColor: ColorValue;
  cellTextColor: ColorValue;
  borderColor?: ColorValue;
  riseColor: ColorValue;
  fallColor: ColorValue;
  flatColor?: ColorValue;
  fontSize: number;
  minFontSize?: number;
};

export type SortDirection = 'asc' | 'desc';

export type VisibleRange = {
  firstRowIndex: number;
  lastRowIndex: number;
  rowIds: string[];
};

export type MatrixGridProps = {
  columns: ColumnDef[];
  rows: Row[];
  rowHeight: number;
  headerHeight?: number;
  theme: MatrixGridTheme;
  style?: StyleProp<ViewStyle>;
  onCellPress?: (rowId: string, columnId: string) => void;
  onCellLongPress?: (rowId: string, columnId: string) => void;
  onSort?: (columnId: string, direction: SortDirection) => void;
  onVisibleRangeChange?: (range: VisibleRange) => void;
};

export type MatrixGridRef = {
  patchRows: (
    patches: Array<{
      rowId: string;
      cells: Partial<Record<string, string | number | null>>;
    }>
  ) => void;
  scrollToRow: (rowId: string, animated?: boolean) => void;
  setSort: (columnId: string, direction: 'asc' | 'desc') => void;
};
