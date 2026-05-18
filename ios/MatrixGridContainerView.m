#import "MatrixGridContainerView.h"
#import "MatrixGridCellView.h"
#import "MatrixGridDataStore.h"
#import <objc/runtime.h>

static NSString *const kBodyCellReuseId = @"MatrixGridBodyCell";
static NSString *const kFixedCellReuseId = @"MatrixGridFixedCell";

static const void *kRowIdKey = &kRowIdKey;
static const void *kColumnIdKey = &kColumnIdKey;
static const void *kPressHandlerKey = &kPressHandlerKey;
static const void *kLongPressHandlerKey = &kLongPressHandlerKey;

@interface MatrixGridBodyRowCell : UITableViewCell
@property(nonatomic, strong) UIView *contentContainer;
@property(nonatomic, strong) NSMutableArray<MatrixGridCellView *> *cellViews;
- (void)configureWithColumns:(NSArray<MatrixGridColumn *> *)columns theme:(MatrixGridTheme *)theme;
- (void)bindRow:(MatrixGridRow *)row
        columns:(NSArray<MatrixGridColumn *> *)columns
          theme:(MatrixGridTheme *)theme
        scrollX:(CGFloat)scrollX
    onCellPress:(MatrixGridCellEventHandler)onCellPress
onCellLongPress:(MatrixGridCellEventHandler)onCellLongPress;
@end

@implementation MatrixGridBodyRowCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
  self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
  if (self) {
    self.selectionStyle = UITableViewCellSelectionStyleNone;
    _contentContainer = [UIView new];
    _cellViews = [NSMutableArray array];
    [self.contentView addSubview:_contentContainer];
  }
  return self;
}

- (void)layoutSubviews
{
  [super layoutSubviews];
  self.contentContainer.frame = self.contentView.bounds;
}

- (void)configureWithColumns:(NSArray<MatrixGridColumn *> *)columns theme:(MatrixGridTheme *)theme
{
  if (columns.count <= 1) {
    return;
  }

  NSArray<MatrixGridColumn *> *scrollable = [columns subarrayWithRange:NSMakeRange(1, columns.count - 1)];
  if (self.cellViews.count == scrollable.count) {
    for (MatrixGridCellView *cell in self.cellViews) {
      [cell applyTheme:theme];
    }
    return;
  }

  for (UIView *view in self.cellViews) {
    [view removeFromSuperview];
  }
  [self.cellViews removeAllObjects];

  CGFloat x = 0;
  for (MatrixGridColumn *column in scrollable) {
    MatrixGridCellView *cell = [[MatrixGridCellView alloc] initWithFrame:CGRectMake(x, 0, column.width, 1)];
    [cell applyTheme:theme];
    [self.contentContainer addSubview:cell];
    [self.cellViews addObject:cell];
    x += column.width;
  }
}

- (void)attachHandlersToCell:(MatrixGridCellView *)cell
                    rowId:(NSString *)rowId
                 columnId:(NSString *)columnId
              onCellPress:(MatrixGridCellEventHandler)onCellPress
          onCellLongPress:(MatrixGridCellEventHandler)onCellLongPress
{
  if (cell.gestureRecognizers.count == 0) {
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap:)];
    [cell addGestureRecognizer:tap];

    UILongPressGestureRecognizer *longPress =
        [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleLongPress:)];
    [cell addGestureRecognizer:longPress];
    cell.userInteractionEnabled = YES;
  }

  objc_setAssociatedObject(cell, kRowIdKey, rowId, OBJC_ASSOCIATION_COPY_NONATOMIC);
  objc_setAssociatedObject(cell, kColumnIdKey, columnId, OBJC_ASSOCIATION_COPY_NONATOMIC);
  objc_setAssociatedObject(cell, kPressHandlerKey, onCellPress, OBJC_ASSOCIATION_COPY_NONATOMIC);
  objc_setAssociatedObject(cell, kLongPressHandlerKey, onCellLongPress, OBJC_ASSOCIATION_COPY_NONATOMIC);
}

