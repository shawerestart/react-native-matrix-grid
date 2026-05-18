#import "MatrixGridParser.h"
#import <React/RCTConvert.h>

@implementation MatrixGridParser

+ (NSArray<MatrixGridColumn *> *)columnsFromArray:(NSArray *)array
{
  if (array == nil) {
    return @[];
  }

  NSMutableArray<MatrixGridColumn *> *columns = [NSMutableArray arrayWithCapacity:array.count];
  for (NSDictionary *item in array) {
    if (![item isKindOfClass:[NSDictionary class]]) {
      continue;
    }
    MatrixGridColumn *column = [MatrixGridColumn new];
    column.columnId = item[@"id"] ?: @"";
    column.title = item[@"title"] ?: @"";
    column.width = [item[@"width"] integerValue];
    column.align = item[@"align"] ?: @"left";
    column.sortable = [item[@"sortable"] boolValue];
    column.cellType = item[@"cellType"] ?: @"text";
    [columns addObject:column];
  }
  return columns;
}

+ (NSArray<MatrixGridRow *> *)rowsFromJSONString:(NSString *)json
{
  if (json.length == 0) {
    return @[];
  }

  NSData *data = [json dataUsingEncoding:NSUTF8StringEncoding];
  if (data == nil) {
    return @[];
  }

  id parsed = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
  if (![parsed isKindOfClass:[NSArray class]]) {
    return @[];
  }

  NSMutableArray<MatrixGridRow *> *rows = [NSMutableArray array];
  NSInteger index = 0;
  for (NSDictionary *item in (NSArray *)parsed) {
    if (![item isKindOfClass:[NSDictionary class]]) {
      continue;
    }
    MatrixGridRow *row = [MatrixGridRow new];
    row.rowId = item[@"id"] ?: [NSString stringWithFormat:@"%ld", (long)index];
    NSDictionary *cells = item[@"cells"];
    if (![cells isKindOfClass:[NSDictionary class]]) {
      row.cells = @{};
    } else {
      NSMutableDictionary<NSString *, NSString *> *normalized = [NSMutableDictionary dictionary];
      for (NSString *key in cells) {
        id value = cells[key];
        if (value == nil || value == [NSNull null]) {
          normalized[key] = @"";
        } else if ([value isKindOfClass:[NSNumber class]]) {
          normalized[key] = [(NSNumber *)value stringValue];
        } else {
          normalized[key] = [value description];
        }
      }
      row.cells = normalized;
    }
    [rows addObject:row];
    index += 1;
  }
  return rows;
}

+ (MatrixGridTheme *)themeFromDictionary:(NSDictionary *)dictionary
{
  MatrixGridTheme *theme = [MatrixGridTheme new];
  theme.backgroundColor = [RCTConvert UIColor:dictionary[@"backgroundColor"]] ?: UIColor.whiteColor;
  theme.headerBackgroundColor =
      [RCTConvert UIColor:dictionary[@"headerBackgroundColor"]] ?: [UIColor colorWithRed:0.96 green:0.965 blue:0.973 alpha:1];
  theme.headerTextColor = [RCTConvert UIColor:dictionary[@"headerTextColor"]] ?: [UIColor colorWithWhite:0.4 alpha:1];
  theme.cellTextColor = [RCTConvert UIColor:dictionary[@"cellTextColor"]] ?: [UIColor colorWithWhite:0.1 alpha:1];
  theme.borderColor = [RCTConvert UIColor:dictionary[@"borderColor"]] ?: [UIColor colorWithWhite:0.91 alpha:1];
  theme.riseColor = [RCTConvert UIColor:dictionary[@"riseColor"]] ?: [UIColor colorWithRed:0.9 green:0.27 blue:0.27 alpha:1];
  theme.fallColor = [RCTConvert UIColor:dictionary[@"fallColor"]] ?: [UIColor colorWithRed:0 green:0.66 blue:0.33 alpha:1];
  theme.flatColor = [RCTConvert UIColor:dictionary[@"flatColor"]] ?: [UIColor colorWithWhite:0.6 alpha:1];
  theme.fontSize = dictionary[@"fontSize"] != nil ? [dictionary[@"fontSize"] doubleValue] : 15.0;
  theme.minFontSize = dictionary[@"minFontSize"] != nil ? [dictionary[@"minFontSize"] doubleValue] : theme.fontSize * 0.75;
  return theme;
}

@end
