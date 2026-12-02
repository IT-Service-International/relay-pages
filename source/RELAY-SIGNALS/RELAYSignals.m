#import <Cocoa/Cocoa.h>
#import <ScreenSaver/ScreenSaver.h>
#import <mach/mach.h>
#import <sys/sysctl.h>
#import <ifaddrs.h>
#import <net/if.h>
#import <math.h>
#import "LexiconShuffle.h"
#import "SceneSchedule.h"

static NSColor *C(unsigned n){return [NSColor colorWithSRGBRed:((n>>16)&255)/255. green:((n>>8)&255)/255. blue:(n&255)/255. alpha:1];}
static NSFont *F(CGFloat size, BOOL bold){return [NSFont fontWithName:bold?@"Menlo-Bold":@"Menlo-Regular" size:size] ?: [NSFont monospacedSystemFontOfSize:size weight:bold?NSFontWeightSemibold:NSFontWeightRegular];}
static void T(NSString *s, CGFloat x, CGFloat y, CGFloat size, NSColor *color, BOOL bold){[s drawAtPoint:NSMakePoint(x,y) withAttributes:@{NSFontAttributeName:F(size,bold),NSForegroundColorAttributeName:color}];}
static void Line(NSPoint a, NSPoint b, NSColor *c, CGFloat width){[c setStroke]; NSBezierPath *p=[NSBezierPath bezierPath];p.lineWidth=width;[p moveToPoint:a];[p lineToPoint:b];[p stroke];}
static void Dot(NSPoint a,CGFloat r,NSColor *c){[c setFill];[[NSBezierPath bezierPathWithOvalInRect:NSMakeRect(a.x-r,a.y-r,2*r,2*r)] fill];}
static NSString *RelayDuration(NSTimeInterval seconds){long n=(long)MAX(0,seconds);return [NSString stringWithFormat:@"%ldd %02ldh %02ldm",n/86400,(n/3600)%24,(n/60)%60];}

@interface RELAYSignalsView : ScreenSaverView
@property NSTimeInterval started,lastSample;
@property NSArray *lexicon;
@property RelayLexiconShuffle *shuffle;
@property NSArray *currentWord;
@property NSInteger lexiconSlot;
@property NSWindow *sheet;
@property NSPopUpButton *paletteMenu;
@property NSPopUpButton *sceneMenu;
@property NSButton *metricsToggle;
@property NSString *paletteMode;
@property NSInteger sceneMode;
@property BOOL showMetrics;
@property double cpu, memoryGiB;
@property BOOL cpuKnown, memoryKnown, net4, net6;
@property uint64_t lastTotal,lastIdle;
@property NSDateFormatter *clock;
@end
@implementation RELAYSignalsView
- (BOOL)isFlipped{return YES;}
- (ScreenSaverDefaults*)prefs{return [ScreenSaverDefaults defaultsForModuleWithName:@"nl.n0hup.relay.signals"];}
- (void)readPrefs{ScreenSaverDefaults *d=[self prefs];[d registerDefaults:@{@"palette":@"Auto",@"scene":@0,@"metrics":@YES}];self.paletteMode=[d stringForKey:@"palette"];self.sceneMode=MAX(0,MIN(4,[d integerForKey:@"scene"]));self.showMetrics=[d boolForKey:@"metrics"];}
- (instancetype)initWithFrame:(NSRect)frame isPreview:(BOOL)preview{if((self=[super initWithFrame:frame isPreview:preview])){[self setAnimationTimeInterval:1.0/(preview?15:24)];self.started=NSProcessInfo.processInfo.systemUptime;[self readPrefs];NSURL *url=[[NSBundle bundleForClass:self.class] URLForResource:@"Lexicon" withExtension:@"json"];NSData *data=url?[NSData dataWithContentsOfURL:url]:nil;self.lexicon=data?[NSJSONSerialization JSONObjectWithData:data options:0 error:nil]:nil;if(!self.lexicon.count)self.lexicon=@[@[@"signal",@"Information carried through a medium.",@"Signal",@"Signaal",@"Siqnal",@"Сигнал"]];self.lexiconSlot=-1;
 static RelayLexiconShuffle *sharedShuffle;
 static dispatch_once_t shuffleOnce;
 dispatch_once(&shuffleOnce, ^{ sharedShuffle=[[RelayLexiconShuffle alloc] initWithWords:self.lexicon defaults:NSUserDefaults.standardUserDefaults]; });
 self.shuffle=sharedShuffle;
 self.clock=[NSDateFormatter new];self.clock.dateFormat=@"HH:mm:ss";}return self;}
