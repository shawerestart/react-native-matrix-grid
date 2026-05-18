#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface MatrixGridColumn : NSObject
@property(nonatomic, copy) NSString *columnId;
@property(nonatomic, copy) NSString *title;
@property(nonatomic, assign) NSInteger width;
@property(nonatomic, copy) NSString *align;
@property(nonatomic, assign) BOOL sortable;
@property(nonatomic, copy) NSString *cellType;
@end

@interface MatrixGridRow : NSObject
@property(nonatomic, copy) NSString *rowId;
@property(nonatomic, copy) NSDictionary<NSString *, NSString *> *cells;
@end

@interface MatrixGridTheme : NSObject
@property(nonatomic, strong) UIColor *backgroundColor;
@property(nonatomic, strong) UIColor *headerBackgroundColor;
@property(nonatomic, strong) UIColor *headerTextColor;
@property(nonatomic, strong) UIColor *cellTextColor;
@property(nonatomic, strong) UIColor *borderColor;
@property(nonatomic, strong) UIColor *riseColor;
@property(nonatomic, strong) UIColor *fallColor;
@property(nonatomic, strong) UIColor *flatColor;
@property(nonatomic, assign) CGFloat fontSize;
@property(nonatomic, assign) CGFloat minFontSize;
@end

NS_ASSUME_NONNULL_END