- (void)bindRow:(MatrixGridRow *)row
        columns:(NSArray<MatrixGridColumn *> *)columns
          theme:(MatrixGridTheme *)theme
        scrollX:(CGFloat)scrollX
    onCellPress:(MatrixGridCellEventHandler)onCellPress
onCellLongPress:(MatrixGridCellEventHandler)onCellLongPress
{
  if (columns.count <= 1) {
    return;
  }

  NSArray<MatrixGridColumn *> *scrollable = [columns subarrayWithRange:NSMakeRange(1, columns.count - 1)];
  [self configureWithColumns:columns theme:theme];

  CGFloat height = CGRectGetHeight(self.contentView.bounds);
  CGFloat x = 0;
  for (NSInteger index = 0; index < scrollable.count; index++) {
    MatrixGridColumn *column = scrollable[index];
    MatrixGridCellView *cell = self.cellViews[index];
    cell.frame = CGRectMake(x, 0, column.width, height);
    NSString *value = row.cells[column.columnId] ?: @"";
    [cell bindText:value column:column theme:theme];
    [self attachHandlersToCell:cell
                         rowId:row.rowId
                      columnId:column.columnId
                   onCellPress:onCellPress
               onCellLongPress:onCellLongPress];
    x += column.width;
  }

  self.contentContainer.transform = CGAffineTransformMakeTranslation(-scrollX, 0);
}

- (void)handleTap:(UITapGestureRecognizer *)gesture
{
  MatrixGridCellView *cell = (MatrixGridCellView *)gesture.view;
  MatrixGridCellEventHandler handler = objc_getAssociatedObject(cell, kPressHandlerKey);
  NSString *rowId = objc_getAssociatedObject(cell, kRowIdKey);
  NSString *columnId = objc_getAssociatedObject(cell, kColumnIdKey);
  if (handler != nil) {
    handler(rowId, columnId);
  }
}

- (void)handleLongPress:(UILongPressGestureRecognizer *)gesture
{
  if (gesture.state != UIGestureRecognizerStateBegan) {
    return;
  }
  MatrixGridCellView *cell = (MatrixGridCellView *)gesture.view;
  MatrixGridCellEventHandler handler = objc_getAssociatedObject(cell, kLongPressHandlerKey);
  NSString *rowId = objc_getAssociatedObject(cell, kRowIdKey);
  NSString *columnId = objc_getAssociatedObject(cell, kColumnIdKey);
  if (handler != nil) {
    handler(rowId, columnId);
  }
}

@end

@interface MatrixGridFixedRowCell : UITableViewCell
@property(nonatomic, strong) MatrixGridCellView *cellView;
@end

@implementation MatrixGridFixedRowCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
  self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
  if (self) {
    self.selectionStyle = UITableViewCellSelectionStyleNone;
    _cellView = [MatrixGridCellView new];
    [self.contentView addSubview:_cellView];
  }
  return self;
}

- (void)layoutSubviews
{
  [super layoutSubviews];
  self.cellView.frame = self.contentView.bounds;
}

@end

@interface MatrixGridContainerView () <UITableViewDelegate, UITableViewDataSource, UIGestureRecognizerDelegate>
@property(nonatomic, strong) UILabel *cornerLabel;
@property(nonatomic, strong) UIView *headerContainer;
@property(nonatomic, strong) NSMutableArray<UILabel *> *headerLabels;
@property(nonatomic, strong) UITableView *fixedTableView;
@property(nonatomic, strong) UITableView *bodyTableView;
@property(nonatomic, strong) MatrixGridDataStore *dataStore;
@property(nonatomic, copy) NSArray<MatrixGridColumn *> *columns;
@property(nonatomic, strong) MatrixGridTheme *theme;
@property(nonatomic, assign) CGFloat rowHeight;
@property(nonatomic, assign) CGFloat headerHeight;
@property(nonatomic, assign) CGFloat scrollX;
@property(nonatomic, assign) CGFloat maxScrollX;
@property(nonatomic, assign) NSInteger frozenWidth;
@property(nonatomic, assign) BOOL syncingScroll;
@property(nonatomic, strong) NSMutableArray *pendingPatches;
@property(nonatomic, assign) BOOL patchFlushScheduled;
@property(nonatomic, assign) BOOL visibleRangeScheduled;
@end

