import type { ColumnDef, MatrixGridTheme, Row } from 'react-native-matrix-grid';

const COLUMN_TITLES = [
  '名称',
  '最新',
  '涨跌',
  '涨跌幅',
  '开盘',
  '最高',
  '最低',
  '昨收',
  '成交量',
  '成交额',
  '换手',
  '市盈率',
  '市净率',
  '总市值',
  '流通值',
  '振幅',
  '量比',
  '委比',
  '内外比',
  '所属行业',
];

const COLUMN_IDS = [
  'name',
  'price',
  'change',
  'changePercent',
  'open',
  'high',
  'low',
  'prevClose',
  'volume',
  'amount',
  'turnover',
  'pe',
  'pb',
  'marketCap',
  'floatCap',
  'amplitude',
  'volumeRatio',
  'bidRatio',
  'inOutRatio',
  'industry',
];

/** 列宽（px），偏宽松便于阅读 */
const COLUMN_WIDTHS = [
  128, 96, 96, 104, 96, 96, 96, 96, 112, 120, 96, 96, 96, 120, 120, 96, 96, 96,
  96, 128,
];

const PRICE_COLUMNS = new Set([
  'price',
  'change',
  'changePercent',
  'open',
  'high',
  'low',
]);

export function createColumns(): ColumnDef[] {
  return COLUMN_IDS.map((id, index) => ({
    id,
    title: COLUMN_TITLES[index] ?? id,
    width: COLUMN_WIDTHS[index] ?? 72,
    align: index === 0 ? 'left' : 'right',
    sortable: index > 0,
    cellType: PRICE_COLUMNS.has(id)
      ? id === 'changePercent'
        ? 'percent'
        : 'price'
      : 'text',
  }));
}

export function createRows(count: number): Row[] {
  const rows: Row[] = [];
  for (let index = 0; index < count; index += 1) {
    const sign = index % 3 === 0 ? -1 : 1;
    const price = 10 + (index % 200) * 0.13;
    const change = sign * ((index % 7) + 1) * 0.07;
    const changePercent = (change / price) * 100;

    rows.push({
      id: `row-${index}`,
      cells: {
        name: `股票${String(index).padStart(4, '0')}`,
        price: price.toFixed(2),
        change: change.toFixed(2),
        changePercent: `${changePercent.toFixed(2)}%`,
        open: (price - 0.3).toFixed(2),
        high: (price + 0.8).toFixed(2),
        low: (price - 0.9).toFixed(2),
        prevClose: (price - change).toFixed(2),
        volume: `${(index % 90) + 10}万`,
        amount: `${((index % 50) + 5).toFixed(1)}亿`,
        turnover: `${(index % 12) + 1.2}%`,
        pe: (12 + (index % 30) * 0.3).toFixed(2),
        pb: (1 + (index % 10) * 0.1).toFixed(2),
        marketCap: `${200 + (index % 80)}亿`,
        floatCap: `${120 + (index % 60)}亿`,
        amplitude: `${(index % 8) + 1.5}%`,
        volumeRatio: (0.8 + (index % 15) * 0.07).toFixed(2),
        bidRatio: `${index % 2 === 0 ? '+' : '-'}${(index % 40) + 5}%`,
        inOutRatio: (0.6 + (index % 9) * 0.05).toFixed(2),
        industry: `行业${index % 16}`,
      },
    });
  }
  return rows;
}

/** 默认浅色主题（白底） */
export const demoTheme: MatrixGridTheme = {
  backgroundColor: '#FFFFFF',
  headerBackgroundColor: '#F5F6F8',
  headerTextColor: '#666666',
  cellTextColor: '#1A1A1A',
  borderColor: '#E8E8E8',
  riseColor: '#E54545',
  fallColor: '#00A854',
  flatColor: '#999999',
  fontSize: 15,
  minFontSize: 12,
};
