#import "MatrixGridDataStore.h"

@interface MatrixGridDataStore ()
@property(nonatomic, strong) NSMutableDictionary<NSString *, MatrixGridRow *> *rowsById;
@property(nonatomic, strong) NSMutableArray<NSString *> *displayOrder;
@end

@implementation MatrixGridDataStore

- (instancetype)init
{
  self = [super init];
  if (self) {
    _rowsById = [NSMutableDictionary dictionary];
    _displayOrder = [NSMutableArray array];
    _sortDirection = @"asc";
  }
  return self;
}

- (void)setRows:(NSArray<MatrixGridRow *> *)rows
{
  [_rowsById removeAllObjects];
  [_displayOrder removeAllObjects];
  for (MatrixGridRow *row in rows) {
    _rowsById[row.rowId] = row;
    [_displayOrder addObject:row.rowId];
  }
  if (self.sortColumnId != nil) {
    // reapply after external setRows if sort active — handled by container
  }
}

- (NSInteger)rowCount
{
  return _displayOrder.count;
}

- (NSString *)rowIdAtIndex:(NSInteger)index
{
  if (index < 0 || index >= _displayOrder.count) {
    return nil;
  }
  return _displayOrder[index];
}

- (MatrixGridRow *)rowAtIndex:(NSInteger)index
{
  NSString *rowId = [self rowIdAtIndex:index];
  if (rowId == nil) {
    return nil;
  }
  return _rowsById[rowId];
}

- (NSInteger)indexOfRowId:(NSString *)rowId
{
  return [_displayOrder indexOfObject:rowId];
}

- (NSSet<NSNumber *> *)patchWithJSON:(NSString *)json columns:(NSArray<MatrixGridColumn *> *)columns
{
  if (json.length == 0) {
    return [NSSet set];
  }

  NSData *data = [json dataUsingEncoding:NSUTF8StringEncoding];
  id parsed = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
  if (![parsed isKindOfClass:[NSArray class]]) {
    return [NSSet set];
  }

  NSMutableSet<NSNumber *> *changed = [NSMutableSet set];
  BOOL needsResort = self.sortColumnId != nil;

  for (NSDictionary *item in (NSArray *)parsed) {
    if (![item isKindOfClass:[NSDictionary class]]) {
      continue;
    }
    NSString *rowId = item[@"rowId"];
    if (rowId.length == 0) {
      continue;
    }
    MatrixGridRow *row = _rowsById[rowId];
    if (row == nil) {
      continue;
    }
    NSDictionary *cells = item[@"cells"];
    if (![cells isKindOfClass:[NSDictionary class]]) {
      continue;
    }

    NSMutableDictionary<NSString *, NSString *> *merged = [row.cells mutableCopy];
    for (NSString *key in cells) {
      id value = cells[key];
      if (value == nil || value == [NSNull null]) {
        merged[key] = @"";
      } else if ([value isKindOfClass:[NSNumber class]]) {
        merged[key] = [(NSNumber *)value stringValue];
      } else {
        merged[key] = [value description];
      }
    }
    row.cells = merged;
    NSInteger index = [_displayOrder indexOfObject:rowId];
    if (index != NSNotFound) {
      [changed addObject:@(index)];
    }
  }

  if (needsResort && changed.count > 0) {
    [self sortByColumnId:self.sortColumnId direction:self.sortDirection columns:columns];
    NSMutableSet<NSNumber *> *all = [NSMutableSet set];
    for (NSInteger i = 0; i < _displayOrder.count; i++) {
      [all addObject:@(i)];
    }
    return all;
  }

  return changed;
}

- (void)sortByColumnId:(NSString *)columnId
             direction:(NSString *)direction
               columns:(NSArray<MatrixGridColumn *> *)columns
{
  self.sortColumnId = columnId;
  self.sortDirection = direction;

  MatrixGridColumn *column = nil;
  for (MatrixGridColumn *item in columns) {
    if ([item.columnId isEqualToString:columnId]) {
      column = item;
      break;
    }
  }

  BOOL ascending = [direction isEqualToString:@"asc"];
  NSString *cellType = column.cellType ?: @"text";
  BOOL numeric = [cellType isEqualToString:@"number"] || [cellType isEqualToString:@"price"] ||
      [cellType isEqualToString:@"percent"];

  [_displayOrder sortUsingComparator:^NSComparisonResult(NSString *leftId, NSString *rightId) {
    NSString *leftValue = self.rowsById[leftId].cells[columnId] ?: @"";
    NSString *rightValue = self.rowsById[rightId].cells[columnId] ?: @"";
    NSComparisonResult result;
    if (numeric) {
      double leftNumber = [[leftValue stringByReplacingOccurrencesOfString:@"%" withString:@""] doubleValue];
      double rightNumber = [[rightValue stringByReplacingOccurrencesOfString:@"%" withString:@""] doubleValue];
      if (leftNumber < rightNumber) {
        result = NSOrderedAscending;
      } else if (leftNumber > rightNumber) {
        result = NSOrderedDescending;
      } else {
        result = NSOrderedSame;
      }
    } else {
      result = [leftValue compare:rightValue options:NSCaseInsensitiveSearch];
    }
    return ascending ? result : (result == NSOrderedAscending ? NSOrderedDescending
                                                              : (result == NSOrderedDescending
                                                                     ? NSOrderedAscending
                                                                     : NSOrderedSame));
  }];
}

@end