- (void)startAnimation{[super startAnimation];self.started=NSProcessInfo.processInfo.systemUptime;self.lastSample=0;self.lastTotal=0;self.lexiconSlot=-1;[self readPrefs];}
- (void)animateOneFrame{NSTimeInterval now=NSProcessInfo.processInfo.systemUptime;if(self.showMetrics&&now-self.lastSample>=2){[self sample];self.lastSample=now;}[self setNeedsDisplay:YES];}
- (void)sample{mach_port_t host=mach_host_self();host_cpu_load_info_data_t load;mach_msg_type_number_t count=HOST_CPU_LOAD_INFO_COUNT;if(host_statistics(host,HOST_CPU_LOAD_INFO,(host_info_t)&load,&count)==KERN_SUCCESS){uint64_t total=0;for(int i=0;i<CPU_STATE_MAX;i++)total+=load.cpu_ticks[i];uint64_t idle=load.cpu_ticks[CPU_STATE_IDLE];if(self.lastTotal&&total>self.lastTotal&&idle>=self.lastIdle){self.cpu=100.0*(1.0-(double)(idle-self.lastIdle)/(total-self.lastTotal));self.cpu=MAX(0,MIN(100,self.cpu));self.cpuKnown=YES;}self.lastTotal=total;self.lastIdle=idle;}
 vm_statistics64_data_t vm;count=HOST_VM_INFO64_COUNT;vm_size_t page=0;if(host_page_size(host,&page)==KERN_SUCCESS&&host_statistics64(host,HOST_VM_INFO64,(host_info64_t)&vm,&count)==KERN_SUCCESS){self.memoryGiB=(double)(vm.active_count+vm.wire_count+vm.compressor_page_count)*page/1073741824.0;self.memoryKnown=YES;}
 mach_port_deallocate(mach_task_self(),host);self.net4=NO;self.net6=NO;struct ifaddrs *head=NULL;if(getifaddrs(&head)==0){for(struct ifaddrs *a=head;a;a=a->ifa_next){if(!a->ifa_addr||!(a->ifa_flags&IFF_UP)||(a->ifa_flags&IFF_LOOPBACK))continue;if(a->ifa_addr->sa_family==AF_INET)self.net4=YES;if(a->ifa_addr->sa_family==AF_INET6){struct sockaddr_in6 *v=(struct sockaddr_in6*)a->ifa_addr;if(!IN6_IS_ADDR_LINKLOCAL(&v->sin6_addr))self.net6=YES;}}freeifaddrs(head);}}
