#import <Foundation/Foundation.h>
#import "LexiconShuffle.h"
int main(int argc,const char **argv) {
 @autoreleasepool {
 NSArray *words=[NSJSONSerialization JSONObjectWithData:[NSData dataWithContentsOfFile:@"Lexicon.json"] options:0 error:nil];
 if(words.count!=500) return 2;
 NSString *suite=[@"nl.n0hup.relay.signals.test." stringByAppendingString:NSUUID.UUID.UUIDString];
 NSUserDefaults *prefs=[[NSUserDefaults alloc] initWithSuiteName:suite];
 RelayLexiconShuffle *bag=[[RelayLexiconShuffle alloc] initWithWords:words defaults:prefs];
 NSString *last=nil;
 for(int cycle=0;cycle<3;cycle++){
 NSMutableSet *set=[NSMutableSet set];
 for(int i=0;i<500;i++){
 if(i==250) bag=[[RelayLexiconShuffle alloc] initWithWords:words defaults:prefs];
 NSString *word=[bag nextWord][0];
 if([set containsObject:word]||[last isEqualToString:word]) return 3;
 [set addObject:word];last=word;
 }
 if(set.count!=500) return 4;
 }
 [prefs removePersistentDomainForName:suite];
 puts("PASS: 3 cycles x 500 unique words; restart at midpoint; no adjacent repeats.");
 }
 return 0;
}
