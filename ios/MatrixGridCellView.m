#import "MatrixGridCellView.h"

@interface MatrixGridCellView ()
@property(nonatomic, strong) UILabel *label;
@property(nonatomic, strong) MatrixGridTheme *theme;
@end

@implementation MatrixGridCellView

- (instancetype)initWithFrame:(CGRect)frame
{
  self = [super initWithFrame:frame];
  if (self) {
    _label = [[UILabel alloc] initWithFrame:CGRectZero];
    _label.numberOfLines = 1;
    _label.lineBreakMode = NSLineBreakByClipping;
    _label.adjustsFontSizeToFitWidth = NO;
    [self addSubview:_label];
  }
  return self;
}

- (void)layoutSubviews
{
  [super layoutSubviews];
  CGFloat padding = 10.0;
  self.label.frame = CGRectMake(padding, 0, CGRectGetWidth(self.bounds) - padding * 2, CGRectGetHeight(self.bounds));
}

- (void)applyTheme:(MatrixGridTheme *)theme
{
  _theme = theme;
}

- (void)bindText:(NSString *)text
          column:(MatrixGridColumn *)column
           theme:(MatrixGridTheme *)theme
{
  self.theme = theme;
  self.label.text = text;
  self.label.textColor = [self textColorForValue:text cellType:column.cellType theme:theme];

  NSTextAlignment alignment = NSTextAlignmentLeft;
  if ([column.align isEqualToString:@"right"]) {
    alignment = NSTextAlignmentRight;
  } else if ([column.align isEqualToString:@"center"]) {
    alignment = NSTextAlignmentCenter;
  }
  self.label.textAlignment = alignment;

  CGFloat padding = 10.0;
  CGFloat maxWidth = MAX(column.width - padding * 2, 1);
  CGFloat fontSize = theme.fontSize;
  self.label.font = [UIFont systemFontOfSize:fontSize];

  while (fontSize > theme.minFontSize) {
    self.label.font = [UIFont systemFontOfSize:fontSize];
    CGSize size = [text sizeWithAttributes:@{NSFontAttributeName : self.label.font}];
    if (size.width <= maxWidth) {
      break;
    }
    fontSize -= 1.0;
  }
}

- (UIColor *)textColorForValue:(NSString *)text cellType:(NSString *)cellType theme:(MatrixGridTheme *)theme
{
  if (!([cellType isEqualToString:@"price"] || [cellType isEqualToString:@"percent"])) {
    return theme.cellTextColor;
  }

  NSString *normalized = [[text stringByReplacingOccurrencesOfString:@"%" withString:@""]
      stringByReplacingOccurrencesOfString:@"," withString:@""];
  double numeric = [normalized doubleValue];
  if (numeric > 0) {
    return theme.riseColor;
  }
  if (numeric < 0) {
    return theme.fallColor;
  }
  return theme.flatColor;
}

@end
