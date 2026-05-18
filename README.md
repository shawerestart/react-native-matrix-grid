# react-native-matrix-grid

MatrixGrid — high-performance native two-dimensional grid for financial data: frozen first column, synced header, vertical virtualization, shrink-to-fit text, and rise/fall colors.

## Installation

```sh
npm install react-native-matrix-grid
```

Requires **React Native >= 0.84** with the **New Architecture (Fabric)** enabled.

### Android: Gradle cannot find `node` / CMake codegen missing

If you use **nvm**, Android Studio often cannot run `node`, which breaks **both** `generateCodegenArtifactsFromSchema` and CMake (`CMakeLists.txt` missing under `android/build/generated/...`).

1. Set `NODE_BINARY` in **`example/android/gradle.properties`** (and/or `android/gradle.properties`):

```properties
NODE_BINARY=/Users/you/.nvm/versions/node/v22.22.2/bin/node
```

Use your path from `which node`.

2. Open **`example/android`** in Android Studio (not the library `android/` folder alone).

3. After changing native spec, run once from terminal:

```sh
cd example/android
./gradlew :react-native-matrix-grid:generateCodegenArtifactsFromSchema
```

## Usage

```tsx
import { MatrixGrid } from 'react-native-matrix-grid';
import type { ColumnDef, MatrixGridTheme, Row } from 'react-native-matrix-grid';

const columns: ColumnDef[] = [
  { id: 'name', title: '名称', width: 96, cellType: 'text' },
  { id: 'price', title: '最新', width: 72, align: 'right', cellType: 'price' },
  // ... 20 columns total (1 frozen + 19 scrollable)
];

const rows: Row[] = [
  { id: '1', cells: { name: '平安银行', price: '12.34', change: '0.12' } },
];

const theme: MatrixGridTheme = {
  backgroundColor: '#FFFFFF',
  headerBackgroundColor: '#F5F6F8',
  headerTextColor: '#666666',
  cellTextColor: '#1A1A1A',
  riseColor: '#E54545',
  fallColor: '#00A854',
  fontSize: 15,
  minFontSize: 12,
};

<MatrixGrid
  columns={columns}
  rows={rows}
  rowHeight={40}
  headerHeight={32}
  theme={theme}
  onCellPress={(rowId, columnId) => {}}
  onCellLongPress={(rowId, columnId) => {}}
/>;
```

## Example app

```sh
yarn install
cd example/ios && pod install && cd ../..
yarn example ios
# or
yarn example android
```

The example renders **5000 rows × 20 columns** with mock market data.

## Imperative API

```tsx
const ref = useRef<MatrixGridRef>(null);

ref.current?.patchRows([{ rowId: '1', cells: { price: '12.30' } }]);
ref.current?.scrollToRow('row-200', true);
ref.current?.setSort('price', 'desc');
```

## Events

- `onSort(columnId, direction)` — header tap
- `onVisibleRangeChange({ firstRowIndex, lastRowIndex, rowIds })` — for tick subscriptions

## Phase roadmap

- **Phase 1:** four-quadrant scroll, native cells, press / long-press
- **Phase 2 (current):** `patchRows`, sorting, `scrollToRow`, visible-range events
- **Phase 3:** polish (selection highlight)

## License

MIT
