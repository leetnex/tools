#import <AppKit/AppKit.h>
#include <Carbon/Carbon.h>
#include <spawn.h>
#include <signal.h>
#include <unistd.h>
extern char **environ;
static BOOL held;
static NSTextField *label;
static void record(NSString *s) {
  label.stringValue=s;
  FILE *f=fopen("/Users/welles/Library/Application Support/MacMiniSetup/test","a");
  if(f){fprintf(f,"%ld %s\n",time(NULL),s.UTF8String);fclose(f);}
}
static OSStatus hot(EventHandlerCallRef c, EventRef e, void *u) {
  if(GetEventKind(e)==kEventHotKeyReleased){held=NO;return noErr;}
  if(held) return noErr;
  held=YES;
  if(access("/Users/welles/Library/Application Support/MacMiniSetup/live",F_OK)!=0){
    EventHotKeyID k={0}; GetEventParameter(e,kEventParamDirectObject,typeEventHotKeyID,NULL,sizeof k,NULL,&k); record(k.id==2 ? @"Получено Command+Shift+F12" : @"Получено Ctrl+Shift+F12");return noErr;
  }
  pid_t p;
  char *args[]={"/bin/zsh","/Users/welles/MSI-Mac.command","return",NULL};
  return posix_spawn(&p,args[0],NULL,NULL,args,environ);
}
int main(void) {
 @autoreleasepool {
  [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];
  signal(SIGCHLD,SIG_IGN);
  EventTypeSpec spec[]={{kEventClassKeyboard,kEventHotKeyPressed},{kEventClassKeyboard,kEventHotKeyReleased}};
  EventHotKeyID id={'MSIK',1};
  EventHotKeyRef key;
  if(InstallApplicationEventHandler(hot,2,spec,NULL,NULL)) return 1;
  if(RegisterEventHotKey(kVK_F12,controlKey|shiftKey,id,GetApplicationEventTarget(),0,&key)) return 2;
  EventHotKeyRef key2; id.id=2;
  if(RegisterEventHotKey(kVK_F12,cmdKey|shiftKey,id,GetApplicationEventTarget(),0,&key2)) return 3;
  if(access("/Users/welles/Library/Application Support/MacMiniSetup/live",F_OK)!=0){
   NSWindow *w=[[NSWindow alloc] initWithContentRect:NSMakeRect(0,0,510,118) styleMask:NSWindowStyleMaskTitled|NSWindowStyleMaskClosable backing:NSBackingStoreBuffered defer:NO];
   w.title=@"MSI • Проверка M1 без переключения экрана";
   label=[NSTextField labelWithString:@"Нажмите M1 один раз, затем обычную 1"];
   label.frame=NSMakeRect(20,40,470,40);label.font=[NSFont systemFontOfSize:18];
   [w.contentView addSubview:label]; [w center]; [w makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES];
   [NSEvent addLocalMonitorForEventsMatchingMask:NSEventMaskKeyDown handler:^NSEvent *(NSEvent *e){
    if(e.isARepeat) return nil;
    if(e.keyCode==kVK_F12) record([NSString stringWithFormat:@"F12 control=%d shift=%d option=%d command=%d",!!(e.modifierFlags&NSEventModifierFlagControl),!!(e.modifierFlags&NSEventModifierFlagShift),!!(e.modifierFlags&NSEventModifierFlagOption),!!(e.modifierFlags&NSEventModifierFlagCommand)]);
    else if(e.keyCode==kVK_ANSI_1) record(@"1");
    else label.stringValue=@"Другая клавиша";
    return nil;
   }];
  }
  [NSApp run];
 }
}
