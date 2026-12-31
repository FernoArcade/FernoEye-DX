struct Mode {int width, fps;};
static Mode modes[]={{640,30},{640,60},{640,75},{320,100},{320,150},{320,187}};
static std::atomic<int> mode(1);
static int defaults[]={120,20,20,37,0,1,1,0};
static std::atomic<int> values[8];
static void apply(Eye *eye,bool reset){
    static int last[8];
    int v[8];
    for(int i=0;i<8;i++) v[i]=values[i];
    bool automatic=reset || last[5]!=v[5];
    if(automatic) eye->setAutogain(v[5]);
    if(automatic || last[6]!=v[6]) eye->setAutoWhiteBalance(v[6]);
    if(!v[5]){
        if(automatic || last[0]!=v[0]) eye->setExposure(v[0]);
        if(automatic || last[1]!=v[1]) eye->setGain(v[1]);
    }
    if(reset || last[2]!=v[2]) eye->setBrightness(v[2]);
    if(reset || last[3]!=v[3]) eye->setContrast(v[3]);
    if(reset || last[4]!=v[4]) eye->setSharpness(v[4]);
    if(reset || last[7]!=v[7]) eye->setFlip(v[7],false);
    memcpy(last,v,sizeof v);
}
static NSControl *controls[8];
static NSTextField *numbers[5];
static NSPopUpButton *popup;
static NSTextField *label(NSString *s,int x,int y,int w){
    NSTextField *field=[NSTextField labelWithString:s];
    field.frame=NSMakeRect(x,y,w,21);
    [window.contentView addSubview:field];
    return field;
}
@interface Panel:NSObject
@end
@implementation Panel
-(void)change:(NSControl*)sender{
    if(sender==popup){
        mode=(int)popup.indexOfSelectedItem;
        window.title=@"FernoEye DX   •   Switching mode…";
        return;
    }
    for(int i=0;i<8;i++){
        int n=sender?controls[i].intValue:defaults[i];
        values[i]=n;
        if(!sender) controls[i].intValue=n;
        if(i<5) numbers[i].intValue=n;
    }
    controls[0].enabled=controls[1].enabled=!values[5];
}
-(void)reset:(id)sender{[self change:nil];}
-(void)install{
    NSTextField *brand=label(@"F E R N O A R C A D E",740,512,220);
    brand.font=[NSFont boldSystemFontOfSize:11]; brand.textColor=NSColor.systemOrangeColor;
    NSTextField *title=label(@"FernoEye DX",740,489,220);
    title.font=[NSFont boldSystemFontOfSize:18]; title.textColor=NSColor.systemTealColor;
    popup=[[NSPopUpButton alloc]initWithFrame:NSMakeRect(736,441,225,30) pullsDown:NO];
    for(auto m:modes) [popup addItemWithTitle:[NSString stringWithFormat:@"%d × %d     /     %d fps",m.width,m.width*3/4,m.fps]];
    [popup selectItemAtIndex:mode.load()];
    popup.target=self; popup.action=@selector(change:);
    [window.contentView addSubview:popup];
    NSArray *names=@[@"Exposure",@"Gain",@"Brightness",@"Contrast",@"Sharpness",@"Auto exposure and gain",@"Auto white balance",@"Mirror preview"];
    int maxes[]={255,63,255,255,63};
    for(int i=0;i<8;i++){
        int y=391-i*53;
        if(i<5){
            label(names[i],740,y,160);
            numbers[i]=label(@"",909,y,46);
            numbers[i].alignment=NSTextAlignmentRight;
            controls[i]=[NSSlider sliderWithValue:0 minValue:0 maxValue:maxes[i] target:self action:@selector(change:)];
            controls[i].frame=NSMakeRect(738,y-22,220,22);
        }else{
            controls[i]=[NSButton checkboxWithTitle:names[i] target:self action:@selector(change:)];
            controls[i].frame=NSMakeRect(738,125-(i-5)*27,225,22);
        }
        [window.contentView addSubview:controls[i]];
    }
    NSButton *button=[NSButton buttonWithTitle:@"Reset picture" target:self action:@selector(reset:)];
    button.frame=NSMakeRect(735,18,227,32);
    [window.contentView addSubview:button];
    [self change:nil];
}
@end
