#import "LexiconShuffle.h"

@implementation RelayLexiconShuffle {
    NSArray<NSArray<NSString *> *> *_words;
    NSArray<NSString *> *_names;
    NSMutableArray<NSNumber *> *_remaining;
    NSNumber *_last;
    NSUserDefaults *_defaults;
}
- (instancetype)initWithWords:(NSArray<NSArray<NSString *> *> *)words defaults:(NSUserDefaults *)defaults {
    if (!(self=[super init])) return nil;
    _words=[words copy];
    _defaults=defaults;
    NSDictionary *saved=[defaults dictionaryForKey:@"RELAYLexiconShuffle.v1"];
    NSMutableArray *names=[NSMutableArray arrayWithCapacity:words.count];
    for (NSArray *row in words) [names addObject:row[0]];
    _names=[names copy];
    if ([saved[@"names"] isEqual:_names]) {
        NSArray *remaining=saved[@"remaining"];
        NSMutableSet *unique=[NSMutableSet set];
        BOOL valid=[remaining isKindOfClass:NSArray.class] && remaining.count<=words.count;
        for (id n in (valid ? remaining : @[])) {
            if (![n isKindOfClass:NSNumber.class] || [n integerValue]<0 || [n unsignedIntegerValue]>=words.count || [unique containsObject:n]) {valid=NO;break;}
            [unique addObject:n];
        }
        NSNumber *last=saved[@"last"];
        if ([last isKindOfClass:NSNumber.class] && last.integerValue>=0 && last.unsignedIntegerValue<words.count && ![unique containsObject:last] && valid) {
            _remaining=[remaining mutableCopy]; _last=last;
        }
    }
    if (!_remaining) _remaining=[NSMutableArray array];
    return self;
}
- (NSArray<NSString *> *)nextWord {
    @synchronized(self) {
        if (!_words.count) return @[];
        if (!_remaining.count) {
            for (NSUInteger i=0;i<_words.count;i++) [_remaining addObject:@(i)];
            // Fisher-Yates shuffle; draw from the end.
            for (NSUInteger n=_remaining.count;n>1;n--) {
                NSUInteger j=arc4random_uniform((uint32_t)n);
                [_remaining exchangeObjectAtIndex:n-1 withObjectAtIndex:j];
            }
            // Prevent an immediate repeat across cycle boundaries.
            if (_remaining.count>1 && [_remaining.lastObject isEqual:_last])
                [_remaining exchangeObjectAtIndex:_remaining.count-1 withObjectAtIndex:arc4random_uniform((uint32_t)(_remaining.count-1))];
        }
        _last=_remaining.lastObject;
        [_remaining removeLastObject];
        [_defaults setObject:@{@"names":_names,@"remaining":[_remaining copy],@"last":_last} forKey:@"RELAYLexiconShuffle.v1"];
        return _words[_last.unsignedIntegerValue];
    }
}
@end
