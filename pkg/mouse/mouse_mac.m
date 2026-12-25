// Holds the pointer on a Mac. AppKit tells how far the mouse moved only in its events, and those belong to `ui`. A monitor
// sees each of them first, and passes it on as it is.
#import <AppKit/AppKit.h>

typedef struct { double x, y; uint32_t pressed, down; } Motion;

static id monitor;
static NSWindow *__weak window;     // The one that holds the pointer.
static bool is_held, is_first, was_held;
static Motion motion;

static void note(NSEvent *event) {
    switch (event.type) {
    case NSEventTypeLeftMouseDown:
    case NSEventTypeRightMouseDown:
    case NSEventTypeOtherMouseDown:
        if (event.buttonNumber < 32) {
            motion.pressed |= 1u << event.buttonNumber;
            motion.down |= 1u << event.buttonNumber;
        }
        break;
    case NSEventTypeLeftMouseUp:
    case NSEventTypeRightMouseUp:
    case NSEventTypeOtherMouseUp:
        if (event.buttonNumber < 32) motion.down &= ~(1u << event.buttonNumber);
        break;
    default:
        // The first one also has the way to the middle of the window.
        if (!is_first) {
            motion.x += event.deltaX;
            motion.y += event.deltaY;
        }
        is_first = false;
    }
}

// The window in front, if the pointer is over its contents and nobody drags anything. The first time it can be anywhere:
// who starts a game wants to play.
static NSWindow *window_to_hold(void) {
    NSWindow *front = NSApp.keyWindow;
    if (!NSApp.active || !front || NSEvent.pressedMouseButtons != 0) return nil;
    if (!was_held) return front;
    NSPoint at = NSEvent.mouseLocation;
    if ([NSWindow windowNumberAtPoint:at belowWindowWithWindowNumber:0] != front.windowNumber) return nil;
    return NSPointInRect([front convertPointFromScreen:at], front.contentLayoutRect) ? front : nil;
}

static void begin(NSWindow *front) {
    if (!monitor) {
        NSEventMask moves = NSEventMaskMouseMoved | NSEventMaskLeftMouseDragged | NSEventMaskRightMouseDragged | NSEventMaskOtherMouseDragged;
        NSEventMask downs = NSEventMaskLeftMouseDown | NSEventMaskRightMouseDown | NSEventMaskOtherMouseDown;
        NSEventMask ups = NSEventMaskLeftMouseUp | NSEventMaskRightMouseUp | NSEventMaskOtherMouseUp;
        monitor = [NSEvent addLocalMonitorForEventsMatchingMask:moves | downs | ups handler:^NSEvent *(NSEvent *event) {
            if (is_held) note(event);
            return event;
        }];
    }
    window = front;
    // Core Graphics counts from the top of the first screen, and AppKit from its bottom.
    NSRect inside = [front convertRectToScreen:front.contentLayoutRect];
    CGWarpMouseCursorPosition(CGPointMake(NSMidX(inside), NSMaxY(NSScreen.screens[0].frame) - NSMidY(inside)));
    CGAssociateMouseAndMouseCursorPosition(false);
    [NSCursor hide];
    motion = (Motion){0};
    is_held = is_first = was_held = true;
}

// The pointer stays in the middle of the window, so that it can be held again when the game goes on.
static void end(void) {
    CGAssociateMouseAndMouseCursorPosition(true);
    [NSCursor unhide];
    motion = (Motion){0};
    is_held = false;
}

bool bq_mouse_hold(bool wants) {
    if (is_held) {
        if (!wants || !NSApp.active || !window || NSApp.keyWindow != window) end();
    } else if (wants) {
        NSWindow *front = window_to_hold();
        if (front) begin(front);
    }
    return is_held;
}

void bq_mouse_take(Motion *to) {
    *to = motion;
    motion = (Motion){ .down = motion.down };
}
