import { useEffect, useMemo, useRef, useState } from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { MatrixGrid } from 'react-native-matrix-grid';
import type {
  MatrixGridRef,
  SortDirection,
  VisibleRange,
} from 'react-native-matrix-grid';
import { createColumns, createRows, demoTheme } from './mockData';

const ROW_COUNT = 5000;
const TICK_MS = 50;

export default function App() {
  const gridRef = useRef<MatrixGridRef>(null);
  const columns = useMemo(() => createColumns(), []);
  const rows = useMemo(() => createRows(ROW_COUNT), []);
  const [lastEvent, setLastEvent] =
    useState('点击表头排序 · 点击单元格查看坐标');
  const [tickEnabled, setTickEnabled] = useState(true);
  const [visibleRange, setVisibleRange] = useState<VisibleRange | null>(null);
  const [sort, setSort] = useState<{
    columnId: string;
    direction: SortDirection;
  } | null>(null);

  useEffect(() => {
    if (!tickEnabled || visibleRange == null) {
      return;
    }

    const timer = setInterval(() => {
      const patches = visibleRange.rowIds.map((rowId) => {
        const index = Number(rowId.replace('row-', ''));
        const sign = index % 2 === 0 ? 1 : -1;
        const price = 10 + (index % 200) * 0.13 + Math.random() * 0.05;
        const change = sign * (Math.random() * 0.2);
        return {
          rowId,
          cells: {
            price: price.toFixed(2),
            change: change.toFixed(2),
            changePercent: `${((change / price) * 100).toFixed(2)}%`,
          },
        };
      });

      gridRef.current?.patchRows(patches);
    }, TICK_MS);

    return () => clearInterval(timer);
  }, [tickEnabled, visibleRange]);

  return (
    <View style={styles.container}>
      <View style={styles.toolbar}>
        <Text style={styles.title}>MatrixGrid · Phase 2</Text>
        <Text style={styles.subtitle}>{lastEvent}</Text>
        {sort ? (
          <Text style={styles.meta}>
            排序: {sort.columnId} ({sort.direction})
          </Text>
        ) : null}
        {visibleRange ? (
          <Text style={styles.meta}>
            可见行: {visibleRange.firstRowIndex}–{visibleRange.lastRowIndex} (
            {visibleRange.rowIds.length} 条)
          </Text>
        ) : null}
      </View>

      <MatrixGrid
        ref={gridRef}
        style={styles.grid}
        columns={columns}
        rows={rows}
        rowHeight={52}
        headerHeight={40}
        theme={demoTheme}
        onSort={(columnId, direction) => {
          setSort({ columnId, direction });
          setLastEvent(`排序 ${columnId} ${direction}`);
        }}
        onVisibleRangeChange={setVisibleRange}
        onCellPress={(rowId, columnId) => {
          setLastEvent(`press ${rowId} @ ${columnId}`);
        }}
        onCellLongPress={(rowId, columnId) => {
          setLastEvent(`longPress ${rowId} @ ${columnId}`);
        }}
      />

      <View style={styles.actions}>
        <Pressable
          style={styles.button}
          onPress={() => setTickEnabled((value) => !value)}
        >
          <Text style={styles.buttonText}>
            {tickEnabled ? '暂停 Tick' : '开启 Tick'}
          </Text>
        </Pressable>
        <Pressable
          style={styles.button}
          onPress={() => gridRef.current?.scrollToRow('row-200', true)}
        >
          <Text style={styles.buttonText}>滚到 row-200</Text>
        </Pressable>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#FFFFFF',
    paddingTop: 56,
  },
  toolbar: {
    paddingHorizontal: 12,
    paddingBottom: 8,
    gap: 4,
  },
  title: {
    color: '#1A1A1A',
    fontSize: 16,
    fontWeight: '600',
  },
  subtitle: {
    color: '#666666',
    fontSize: 12,
  },
  meta: {
    color: '#999999',
    fontSize: 11,
  },
  grid: {
    flex: 1,
  },
  actions: {
    flexDirection: 'row',
    justifyContent: 'center',
    gap: 12,
    padding: 12,
  },
  button: {
    backgroundColor: '#F0F0F0',
    borderRadius: 8,
    paddingHorizontal: 14,
    paddingVertical: 8,
  },
  buttonText: {
    color: '#333333',
    fontSize: 13,
  },
});
