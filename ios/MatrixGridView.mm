#import "MatrixGridView.h"

#import <React/RCTConversions.h>
#import <react/renderer/components/MatrixGridViewSpec/ComponentDescriptors.h>
#import <react/renderer/components/MatrixGridViewSpec/EventEmitters.h>
#import <react/renderer/components/MatrixGridViewSpec/Props.h>
#import <react/renderer/components/MatrixGridViewSpec/RCTComponentViewHelpers.h>

#import "MatrixGridContainerView.h"
#import "MatrixGridParser.h"

#import "RCTFabricComponentsPlugins.h"

using namespace facebook::react;

@interface MatrixGridView () <RCTMatrixGridViewViewProtocol>
@end

@implementation MatrixGridView {
  MatrixGridContainerView *_gridView;
}

+ (ComponentDescriptorProvider)componentDescriptorProvider
{
  return concreteComponentDescriptorProvider<MatrixGridViewComponentDescriptor>();
}

- (instancetype)initWithFrame:(CGRect)frame
{
  if (self = [super initWithFrame:frame]) {
    static const auto defaultProps = std::make_shared<const MatrixGridViewProps>();
    _props = defaultProps;

    _gridView = [MatrixGridContainerView new];
    __weak MatrixGridView *weakSelf = self;
    _gridView.onCellPress = ^(NSString *rowId, NSString *columnId) {
      [weakSelf emitCellPressWithRowId:rowId columnId:columnId];
    };
    _gridView.onCellLongPress = ^(NSString *rowId, NSString *columnId) {
      [weakSelf emitCellLongPressWithRowId:rowId columnId:columnId];
    };
    _gridView.onSort = ^(NSString *columnId, NSString *direction) {
      [weakSelf emitSortWithColumnId:columnId direction:direction];
    };
    _gridView.onVisibleRangeChange = ^(NSInteger firstRowIndex, NSInteger lastRowIndex, NSString *rowIdsJson) {
      [weakSelf emitVisibleRangeWithFirstRowIndex:firstRowIndex
                                     lastRowIndex:lastRowIndex
                                       rowIdsJson:rowIdsJson];
    };

    self.contentView = _gridView;
  }

  return self;
}

- (void)updateProps:(Props::Shared const &)props oldProps:(Props::Shared const &)oldProps
{
  const auto &newViewProps = *std::static_pointer_cast<MatrixGridViewProps const>(props);

  NSMutableArray *columnsArray = [NSMutableArray array];
  for (const auto &column : newViewProps.columns) {
    [columnsArray addObject:@{
      @"id" : RCTNSStringFromString(column.id),
      @"title" : RCTNSStringFromString(column.title),
      @"width" : @(column.width),
      @"align" : RCTNSStringFromString(column.align),
      @"sortable" : @(column.sortable),
      @"cellType" : RCTNSStringFromString(column.cellType),
    }];
  }

  NSArray<MatrixGridColumn *> *columns = [MatrixGridParser columnsFromArray:columnsArray];
  NSArray<MatrixGridRow *> *rows = [MatrixGridParser rowsFromJSONString:RCTNSStringFromString(newViewProps.rowsJson)];

  MatrixGridTheme *theme = [MatrixGridTheme new];
  theme.backgroundColor = RCTUIColorFromSharedColor(newViewProps.theme.backgroundColor);
  theme.headerBackgroundColor = RCTUIColorFromSharedColor(newViewProps.theme.headerBackgroundColor);
  theme.headerTextColor = RCTUIColorFromSharedColor(newViewProps.theme.headerTextColor);
  theme.cellTextColor = RCTUIColorFromSharedColor(newViewProps.theme.cellTextColor);
  theme.borderColor = RCTUIColorFromSharedColor(newViewProps.theme.borderColor);
  theme.riseColor = RCTUIColorFromSharedColor(newViewProps.theme.riseColor);
  theme.fallColor = RCTUIColorFromSharedColor(newViewProps.theme.fallColor);
  theme.flatColor = RCTUIColorFromSharedColor(newViewProps.theme.flatColor);
  theme.fontSize = newViewProps.theme.fontSize;
  theme.minFontSize = newViewProps.theme.minFontSize;

  [_gridView updateWithColumns:columns
                          rows:rows
                         theme:theme
                     rowHeight:newViewProps.rowHeight
                  headerHeight:newViewProps.headerHeight];

  [super updateProps:props oldProps:oldProps];
}

#pragma mark - Commands

- (void)patchRows:(NSString *)patchesJson
{
  [_gridView patchRowsWithJSON:patchesJson];
}

- (void)scrollToRow:(NSString *)rowId animated:(BOOL)animated
{
  [_gridView scrollToRowId:rowId animated:animated];
}

- (void)setSort:(NSString *)columnId direction:(NSString *)direction
{
  [_gridView setSortColumnId:columnId direction:direction];
}

#pragma mark - Events

- (void)emitCellPressWithRowId:(NSString *)rowId columnId:(NSString *)columnId
{
  const auto &emitter = std::static_pointer_cast<MatrixGridViewEventEmitter const>(_eventEmitter);
  if (emitter == nullptr) {
    return;
  }
  emitter->onCellPress({
      .rowId = std::string([rowId UTF8String]),
      .columnId = std::string([columnId UTF8String]),
  });
}

- (void)emitCellLongPressWithRowId:(NSString *)rowId columnId:(NSString *)columnId
{
  const auto &emitter = std::static_pointer_cast<MatrixGridViewEventEmitter const>(_eventEmitter);
  if (emitter == nullptr) {
    return;
  }
  emitter->onCellLongPress({
      .rowId = std::string([rowId UTF8String]),
      .columnId = std::string([columnId UTF8String]),
  });
}

- (void)emitSortWithColumnId:(NSString *)columnId direction:(NSString *)direction
{
  const auto &emitter = std::static_pointer_cast<MatrixGridViewEventEmitter const>(_eventEmitter);
  if (emitter == nullptr) {
    return;
  }
  emitter->onSort({
      .columnId = std::string([columnId UTF8String]),
      .direction = std::string([direction UTF8String]),
  });
}

- (void)emitVisibleRangeWithFirstRowIndex:(NSInteger)firstRowIndex
                             lastRowIndex:(NSInteger)lastRowIndex
                               rowIdsJson:(NSString *)rowIdsJson
{
  const auto &emitter = std::static_pointer_cast<MatrixGridViewEventEmitter const>(_eventEmitter);
  if (emitter == nullptr) {
    return;
  }
  emitter->onVisibleRangeChange({
      .firstRowIndex = static_cast<int>(firstRowIndex),
      .lastRowIndex = static_cast<int>(lastRowIndex),
      .rowIdsJson = std::string([rowIdsJson UTF8String]),
  });
}

@end

Class(RCTMatrixGridViewCls)
{
  return MatrixGridView.class;
}
