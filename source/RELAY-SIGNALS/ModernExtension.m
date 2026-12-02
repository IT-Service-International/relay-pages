#import <Cocoa/Cocoa.h>
#import <ScreenSaver/ScreenSaver.h>
#import <os/log.h>
// ScreenSaver extension classes: undocumented Apple framework interface.
// Reference: AerialScreensaver/AppexSaverMinimal (MIT), Guillaume Louel.
@interface ScreenSaverExtension : NSObject @end
@interface ScreenSaverViewController : NSViewController @end
@interface RELAYExtension : ScreenSaverExtension @end
@implementation RELAYExtension
- (instancetype)init { if ((self=[super init])) os_log(OS_LOG_DEFAULT,"RELAY SIGNALS extension initialized"); return self; }
@end
@interface RELAYViewController : ScreenSaverViewController @end
@implementation RELAYViewController
- (void)loadView {
    ScreenSaverView *v=[[NSClassFromString(@"RELAYSignalsView") alloc] initWithFrame:NSZeroRect isPreview:NO];
    v.autoresizingMask=NSViewWidthSizable|NSViewHeightSizable;
    self.view=v;
    os_log(OS_LOG_DEFAULT,"RELAY SIGNALS view loaded");
}
@end
extern int NSExtensionMain(int argc, const char **argv);
int main(int argc,const char **argv){return NSExtensionMain(argc,argv);}
