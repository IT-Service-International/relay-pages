#import <Foundation/Foundation.h>
@interface RelayLexiconShuffle : NSObject
- (instancetype)initWithWords:(NSArray<NSArray<NSString *> *> *)words defaults:(NSUserDefaults *)defaults;
- (NSArray<NSString *> *)nextWord;
@end
