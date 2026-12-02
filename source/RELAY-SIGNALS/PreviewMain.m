#import <Cocoa/Cocoa.h>
#import <ScreenSaver/ScreenSaver.h>
@interface PreviewController:NSObject<NSApplicationDelegate,NSWindowDelegate>
@property NSWindow *window;
@property ScreenSaverView *view;
@property id keyMonitor;
@end
@implementation PreviewController
-(void)applicationDidFinishLaunching:(NSNotification*)notification{
 NSRect frame=NSMakeRect(0,0,1120,700);self.window=[[NSWindow alloc]initWithContentRect:frame styleMask:NSWindowStyleMaskTitled|NSWindowStyleMaskClosable|NSWindowStyleMaskResizable|NSWindowStyleMaskMiniaturizable backing:NSBackingStoreBuffered defer:NO];self.window.title=@"RELAY SIGNALS — Preview";self.window.delegate=self;self.window.minSize=NSMakeSize(500,310);Class cls=NSClassFromString(@"RELAYSignalsView");self.view=[[cls alloc]initWithFrame:frame isPreview:NO];self.view.autoresizingMask=NSViewWidthSizable|NSViewHeightSizable;self.window.contentView=self.view;[self.window center];[self.window makeKeyAndOrderFront:nil];[self.view startAnimation];[NSApp activateIgnoringOtherApps:YES];__weak typeof(self) weak=self;self.keyMonitor=[NSEvent addLocalMonitorForEventsMatchingMask:NSEventMaskKeyDown handler:^NSEvent*(NSEvent *event){NSString *c=event.charactersIgnoringModifiers.lowercaseString;PreviewController *strong=weak;if([c isEqualToString:@"f"]){[strong.window toggleFullScreen:nil];return nil;}if(event.keyCode==53){if(strong.window.styleMask&NSWindowStyleMaskFullScreen)[strong.window toggleFullScreen:nil];else [NSApp terminate:nil];return nil;}if(c.length==1&&[c characterAtIndex:0]>='0'&&[c characterAtIndex:0]<='4'){[strong.view setValue:@([c integerValue]) forKey:@"sceneMode"];[strong.view setValue:@(NSProcessInfo.processInfo.systemUptime) forKey:@"started"];return nil;}if([c isEqualToString:@"p"]){NSString *v=[strong.view valueForKey:@"paletteMode"];NSString *next=[v isEqualToString:@"Auto"]?@"SLATE":[v isEqualToString:@"SLATE"]?@"CRT":@"Auto";[strong.view setValue:next forKey:@"paletteMode"];return nil;}return event;}];}
-(BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication*)sender{return YES;}
-(void)applicationWillTerminate:(NSNotification*)notification{[self.view stopAnimation];if(self.keyMonitor)[NSEvent removeMonitor:self.keyMonitor];}
@end
int main(int argc,const char **argv){@autoreleasepool{NSApplication *app=NSApplication.sharedApplication;[app setActivationPolicy:NSApplicationActivationPolicyRegular];PreviewController *controller=[PreviewController new];app.delegate=controller;[app run];}return 0;}
