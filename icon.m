#import <Cocoa/Cocoa.h>
static NSColor *color(int c){
 return [NSColor colorWithSRGBRed:(c>>16)/255. green:(c>>8&255)/255. blue:(c&255)/255. alpha:1];
}
static void box(int c,int x,int y,int w,int h,int r){
 [color(c) setFill];
 [[NSBezierPath bezierPathWithRoundedRect:NSMakeRect(x,y,w,h) xRadius:r yRadius:r] fill];
}
static void circle(int c,int x,int y,int r){
 [color(c) setFill];[[NSBezierPath bezierPathWithOvalInRect:NSMakeRect(x-r,y-r,2*r,2*r)] fill];
}
int main(int argc,char **argv){@autoreleasepool{
 NSBitmapImageRep *rep=[[NSBitmapImageRep alloc]initWithBitmapDataPlanes:NULL pixelsWide:1024 pixelsHigh:1024 bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:0 bitsPerPixel:0];
 NSGraphicsContext.currentContext=[NSGraphicsContext graphicsContextWithBitmapImageRep:rep];
 box(0x090823,82,72,860,870,198);
 NSBezierPath *path=[NSBezierPath bezierPathWithRoundedRect:NSMakeRect(88,94,848,844) xRadius:190 yRadius:190];
 [[[NSGradient alloc]initWithStartingColor:color(0x191435) endingColor:color(0x503394)] drawInBezierPath:path angle:90];
 [path addClip];
 int hues[]={0xff427f,0xff6471,0xff9460,0xffca63,0xffef9c};
 for(int i=0;i<5;i++)box(hues[i],70,403+46*i,900,38,0);
 circle(0x100c2b,512,514,345);
 circle(0x7c64df,512,514,322);
 circle(0x241b50,512,514,310);
 circle(0x0a0926,512,514,266);
 circle(0x49f5ed,512,514,244);
 circle(0x1467ad,512,514,220);
 circle(0x293395,512,540,190);
 circle(0x090824,512,514,152);
 circle(0xeaffff,420,618,63);
 circle(0x83fff6,590,421,26);
 circle(0xff5076,796,797,30);
 circle(0xffdfbd,790,804,12);
 [[rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:@(argv[1]) atomically:YES];
}}