@implementation MatrixGridContainerView

- (instancetype)initWithFrame:(CGRect)frame
{
  self = [super initWithFrame:frame];
  if (self) {
    _dataStore = [MatrixGridDataStore new];
    _pendingPatches = [NSMutableArray array];
    _headerLabels = [NSMutableArray array];
    _cornerLabel = [UILabel new];
    _cornerLabel.textAlignment = NSTextAlignmentCenter;
    _cornerLabel.numberOfLines = 1;
    _cornerLabel.userInteractionEnabled = YES;

    _headerContainer = [UIView new];
    _headerContainer.clipsToBounds = YES;

    _fixedTableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    _fixedTableView.delegate = self;
    _fixedTableView.dataSource = self;
    _fixedTableView.scrollEnabled = NO;
    _fixedTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [_fixedTableView registerClass:[MatrixGridFixedRowCell class] forCellReuseIdentifier:kFixedCellReuseId];

    _bodyTableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    _bodyTableView.delegate = self;
    _bodyTableView.dataSource = self;
    _bodyTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [_bodyTableView registerClass:[MatrixGridBodyRowCell class] forCellReuseIdentifier:kBodyCellReuseId];

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handleHorizontalPan:)];
    pan.delegate = self;
    [_bodyTableView addGestureRecognizer:pan];

    UITapGestureRecognizer *cornerTap =
        [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleCornerTap)];
    [_cornerLabel addGestureRecognizer:cornerTap];

    [self addSubview:_cornerLabel];
    [self addSubview:_headerContainer];
    [self addSubview:_fixedTableView];
    [self addSubview:_bodyTableView];
  }
  return self;
}

- (void)updateWithColumns:(NSArray<MatrixGridColumn *> *)columns
                     rows:(NSArray<MatrixGridRow *> *)rows
                    theme:(MatrixGridTheme *)theme
                rowHeight:(CGFloat)rowHeight
             headerHeight:(CGFloat)headerHeight
{
  self.columns = columns;
  [self.dataStore setRows:rows];
  self.theme = theme;
  self.rowHeight = rowHeight;
  self.headerHeight = headerHeight;
  self.backgroundColor = theme.backgroundColor;

  MatrixGridColumn *frozenColumn = columns.firstObject;
  self.frozenWidth = frozenColumn != nil ? frozenColumn.width : 0;

  self.cornerLabel.text = frozenColumn.title ?: @"";
  self.cornerLabel.backgroundColor = theme.headerBackgroundColor;
  self.cornerLabel.textColor = theme.headerTextColor;
  self.cornerLabel.font = [UIFont boldSystemFontOfSize:theme.fontSize];

  [self configureHeader];
  [self reloadTables];
  [self setNeedsLayout];
  [self scheduleVisibleRangeDispatch];
}

- (void)patchRowsWithJSON:(NSString *)patchesJson
{
  if (patchesJson.length == 0) {
    return;
  }
  NSData *data = [patchesJson dataUsingEncoding:NSUTF8StringEncoding];
  id parsed = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
  if ([parsed isKindOfClass:[NSArray class]]) {
    [self.pendingPatches addObjectsFromArray:(NSArray *)parsed];
  }
  [self schedulePatchFlush];
}

- (void)scrollToRowId:(NSString *)rowId animated:(BOOL)animated
{
  NSInteger index = [self.dataStore indexOfRowId:rowId];
  if (index == NSNotFound) {
    return;
  }
  NSIndexPath *indexPath = [NSIndexPath indexPathForRow:index inSection:0];
  if (animated) {
    [self.bodyTableView scrollToRowAtIndexPath:indexPath atScrollPosition:UITableViewScrollPositionTop animated:YES];
  } else {
    [self.bodyTableView scrollToRowAtIndexPath:indexPath atScrollPosition:UITableViewScrollPositionTop animated:NO];
    [self scrollViewDidScroll:self.bodyTableView];
  }
}

