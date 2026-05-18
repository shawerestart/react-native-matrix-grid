#import <Foundation/Foundation.h>
#import "MatrixGridModels.h"

NS_ASSUME_NONNULL_BEGIN

@interface MatrixGridParser : NSObject
+ (NSArray<MatrixGridColumn *> *)columnsFromArray:(NSArray *)array;
+ (NSArray<MatrixGridRow *> *)rowsFromJSONString:(NSString *)json;
+ (MatrixGridTheme *)themeFromDictionary:(NSDictionary *)dictionary;
@end

NS_ASSUME_NONNULL_END
