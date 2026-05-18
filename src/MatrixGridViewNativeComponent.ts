import {
  codegenNativeComponent,
  type ColorValue,
  type HostComponent,
  type ViewProps,
} from 'react-native';
import { codegenNativeCommands } from 'react-native';
import type {
  DirectEventHandler,
  Float,
  Int32,
  WithDefault,
} from 'react-native/Libraries/Types/CodegenTypes';

export type MatrixGridColumnNative = {
  id: string;
  title: string;
  width: Int32;
  align?: string;
  sortable?: boolean;
  cellType?: string;
};

export type MatrixGridThemeNative = {
  backgroundColor?: ColorValue;
  headerBackgroundColor?: ColorValue;
  headerTextColor?: ColorValue;
  cellTextColor?: ColorValue;
  borderColor?: ColorValue;
  riseColor?: ColorValue;
  fallColor?: ColorValue;
  flatColor?: ColorValue;
  fontSize?: Float;
  minFontSize?: Float;
};

export type CellPressEvent = {
  rowId: string;
  columnId: string;
};

export type SortEvent = {
  columnId: string;
  direction: string;
};

export type VisibleRangeEvent = {
  firstRowIndex: Int32;
  lastRowIndex: Int32;
  rowIdsJson: string;
};

export interface NativeProps extends ViewProps {
  columns?: ReadonlyArray<MatrixGridColumnNative>;
  rowsJson?: string;
  rowHeight?: Float;
  headerHeight?: WithDefault<Float, 32>;
  theme?: MatrixGridThemeNative;
  onCellPress?: DirectEventHandler<CellPressEvent>;
  onCellLongPress?: DirectEventHandler<CellPressEvent>;
  onSort?: DirectEventHandler<SortEvent>;
  onVisibleRangeChange?: DirectEventHandler<VisibleRangeEvent>;
}

interface NativeCommands {
  patchRows: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    patchesJson: string
  ) => void;
  scrollToRow: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    rowId: string,
    animated: boolean
  ) => void;
  setSort: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    columnId: string,
    direction: string
  ) => void;
}

export const Commands = codegenNativeCommands<NativeCommands>({
  supportedCommands: ['patchRows', 'scrollToRow', 'setSort'],
});

export default codegenNativeComponent<NativeProps>('MatrixGridView');