- (void)setSortColumnId:(NSString *)columnId direction:(NSString *)direction
{
  [self.dataStore sortByColumnId:columnId direction:direction columns:self.columns];
  [self updateSortHeaderTitles];
  [self reloadTables];
}

- (void)schedulePatchFlush
{
  if (self.patchFlushScheduled) {
    return;
  }
  self.patchFlushScheduled = YES;
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.016 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
    self.patchFlushScheduled = NO;
    [self flushPendingPatches];
  });
}

- (void)flushPendingPatches
{
  if (self.pendingPatches.count == 0) {
    return;
  }
  NSData *data = [NSJSONSerialization dataWithJSONObject:self.pendingPatches options:0 error:nil];
  [self.pendingPatches removeAllObjects];
  NSString *json = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
  NSSet<NSNumber *> *changed = [self.dataStore patchWithJSON:json columns:self.columns];
  if (changed.count == 0) {
    return;
  }
  if (changed.count == self.dataStore.rowCount) {
    [self reloadTables];
    return;
  }
  for (NSNumber *indexNumber in changed) {
    NSInteger index = indexNumber.integerValue;
    NSIndexPath *indexPath = [NSIndexPath indexPathForRow:index inSection:0];
    [self.bodyTableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationNone];
    [self.fixedTableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationNone];
  }
  [self updateSortHeaderTitles];
}

- (void)reloadTables
{
  [self.fixedTableView reloadData];
  [self.bodyTableView reloadData];
}

- (void)handleCornerTap
{
  MatrixGridColumn *column = self.columns.firstObject;
  if (column == nil || !column.sortable) {
    return;
  }
  [self handleHeaderTapForColumnId:column.columnId];
}

- (void)handleHeaderTap:(UITapGestureRecognizer *)gesture
{
  NSString *columnId = objc_getAssociatedObject(gesture.view, "columnId");
  if (columnId.length == 0) {
    return;
  }
  [self handleHeaderTapForColumnId:columnId];
}

- (void)handleHeaderTapForColumnId:(NSString *)columnId
{
  MatrixGridColumn *column = nil;
  for (MatrixGridColumn *item in self.columns) {
    if ([item.columnId isEqualToString:columnId]) {
      column = item;
      break;
    }
  }
  if (column == nil || !column.sortable) {
    return;
  }

  NSString *direction = @"asc";
  if ([self.dataStore.sortColumnId isEqualToString:columnId] &&
      [self.dataStore.sortDirection isEqualToString:@"asc"]) {
    direction = @"desc";
  }

  [self.dataStore sortByColumnId:columnId direction:direction columns:self.columns];
  [self updateSortHeaderTitles];
  [self reloadTables];

  if (self.onSort != nil) {
    self.onSort(columnId, direction);
  }
}

- (void)updateSortHeaderTitles
{
  MatrixGridColumn *frozenColumn = self.columns.firstObject;
  if (frozenColumn != nil) {
    NSString *indicator = @"";
    if ([frozenColumn.columnId isEqualToString:self.dataStore.sortColumnId]) {
      indicator = [self.dataStore.sortDirection isEqualToString:@"asc"] ? @" ▲" : @" ▼";
    }
    self.cornerLabel.text = [frozenColumn.title stringByAppendingString:indicator];
  }

  if (self.columns.count <= 1) {
    return;
  }
  NSArray<MatrixGridColumn *> *scrollable = [self.columns subarrayWithRange:NSMakeRange(1, self.columns.count - 1)];
  [scrollable enumerateObjectsUsingBlock:^(MatrixGridColumn *column, NSUInteger index, BOOL *stop) {
    UILabel *label = self.headerLabels[index];
    NSString *indicator = @"";
    if ([column.columnId isEqualToString:self.dataStore.sortColumnId]) {
      indicator = [self.dataStore.sortDirection isEqualToString:@"asc"] ? @" ▲" : @" ▼";
    }
    label.text = [column.title stringByAppendingString:indicator];
  }];
}

