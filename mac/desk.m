// The few things `ui` has no door for: is the window visible, has it moved, does the person prefer
// less motion, saved settings, a notification and sound.
#import <AVFAudio/AVFAudio.h>
#import <AppKit/AppKit.h>
#import <UserNotifications/UserNotifications.h>

enum { SOUNDS = 16, VOICES = 3 };

static AVAudioPlayer *players[SOUNDS][VOICES];
static uint32_t next_voice[SOUNDS];
static id<NSObject> awake;

static NSString *text(const uint8_t *s, size_t len) {
    return [[NSString alloc] initWithBytes:s length:len encoding:NSUTF8StringEncoding] ?: @"";
}

static NSWindow *window(void) {
    for (NSWindow *w in NSApp.windows) {
        if (w.styleMask & NSWindowStyleMaskTitled) return w;
    }
    return nil;
}

// 1 when any part of the window can be seen. `out` gets its origin, in points, y down.
uint64_t clot_window(float *out, size_t len) {
    NSWindow *w = window();
    if (!w || len < 2) return 0;
    out[0] = (float)w.frame.origin.x;
    out[1] = (float)-w.frame.origin.y;
    return w.isVisible && !w.isMiniaturized && (w.occlusionState & NSWindowOcclusionStateVisible);
}

uint64_t clot_reduce_motion(void) { return NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion; }

// The window opens where it was left. Its colours are ours, so it stays light in dark mode.
void clot_window_setup(void) {
    NSWindow *w = window();
    w.movableByWindowBackground = NO;
    [w setFrameAutosaveName:@"Clotwork"];
}

int64_t clot_setting(const uint8_t *key, size_t len, int64_t fallback) {
    id value = [NSUserDefaults.standardUserDefaults objectForKey:text(key, len)];
    return [value isKindOfClass:NSNumber.class] ? [value longLongValue] : fallback;
}

void clot_save(const uint8_t *key, size_t len, int64_t value) {
    [NSUserDefaults.standardUserDefaults setObject:@(value) forKey:text(key, len)];
}

// While a session runs the app must wake on time even when hidden. The Mac may still sleep.
void clot_stay_awake(uint64_t on) {
    if (on && !awake) {
        awake = [NSProcessInfo.processInfo beginActivityWithOptions:NSActivityUserInitiatedAllowingIdleSystemSleep reason:@"Timing a session"];
    } else if (!on && awake) {
        [NSProcessInfo.processInfo endActivity:awake];
        awake = nil;
    }
}

// Notifications need a bundle. Asked for once, at the first start, which is when the reason is plain.
void clot_ask_to_notify(void) {
    if (!NSBundle.mainBundle.bundleIdentifier) return;
    [UNUserNotificationCenter.currentNotificationCenter
        requestAuthorizationWithOptions:UNAuthorizationOptionAlert
                      completionHandler:^(__unused BOOL granted, __unused NSError *error) {}];
}

// Says so when Clotwork is not in front. The dock icon bounces once, with or without permission.
void clot_notify(const uint8_t *title, size_t title_len, const uint8_t *body, size_t body_len) {
    if (NSApp.isActive) return;
    [NSApp requestUserAttention:NSInformationalRequest];
    if (!NSBundle.mainBundle.bundleIdentifier) return;
    UNMutableNotificationContent *content = [UNMutableNotificationContent new];
    content.title = text(title, title_len);
    content.body = text(body, body_len);
    [UNUserNotificationCenter.currentNotificationCenter
        addNotificationRequest:[UNNotificationRequest requestWithIdentifier:@"session" content:content trigger:nil]
         withCompletionHandler:nil];
}

void clot_sound_load(uint64_t sound, const uint8_t *wav, size_t len) {
    if (sound >= SOUNDS) return;
    NSData *data = [NSData dataWithBytes:wav length:len];
    for (int v = 0; v < VOICES; v++) {
        AVAudioPlayer *player = [[AVAudioPlayer alloc] initWithData:data error:nil];
        player.enableRate = YES;
        players[sound][v] = player;
    }
}

void clot_sound_play(uint64_t sound, float gain, float pan, float rate) {
    if (sound >= SOUNDS) return;
    AVAudioPlayer *player = players[sound][next_voice[sound]++ % VOICES];
    player.currentTime = 0;
    player.volume = gain;
    player.pan = pan;
    player.rate = rate;
    [player play];
}
