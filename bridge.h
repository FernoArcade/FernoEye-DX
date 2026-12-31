#import <CoreMediaIO/CMIOHardware.h>
#import <CoreMedia/CoreMedia.h>
#import <CoreVideo/CoreVideo.h>
static CMIOObjectID device,stream;
static CMSimpleQueueRef sink;
static std::vector<CMIOObjectID> ids(CMIOObjectID obj,UInt32 key){
    CMIOObjectPropertyAddress a={key,kCMIOObjectPropertyScopeGlobal,kCMIOObjectPropertyElementMain};
    UInt32 n=0,u=0;
    if(CMIOObjectGetPropertyDataSize(obj,&a,0,nullptr,&n)||!n)return {};
    std::vector<CMIOObjectID> v(n/4);
    if(CMIOObjectGetPropertyData(obj,&a,0,nullptr,n,&u,v.data()))return {};
    v.resize(u/4);return v;
}
static bool startServer(){
    for(auto d:ids(kCMIOObjectSystemObject,kCMIOHardwarePropertyDevices)){
        CMIOObjectPropertyAddress a={kCMIODevicePropertyDeviceUID,kCMIOObjectPropertyScopeGlobal,kCMIOObjectPropertyElementMain};
        CFStringRef uid=nullptr; UInt32 used;
        if(CMIOObjectGetPropertyData(d,&a,0,nullptr,sizeof(uid),&used,&uid)||!uid)continue;
        NSString *name=CFBridgingRelease(uid);
        if(![name.uppercaseString isEqual:@"7626645E-4425-469E-9D8B-97E0FA59AC75"])continue;
        auto streams=ids(d,kCMIODevicePropertyStreams);
        if(streams.size()<2)continue;
        device=d;stream=streams[1];
        if(CMIOStreamCopyBufferQueue(stream,[](CMIOStreamID,void*,void*){},nullptr,&sink)||!sink)return false;
        return CMIODeviceStartStream(device,stream)==0;
    }
    return false;
}
static int sent=0;
static void publish(const uint8_t *rgb,int w,int h){
    if(CMSimpleQueueGetFullness(sink)>=1)return;
    CVPixelBufferRef pb=nullptr;
    NSDictionary *attrs=@{(id)kCVPixelBufferIOSurfacePropertiesKey:@{}};
    if(CVPixelBufferCreate(NULL,w,h,kCVPixelFormatType_32BGRA,(__bridge CFDictionaryRef)attrs,&pb))return;
    if(CVPixelBufferLockBaseAddress(pb,0)){CFRelease(pb);return;}
    for(int y=0;y<h;y++){
        auto row=(uint32_t*)((char*)CVPixelBufferGetBaseAddress(pb)+y*CVPixelBufferGetBytesPerRow(pb));
        for(int x=0;x<w;x++,rgb+=3)row[x]=0xff000000u|(rgb[0]<<16)|(rgb[1]<<8)|rgb[2];
    }
    CVPixelBufferUnlockBaseAddress(pb,0);
    CMVideoFormatDescriptionRef fmt=nullptr;
    if(!CMVideoFormatDescriptionCreateForImageBuffer(NULL,pb,&fmt)){
        CMSampleTimingInfo time={CMTimeMake(1,modes[mode.load()].fps),CMClockGetTime(CMClockGetHostTimeClock()),kCMTimeInvalid};
        CMSampleBufferRef sample=nullptr;
        if(!CMSampleBufferCreateReadyWithImageBuffer(NULL,pb,fmt,&time,&sample)){
            if(CMSimpleQueueEnqueue(sink,sample))CFRelease(sample);
            else sent++;
        }
        CFRelease(fmt);
    }
    CFRelease(pb);
}