- (void)scheduleVisibleRangeDispatch
{
  if (self.onVisibleRangeChange == nil || self.visibleRangeScheduled) {
    return;
  }
  self.visibleRangeScheduled = YES;
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
    self.visibleRangeScheduled = NO;
    [self dispatchVisibleRangeIfNeeded];
  });
}

- (void)dispatchVisibleRangeIfNeeded
{
  if (self.onVisibleRangeChange == nil) {
    return;
  }
  NSArray<NSIndexPath *> *visible = [self.bodyTableView indexPathsForVisibleRows];
  if (visible.count == 0) {
    return;
  }
  NSInteger first = visible.firstObject.row;
  NSInteger last = visible.lastObject.row;
  NSMutableArray<NSString *> *rowIds = [NSMutableArray array];
  for (NSInteger index = first; index <= last; index++) {
    NSString *rowId = [self.dataStore rowIdAtIndex:index];
    if (rowId != nil) {
      [rowIds addObject:rowId];
    }
  }
  NSData *jsonData = [NSJSONSerialization dataWithJSONObject:rowIds options:0 error:nil];
  NSString *rowIdsJson = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
  self.onVisibleRangeChange(first, last, rowIdsJson ?: @"[]");
}

- (void)configureHeader
{
  for (UILabel *label in self.headerLabels) {
    [label removeFromSuperview];
  }
  [self.headerLabels removeAllObjects];

  if (self.columns.count <= 1) {
    return;
  }

  self.headerContainer.backgroundColor = self.theme.headerBackgroundColor;
  NSArray<MatrixGridColumn *> *scrollable = [self.columns subarrayWithRange:NSMakeRange(1, self.columns.count - 1)];

  CGFloat x = 0;
  for (MatrixGridColumn *column in scrollable) {
    UILabel *label = [UILabel new];
    label.text = column.title;
    label.textAlignment = NSTextAlignmentCenter;
    label.font = [UIFont boldSystemFontOfSize:self.theme.fontSize];
    label.textColor = self.theme.headerTextColor;
    label.frame = CGRectMake(x, 0, column.width, self.headerHeight);
    label.userInteractionEnabled = YES;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleHeaderTap:)];
    [label addGestureRecognizer:tap];
    objc_setAssociatedObject(label, "columnId", column.columnId, OBJC_ASSOCIATION_COPY_NONATOMIC);
    [self.headerContainer addSubview:label];
    [self.headerLabels addObject:label];
    x += column.width;
  }
  [self updateSortHeaderTitles];
  [self applyHorizontalScroll];
}

- (void)layoutSubviews
{
  [super layoutSubviews];

  CGFloat width = CGRectGetWidth(self.bounds);
  CGFloat height = CGRectGetHeight(self.bounds);
  if (width <= 0 || height <= 0 || self.columns.count == 0) {
    return;
  }

  self.cornerLabel.frame = CGRectMake(0, 0, self.frozenWidth, self.headerHeight);
  self.headerContainer.frame = CGRectMake(self.frozenWidth, 0, width - self.frozenWidth, self.headerHeight);
  self.fixedTableView.frame = CGRectMake(0, self.headerHeight, self.frozenWidth, height - self.headerHeight);
  self.bodyTableView.frame = CGRectMake(self.frozenWidth, self.headerHeight, width - self.frozenWidth, height - self.headerHeight);

  NSInteger scrollableWidth = 0;
  for (NSInteger index = 1; index < self.columns.count; index++) {
    scrollableWidth += self.columns[index].width;
  }
  self.maxScrollX = MAX(scrollableWidth - CGRectGetWidth(self.bodyTableView.bounds), 0);
  self.scrollX = MIN(self.scrollX, self.maxScrollX);
  [self applyHorizontalScroll];
}

