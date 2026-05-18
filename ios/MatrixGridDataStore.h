#import <Foundation/Foundation.h>
#import "MatrixGridModels.h"

NS_ASSUME_NONNULL_BEGIN

@interface MatrixGridDataStore : NSObject
@property(nonatomic, copy, nullable) NSString *sortColumnId;
@property(nonatomic, copy) NSString *sortDirection;

- (void)setRows:(NSArray<MatrixGridRow *> *)rows;
- (NSInteger)rowCount;
- (nullable NSString *)rowIdAtIndex:(NSInteger)index;
- (nullable MatrixGridRow *)rowAtIndex:(NSInteger)index;
- (NSInteger)indexOfRowId:(NSString *)rowId;

- (NSSet<NSNumber *> *)patchWithJSON:(NSString *)json columns:(NSArray<MatrixGridColumn *> *)columns;
- (void)sortByColumnId:(NSString *)columnId
             direction:(NSString *)direction
               columns:(NSArray<MatrixGridColumn *> *)columns;
@end

NS_ASSUME_NONNULL_END
