#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <IOKit/IOKitLib.h>
#include <unistd.h>
#include <stdio.h>
#include <string.h>
static int fail(const char *step, NSError *e) {
    printf("render=FAIL step=%s domain=%s code=%ld\n",step,e?e.domain.UTF8String:"-", (long)e.code);
    return 1;
}
static BOOL allyDevice(id<MTLDevice> d) {
    io_registry_entry_t o=IOServiceGetMatchingService(kIOMainPortDefault,IORegistryEntryIDMatching(d.registryID));
    for (int level=0; o && level<6; level++) {
        if(IOObjectConformsTo(o,"IOPCIDevice")) {
            NSData *vendor=CFBridgingRelease(IORegistryEntryCreateCFProperty(o,CFSTR("vendor-id"),kCFAllocatorDefault,0));
            NSData *device=CFBridgingRelease(IORegistryEntryCreateCFProperty(o,CFSTR("device-id"),kCFAllocatorDefault,0));
            IOObjectRelease(o);
            if(![vendor isKindOfClass:NSData.class] || ![device isKindOfClass:NSData.class] || vendor.length<2 || device.length<2) return NO;
            uint16_t v=0,p=0; memcpy(&v,vendor.bytes,2); memcpy(&p,device.bytes,2);
            printf("pci=%04x:%04x\n",v,p);
            return v==0x1002 && p==0x15bf;
        }
        io_registry_entry_t parent=0;
        IORegistryEntryGetParentEntry(o,kIOServicePlane,&parent);
        IOObjectRelease(o); o=parent;
    }
    if(o) IOObjectRelease(o);
    return NO;
}
static int render(id<MTLDevice> d) {
    id<MTLCommandQueue> q=[d newCommandQueue];
    if(!q) return fail("queue",nil);
    NSString *source=@"#include <metal_stdlib>\nusing namespace metal;\n"
      "vertex float4 vp(uint i [[vertex_id]]) { float2 p[3]={float2(-.75,-.75),float2(.75,-.75),float2(0.,.75)};return float4(p[i],0,1);}\n"
      "fragment float4 fp() {return float4(0,1,0,1);}\n";
    NSError *e=nil;
    id<MTLLibrary> lib=[d newLibraryWithSource:source options:nil error:&e];
    if(!lib) return fail("shader",e);
    MTLRenderPipelineDescriptor *p=[MTLRenderPipelineDescriptor new];
    p.vertexFunction=[lib newFunctionWithName:@"vp"]; p.fragmentFunction=[lib newFunctionWithName:@"fp"];
    if(!p.vertexFunction || !p.fragmentFunction) return fail("functions",nil);
    p.colorAttachments[0].pixelFormat=MTLPixelFormatRGBA8Unorm;
    id<MTLRenderPipelineState> pipeline=[d newRenderPipelineStateWithDescriptor:p error:&e];
    if(!pipeline) return fail("pipeline",e);
    MTLTextureDescriptor *td=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:64 height:64 mipmapped:NO];
    td.usage=MTLTextureUsageRenderTarget;td.storageMode=MTLStorageModePrivate;
    id<MTLTexture> target=[d newTextureWithDescriptor:td];
    id<MTLBuffer> readback=[d newBufferWithLength:16384 options:MTLResourceStorageModeShared];
    if(!target || !readback || !readback.contents) return fail("resources",nil);
    memset(readback.contents,0x55,16384);
    MTLRenderPassDescriptor *pass=[MTLRenderPassDescriptor renderPassDescriptor];
    pass.colorAttachments[0].texture=target;
    pass.colorAttachments[0].loadAction=MTLLoadActionClear;
    pass.colorAttachments[0].clearColor=MTLClearColorMake(1,0,0,1);
    pass.colorAttachments[0].storeAction=MTLStoreActionStore;
    id<MTLCommandBuffer> cb=[q commandBuffer];
    id<MTLRenderCommandEncoder> re=[cb renderCommandEncoderWithDescriptor:pass];
    if(!cb || !re) return fail("render_encoder",nil);
    [re setRenderPipelineState:pipeline];
    [re drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3];[re endEncoding];
    id<MTLBlitCommandEncoder> blit=[cb blitCommandEncoder];
    if(!blit) return fail("blit",nil);
    [blit copyFromTexture:target sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0,0,0) sourceSize:MTLSizeMake(64,64,1) toBuffer:readback destinationOffset:0 destinationBytesPerRow:256 destinationBytesPerImage:16384];
    [blit endEncoding]; puts("draw=submitting"); [cb commit];[cb waitUntilCompleted];
    if(cb.status!=MTLCommandBufferStatusCompleted) return fail("completion",cb.error);
    const uint8_t *b=readback.contents; int red=0,green=0;
    for(int i=0;i<4096;i++){
        const uint8_t *c=b+(i*4);
        if(c[0]==255 && c[1]==0 && c[2]==0 && c[3]==255) red++;
        if(c[0]==0 && c[1]==255 && c[2]==0 && c[3]==255) green++;
    }
    printf("red=%d green=%d\n",red,green);
    if(green<1100 || green>1200 || red+green!=4096 || b[0]!=255 || b[(32*64+32)*4+1]!=255) return fail("readback",nil);
    puts("render=PASS"); return 0;
}
int main(int argc, const char **argv){
    @autoreleasepool {
        setbuf(stdout,NULL); alarm(45);
        BOOL hostTest=argc==2 && strcmp(argv[1],"--host-selftest")==0;
        if(hostTest) puts("HOST_SELFTEST_ONLY");
        NSArray<id<MTLDevice>> *all=MTLCopyAllDevices();
        printf("metal_device_count=%lu\n",(unsigned long)all.count);
        for(id<MTLDevice> d in all) {
            printf("device=%s\n",d.name.UTF8String);
            if(hostTest || allyDevice(d)) return render(d);
        }
        puts("render=SKIP no_mapped_15bf_device"); return 2;
    }
}