- (void)applyHorizontalScroll
{
  self.headerContainer.transform = CGAffineTransformMakeTranslation(-self.scrollX, 0);
  for (MatrixGridBodyRowCell *cell in self.bodyTableView.visibleCells) {
    if ([cell isKindOfClass:[MatrixGridBodyRowCell class]]) {
      cell.contentContainer.transform = CGAffineTransformMakeTranslation(-self.scrollX, 0);
    }
  }
}

- (void)handleHorizontalPan:(UIPanGestureRecognizer *)gesture
{
  CGPoint translation = [gesture translationInView:self.bodyTableView];
  if (gesture.state == UIGestureRecognizerStateChanged) {
    self.scrollX = MIN(MAX(self.scrollX - translation.x, 0), self.maxScrollX);
    [gesture setTranslation:CGPointZero inView:self.bodyTableView];
    [self applyHorizontalScroll];
  }
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer
shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
  return YES;
}

#pragma mark - UITableView

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
  return [self.dataStore rowCount];
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
  return self.rowHeight;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
  MatrixGridRow *row = [self.dataStore rowAtIndex:indexPath.row];
  if (row == nil) {
    return [UITableViewCell new];
  }
  if (tableView == self.fixedTableView) {
    MatrixGridFixedRowCell *cell = [tableView dequeueReusableCellWithIdentifier:kFixedCellReuseId forIndexPath:indexPath];
    MatrixGridColumn *column = self.columns.firstObject;
    [cell.cellView applyTheme:self.theme];
    [cell.cellView bindText:row.cells[column.columnId] ?: @"" column:column theme:self.theme];
    if (cell.cellView.gestureRecognizers.count == 0) {
      UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleFixedTap:)];
      [cell.cellView addGestureRecognizer:tap];
      UILongPressGestureRecognizer *longPress =
          [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleFixedLongPress:)];
      [cell.cellView addGestureRecognizer:longPress];
      cell.cellView.userInteractionEnabled = YES;
    }
    objc_setAssociatedObject(cell.cellView, kRowIdKey, row.rowId, OBJC_ASSOCIATION_COPY_NONATOMIC);
    objc_setAssociatedObject(cell.cellView, kColumnIdKey, column.columnId, OBJC_ASSOCIATION_COPY_NONATOMIC);
    return cell;
  }

  MatrixGridBodyRowCell *cell = [tableView dequeueReusableCellWithIdentifier:kBodyCellReuseId forIndexPath:indexPath];
  [cell bindRow:row
        columns:self.columns
          theme:self.theme
        scrollX:self.scrollX
    onCellPress:self.onCellPress
onCellLongPress:self.onCellLongPress];
  return cell;
}

- (void)handleFixedTap:(UITapGestureRecognizer *)gesture
{
  if (self.onCellPress == nil) {
    return;
  }
  NSString *rowId = objc_getAssociatedObject(gesture.view, kRowIdKey);
  NSString *columnId = objc_getAssociatedObject(gesture.view, kColumnIdKey);
  self.onCellPress(rowId, columnId);
}

- (void)handleFixedLongPress:(UILongPressGestureRecognizer *)gesture
{
  if (gesture.state != UIGestureRecognizerStateBegan || self.onCellLongPress == nil) {
    return;
  }
  NSString *rowId = objc_getAssociatedObject(gesture.view, kRowIdKey);
  NSString *columnId = objc_getAssociatedObject(gesture.view, kColumnIdKey);
  self.onCellLongPress(rowId, columnId);
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView
{
  if (scrollView != self.bodyTableView || self.syncingScroll) {
    return;
  }
  self.syncingScroll = YES;
  self.fixedTableView.contentOffset = CGPointMake(0, scrollView.contentOffset.y);
  self.syncingScroll = NO;
  [self scheduleVisibleRangeDispatch];
}

@end
