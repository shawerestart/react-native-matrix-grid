#import <UIKit/UIKit.h>
#import "MatrixGridModels.h"

NS_ASSUME_NONNULL_BEGIN

@interface MatrixGridCellView : UIView
- (void)applyTheme:(MatrixGridTheme *)theme;
- (void)bindText:(NSString *)text
          column:(MatrixGridColumn *)column
           theme:(MatrixGridTheme *)theme;
@end

NS_ASSUME_NONNULL_END