- (void)drawRect:(NSRect)rect{
 CGFloat w=self.bounds.size.width,h=self.bounds.size.height;if(w<=0||h<=0)return;
 double elapsed=MAX(0,NSProcessInfo.processInfo.systemUptime-self.started);RelaySceneTiming timing=RelayTiming(elapsed,(int)self.sceneMode);NSInteger scene=timing.scene;double phase=timing.phase;BOOL crt=[self.paletteMode isEqualToString:@"CRT"]||([self.paletteMode isEqualToString:@"Auto"]&&scene==1);NSColor *fg=crt?C(0xA4C9A9):C(0xF0F5FA),*accent=crt?C(0x8CF5A4):C(0xA7D2F2),*muted=crt?C(0x73927A):C(0xB7C8D9);NSGradient *gradient=[[NSGradient alloc]initWithStartingColor:crt?C(0x0A110C):C(0x516980) endingColor:crt?C(0x15281B):C(0x233A51)];[gradient drawInRect:self.bounds angle:45];
 [NSGraphicsContext saveGraphicsState];CGFloat scale=MIN(w/1280.0,h/720.0);NSAffineTransform *tr=[NSAffineTransform transform];[tr translateXBy:(w-1280*scale)/2 yBy:(h-720*scale)/2];[tr scaleBy:scale];[tr concat];
 NSArray *names=@[@"SIGNAL PATHS",@"TERMINAL",@"SYSTEM STATUS",@"LEXICON"];
 // Gently drifting content prevents a fixed bright logo.
 CGFloat drift=7*sin(elapsed/19.0);T(@"n0hup // RELAY",66+drift,47,23,fg,YES);T([NSString stringWithFormat:@"SIGNALS  /  0%ld",(long)(scene+1)],66,80,13,muted,NO);T(names[scene],950,55,15,accent,YES);
 Line(NSMakePoint(66,113),NSMakePoint(1214,113),[muted colorWithAlphaComponent:.4],1);
 CGFloat fade=self.sceneMode?1:MIN(1,MIN(phase/0.8,(timing.duration-phase)/0.8));fade=MAX(.05,fade);NSColor *ink=[fg colorWithAlphaComponent:fade],*signal=[accent colorWithAlphaComponent:fade],*dim=[muted colorWithAlphaComponent:fade];
 if(scene==0){for(int i=0;i<6;i++){CGFloat y=178+i*67;NSPoint a=NSMakePoint(72,y+160),b=NSMakePoint(410+i*25,y+160),c=NSMakePoint(680+i*13,y),d=NSMakePoint(1215,y);NSColor *lc=[dim colorWithAlphaComponent:.35];Line(a,b,lc,1.5);Line(b,c,lc,1.5);Line(c,d,lc,1.5);Dot(c,4,dim);double u=fmod(elapsed*.13+i*.18,1);NSPoint p;if(u<.33){double f=u/.33;p=NSMakePoint(a.x+(b.x-a.x)*f,a.y);}else if(u<.66){double f=(u-.33)/.33;p=NSMakePoint(b.x+(c.x-b.x)*f,b.y+(c.y-b.y)*f);}else{double f=(u-.66)/.34;p=NSMakePoint(c.x+(d.x-c.x)*f,c.y);}Dot(p,7,[signal colorWithAlphaComponent:.2]);Dot(p,3.5,signal);}T(@"KEEP THE CHANNEL OPEN.",72,180,25,ink,YES);T(@"One route fails. Another carries the signal.",72,220,16,dim,NO);}
 else if(scene==1){NSArray *lines=@[@"$ relay status",@"[OK] archive mounted",@"[OK] signal path initialized",@"[OK] alternate channel available",@"[INFO] continuity check complete",@"$ echo 'Connection lost. Mission continues.'",@"Connection lost. Mission continues.",@"$ "];T(@"RLY-01 / SIMULATED TERMINAL",84,165,18,signal,YES);NSInteger count=MIN(lines.count,(NSInteger)(phase/1.7)+1);for(NSInteger i=0;i<count;i++){NSString *s=lines[i];if(i==count-1&&fmod(elapsed,1.0)<.5)s=[s stringByAppendingString:@"_"];T(s,84,218+i*41,22,i==0?signal:ink,NO);} }
 else if(scene==2){T([self.clock stringFromDate:[NSDate date]],82,156,83,ink,YES);T(@"LOCAL TIME",88,254,14,dim,NO);T(@"SYSTEM UPTIME",88,316,15,dim,YES);T(RelayDuration(NSProcessInfo.processInfo.systemUptime),88,346,29,ink,NO);T(@"CPU / LOCAL SAMPLE",680,185,15,dim,YES);NSString *cpu=self.showMetrics&&self.cpuKnown?[NSString stringWithFormat:@"%05.1f%%",self.cpu]:@"—";T(cpu,680,215,44,ink,YES);[[dim colorWithAlphaComponent:.25] setFill];NSRectFill(NSMakeRect(680,278,465,7));[signal setFill];if(self.showMetrics&&self.cpuKnown)NSRectFill(NSMakeRect(680,278,465*self.cpu/100,7));T(@"MEMORY / ACTIVE + WIRED + COMPRESSED",680,321,14,dim,YES);T(self.showMetrics&&self.memoryKnown?[NSString stringWithFormat:@"%.1f GiB",self.memoryGiB]:@"—",680,352,31,ink,NO);T(@"NETWORK / INTERFACE ADDRESS PRESENCE",88,440,14,dim,YES);T(self.showMetrics?[NSString stringWithFormat:@"IPv4: %@     IPv6: %@",self.net4?@"YES":@"NO",self.net6?@"YES":@"NO"]:@"Metrics disabled",88,477,22,ink,NO);T(@"Local interface status only; internet reachability is not tested.",88,519,13,dim,NO);}
 else {NSInteger slot=(NSInteger)timing.wordSlot;if(!self.currentWord||slot!=self.lexiconSlot){self.currentWord=[self.shuffle nextWord];self.lexiconSlot=slot;}NSArray *e=self.currentWord;T(@"WORD / DEFINITION",84,161,15,dim,YES);CGFloat wordSize=MIN(66.0,1080.0/MAX(1,[e[0] length])*1.55);T(e[0],82,205,wordSize,signal,YES);NSDictionary *attr=@{NSFontAttributeName:F(24,NO),NSForegroundColorAttributeName:ink};[e[1] drawInRect:NSMakeRect(88,307,1080,90) withAttributes:attr];NSArray *langs=@[@"DE",@"NL",@"AZ",@"RU"];for(int i=0;i<4;i++){CGFloat x=88+(i%2)*560,y=420+(i/2)*65;T(langs[i],x,y,13,dim,YES);CGFloat ts=MIN(21.0,470.0/MAX(1,[e[i+2] length])*1.55);T(e[i+2],x+59,y-4,ts,ink,NO);}}
 Line(NSMakePoint(66,648),NSMakePoint(1214,648),[muted colorWithAlphaComponent:.35],1);T(@"Connection lost. Mission continues.",66+drift,668,14,fg,NO);T(@"n0hup.nl  /  v1.2.1",1000,668,13,muted,NO);[NSGraphicsContext restoreGraphicsState];
}
- (BOOL)hasConfigureSheet{return YES;}
- (NSWindow*)configureSheet{if(!self.sheet){self.sheet=[[NSWindow alloc]initWithContentRect:NSMakeRect(0,0,450,235) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];self.sheet.title=@"RELAY SIGNALS";NSView *v=self.sheet.contentView;NSTextField *label=[NSTextField labelWithString:@"Palette"];label.frame=NSMakeRect(24,184,130,22);[v addSubview:label];self.paletteMenu=[[NSPopUpButton alloc]initWithFrame:NSMakeRect(158,180,262,30)];[self.paletteMenu addItemsWithTitles:@[@"Auto",@"SLATE",@"CRT"]];[v addSubview:self.paletteMenu];label=[NSTextField labelWithString:@"Scene"];label.frame=NSMakeRect(24,140,130,22);[v addSubview:label];self.sceneMenu=[[NSPopUpButton alloc]initWithFrame:NSMakeRect(158,136,262,30)];[self.sceneMenu addItemsWithTitles:@[@"Rotate all scenes",@"Signal Paths",@"Terminal",@"System Status",@"Lexicon"]];[v addSubview:self.sceneMenu];self.metricsToggle=[NSButton checkboxWithTitle:@"Show local system metrics (no network requests)" target:nil action:NULL];self.metricsToggle.frame=NSMakeRect(24,93,390,26);[v addSubview:self.metricsToggle];NSButton *ok=[NSButton buttonWithTitle:@"Save" target:self action:@selector(savePrefs:)];ok.frame=NSMakeRect(330,28,90,32);ok.keyEquivalent=@"\r";[v addSubview:ok];NSButton *cancel=[NSButton buttonWithTitle:@"Cancel" target:self action:@selector(cancelPrefs:)];cancel.frame=NSMakeRect(230,28,90,32);[v addSubview:cancel];} [self readPrefs];[self.paletteMenu selectItemWithTitle:self.paletteMode];[self.sceneMenu selectItemAtIndex:MAX(0,MIN(4,self.sceneMode))];self.metricsToggle.state=self.showMetrics?NSControlStateValueOn:NSControlStateValueOff;return self.sheet;}
- (void)savePrefs:(id)sender{ScreenSaverDefaults *d=[self prefs];[d setObject:self.paletteMenu.titleOfSelectedItem forKey:@"palette"];[d setInteger:self.sceneMenu.indexOfSelectedItem forKey:@"scene"];[d setBool:self.metricsToggle.state==NSControlStateValueOn forKey:@"metrics"];[d synchronize];[self readPrefs];[self cancelPrefs:sender];}
- (void)cancelPrefs:(id)sender{if(self.sheet.sheetParent)[self.sheet.sheetParent endSheet:self.sheet];else [self.sheet orderOut:nil];}
@end
