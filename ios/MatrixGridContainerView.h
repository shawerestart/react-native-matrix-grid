#import <UIKit/UIKit.h>
#import "MatrixGridModels.h"

NS_ASSUME_NONNULL_BEGIN

typedef void (^MatrixGridCellEventHandler)(NSString *rowId, NSString *columnId);
typedef void (^MatrixGridSortEventHandler)(NSString *columnId, NSString *direction);
typedef void (^MatrixGridVisibleRangeHandler)(NSInteger firstRowIndex, NSInteger lastRowIndex, NSString *rowIdsJson);

@interface MatrixGridContainerView : UIView
@property(nonatomic, copy, nullable) MatrixGridCellEventHandler onCellPress;
@property(nonatomic, copy, nullable) MatrixGridCellEventHandler onCellLongPress;
@property(nonatomic, copy, nullable) MatrixGridSortEventHandler onSort;
@property(nonatomic, copy, nullable) MatrixGridVisibleRangeHandler onVisibleRangeChange;

- (void)updateWithColumns:(NSArray<MatrixGridColumn *> *)columns
                     rows:(NSArray<MatrixGridRow *> *)rows
                    theme:(MatrixGridTheme *)theme
                rowHeight:(CGFloat)rowHeight
             headerHeight:(CGFloat)headerHeight;

- (void)patchRowsWithJSON:(NSString *)patchesJson;
- (void)scrollToRowId:(NSString *)rowId animated:(BOOL)animated;
- (void)setSortColumnId:(NSString *)columnId direction:(NSString *)direction;
@end

NS_ASSUME_NONNULL_END
