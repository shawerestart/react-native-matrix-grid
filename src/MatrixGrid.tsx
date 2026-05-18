import {
  forwardRef,
  useCallback,
  useImperativeHandle,
  useMemo,
  useRef,
} from 'react';
import MatrixGridNative, { Commands } from './MatrixGridViewNativeComponent';
import type {
  MatrixGridProps,
  MatrixGridRef,
  MatrixGridTheme,
  SortDirection,
} from './types';

type NativeRef = React.ElementRef<typeof MatrixGridNative>;

export const MatrixGrid = forwardRef<MatrixGridRef, MatrixGridProps>(
  function MatrixGrid(
    {
      columns,
      rows,
      rowHeight,
      headerHeight = 32,
      theme,
      style,
      onCellPress,
      onCellLongPress,
      onSort,
      onVisibleRangeChange,
    },
    ref
  ) {
    const nativeRef = useRef<NativeRef>(null);

    const rowsJson = useMemo(() => JSON.stringify(rows), [rows]);

    const nativeColumns = useMemo(
      () =>
        columns.map((column) => ({
          id: column.id,
          title: column.title,
          width: column.width,
          align: column.align ?? 'left',
          sortable: column.sortable ?? false,
          cellType: column.cellType ?? 'text',
        })),
      [columns]
    );

    const nativeTheme = useMemo(() => normalizeTheme(theme), [theme]);

    useImperativeHandle(
      ref,
      () => ({
        patchRows: (patches) => {
          const node = nativeRef.current;
          if (node != null) {
            Commands.patchRows(node, JSON.stringify(patches));
          }
        },
        scrollToRow: (rowId, animated = true) => {
          const node = nativeRef.current;
          if (node != null) {
            Commands.scrollToRow(node, rowId, animated);
          }
        },
        setSort: (columnId, direction) => {
          const node = nativeRef.current;
          if (node != null) {
            Commands.setSort(node, columnId, direction);
          }
        },
      }),
      []
    );

    const handleCellPress = useCallback(
      (event: { nativeEvent: { rowId: string; columnId: string } }) => {
        onCellPress?.(event.nativeEvent.rowId, event.nativeEvent.columnId);
      },
      [onCellPress]
    );

    const handleCellLongPress = useCallback(
      (event: { nativeEvent: { rowId: string; columnId: string } }) => {
        onCellLongPress?.(event.nativeEvent.rowId, event.nativeEvent.columnId);
      },
      [onCellLongPress]
    );

    const handleSort = useCallback(
      (event: { nativeEvent: { columnId: string; direction: string } }) => {
        onSort?.(
          event.nativeEvent.columnId,
          event.nativeEvent.direction as SortDirection
        );
      },
      [onSort]
    );

    const handleVisibleRangeChange = useCallback(
      (event: {
        nativeEvent: {
          firstRowIndex: number;
          lastRowIndex: number;
          rowIdsJson: string;
        };
      }) => {
        if (!onVisibleRangeChange) {
          return;
        }
        const rowIds = JSON.parse(event.nativeEvent.rowIdsJson) as string[];
        onVisibleRangeChange({
          firstRowIndex: event.nativeEvent.firstRowIndex,
          lastRowIndex: event.nativeEvent.lastRowIndex,
          rowIds,
        });
      },
      [onVisibleRangeChange]
    );

    return (
      <MatrixGridNative
        ref={nativeRef}
        style={style}
        columns={nativeColumns}
        rowsJson={rowsJson}
        rowHeight={rowHeight}
        headerHeight={headerHeight}
        theme={nativeTheme}
        onCellPress={onCellPress ? handleCellPress : undefined}
        onCellLongPress={onCellLongPress ? handleCellLongPress : undefined}
        onSort={onSort ? handleSort : undefined}
        onVisibleRangeChange={
          onVisibleRangeChange ? handleVisibleRangeChange : undefined
        }
      />
    );
  }
);

function normalizeTheme(theme: MatrixGridTheme) {
  return {
    backgroundColor: theme.backgroundColor,
    headerBackgroundColor: theme.headerBackgroundColor,
    headerTextColor: theme.headerTextColor,
    cellTextColor: theme.cellTextColor,
    borderColor: theme.borderColor,
    riseColor: theme.riseColor,
    fallColor: theme.fallColor,
    flatColor: theme.flatColor,
    fontSize: theme.fontSize,
    minFontSize: theme.minFontSize ?? theme.fontSize * 0.75,
  };
}
