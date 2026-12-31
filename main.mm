#import <Cocoa/Cocoa.h>
#include "ps3eye.h"
#include <atomic>
using Eye=ps3eye::PS3EYECam;
static NSWindow *window;
static NSImageView *view;
static std::atomic<bool> done(false), pending(false);
static dispatch_group_t group;
static int fail(NSString *reason){
    fprintf(stderr,"%s\n",reason.UTF8String);
    dispatch_async(dispatch_get_main_queue(), ^{
        view.image=nil;
        window.title=reason;
    });
    return 1;
}
#include "controls.h"
#include "bridge.h"
static int capture(bool probe){
    auto devices=Eye::getDevices();
    if(devices.empty()) return fail(@"Connect the PS3 Eye and reopen FernoEye DX");
    auto eye=devices.front();
    if(probe) for(int i=0;i<8;i++) values[i]=defaults[i];
    int test=0;
    while(!done){
    int index=probe?test:mode.load();
    int w=modes[index].width, fps=modes[index].fps;
    int h=w*3/4;
    if(!eye->init(w,h,fps,Eye::EOutputFormat::RGB)) return fail(@"Cannot open Eye — close other camera apps and reopen");
    eye->start();
    apply(eye.get(),true);
    std::vector<uint8_t> pixels(w*h*3), previous;
    int count=0,changes=0;
    double start=0;
    while(!done && (probe || mode==index)) @autoreleasepool {
        apply(eye.get(),false);
        if(!eye->getFrame(pixels.data())){
            eye->stop();
            return fail(@"Video timed out — reconnect and reopen FernoEye DX");
        }
        double now=NSProcessInfo.processInfo.systemUptime;
        if(!count) start=now;
        ++count;
        if(probe){
            if(count>1 && previous!=pixels) ++changes;
            previous=pixels;
            if(count==fps+1){
                printf("%dx%d RGB, %d frames, %d changes, %.2f fps\n",w,h,count,changes,fps/(now-start));
                break;
            }
            continue;
        }
        publish(pixels.data(),w,h);
        if(pending.exchange(true)) continue;
        NSBitmapImageRep *rep=[[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:w pixelsHigh:h bitsPerSample:8 samplesPerPixel:3 hasAlpha:NO isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:w*3 bitsPerPixel:24];
        memcpy(rep.bitmapData,pixels.data(),pixels.size());
        NSString *title=nil;
        if(now-start>=1){
            title=[NSString stringWithFormat:@"FernoEye DX   •   %d × %d   •   %.1f fps   |   Build 05   •   %@",w,h,(count-1)/(now-start),sent>0?@"Direct":@"Output stalled"];
            start=now; count=1; sent=0;
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            NSImage *image=[[NSImage alloc] initWithSize:NSMakeSize(w,h)];
            [image addRepresentation:rep];
            view.image=image;
            if(title) window.title=title;
            pending=false;
        });
    }
    eye->stop();
    if(probe){
        if(!changes) return 1;
        if(++test==6) return 0;
    }
    }
    return 0;
}
@interface Delegate:NSObject<NSApplicationDelegate>
@end
@implementation Delegate
-(BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication*)app{return YES;}
-(void)applicationWillTerminate:(NSNotification*)note{
    done=true;
    dispatch_group_wait(group,DISPATCH_TIME_FOREVER);
    CMIODeviceStopStream(device,stream); CFRelease(sink);
}
@end
int main(int argc,char **argv){@autoreleasepool{
    if(argc==2 && !strcmp(argv[1],"--probe")) return capture(true);
    [NSApplication sharedApplication];
    [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
    static Delegate *delegate=[Delegate new];
    NSApp.delegate=delegate;
    NSMenu *menu=[NSMenu new], *sub=[NSMenu new];
    [menu addItemWithTitle:@"" action:nil keyEquivalent:@""].submenu=sub;
    [sub addItemWithTitle:@"About FernoEye DX" action:@selector(orderFrontStandardAboutPanel:) keyEquivalent:@""];
    [sub addItem:[NSMenuItem separatorItem]];
    [sub addItemWithTitle:@"Quit FernoEye DX" action:@selector(terminate:) keyEquivalent:@"q"];
    NSApp.mainMenu=menu;
    window=[[NSWindow alloc] initWithContentRect:NSMakeRect(0,0,980,540) styleMask:15 backing:NSBackingStoreBuffered defer:NO];
    window.releasedWhenClosed=NO;
    window.title=@"PS3 Eye   •   Starting FernoEye DX…";
    window.appearance=[NSAppearance appearanceNamed:NSAppearanceNameDarkAqua];
    view=[[NSImageView alloc] initWithFrame:NSMakeRect(0,0,720,540)];
    view.imageScaling=NSImageScaleProportionallyUpOrDown;
    [window.contentView addSubview:view];
    window.contentMinSize=NSMakeSize(980,540);
    static Panel *panel=[Panel new];
    [panel install];
    for(NSView *child in window.contentView.subviews)
        child.autoresizingMask=child==view?(NSViewWidthSizable|NSViewHeightSizable):(NSViewMinXMargin|NSViewMinYMargin);
    [window center]; [window makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES];
    if(!startServer()){NSAlert *a=[NSAlert new]; a.messageText=@"Cannot open OBS Virtual Camera. Stop OBS output and check Camera Extensions."; [a runModal]; return 1;}
    group=dispatch_group_create();
    dispatch_group_async(group,dispatch_get_global_queue(QOS_CLASS_USER_INITIATED,0),^{capture(false);});
    [NSApp run];
    return 0;
}}
