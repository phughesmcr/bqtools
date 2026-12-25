// Plays sound on a Mac. The system asks for it on a thread of its own, which must never wait. So what's to play lies in a
// ring: only the program moves `added`, and only the system's thread moves `played`.
#include <AudioToolbox/AudioToolbox.h>
#include <stdatomic.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

enum { RATE = 48000, ROOM = 16384 };    // As in speaker.blood. The room has to be a power of 2.

typedef struct { float left, right; } Frame;

static AudioUnit unit;
static Frame ring[ROOM];
static _Atomic uint32_t added, played;  // They count on past the end of the ring, and past 2^32.
static Frame last;                      // Only for the system's thread.

static OSStatus fill(void *own, AudioUnitRenderActionFlags *flags, const AudioTimeStamp *time, UInt32 bus, UInt32 count, AudioBufferList *to) {
    (void)own, (void)flags, (void)time, (void)bus;
    Frame *out = to->mBuffers[0].mData;
    uint32_t at = atomic_load_explicit(&played, memory_order_relaxed);
    uint32_t end = atomic_load_explicit(&added, memory_order_acquire);
    for (UInt32 i = 0; i < count; i++) {
        if (at != end) last = ring[at++ % ROOM];
        // Nothing waits. A sound that broke off would click, so it fades within a few milliseconds.
        else last = (Frame){ last.left * 0.99f, last.right * 0.99f };
        out[i] = last;
    }
    atomic_store_explicit(&played, at, memory_order_release);
    return noErr;
}

void bq_speaker_close(void) {
    if (!unit) return;
    AudioOutputUnitStop(unit);
    AudioUnitUninitialize(unit);
    AudioComponentInstanceDispose(unit);
    unit = NULL;
}

// The unit goes along when the player plugs in headphones, and turns the rate into theirs.
bool bq_speaker_open(void) {
    if (unit) return true;
    AudioComponentDescription wanted = {
        .componentType = kAudioUnitType_Output,
        .componentSubType = kAudioUnitSubType_DefaultOutput,
        .componentManufacturer = kAudioUnitManufacturer_Apple,
    };
    AudioComponent component = AudioComponentFindNext(NULL, &wanted);
    if (!component || AudioComponentInstanceNew(component, &unit) != noErr) {
        unit = NULL;
        return false;
    }
    AudioStreamBasicDescription format = {
        .mSampleRate = RATE,
        .mFormatID = kAudioFormatLinearPCM,
        .mFormatFlags = kAudioFormatFlagsNativeFloatPacked,
        .mBytesPerPacket = sizeof(Frame),
        .mFramesPerPacket = 1,
        .mBytesPerFrame = sizeof(Frame),
        .mChannelsPerFrame = 2,
        .mBitsPerChannel = 32,
    };
    AURenderCallbackStruct callback = { .inputProc = fill };
    added = played = 0;
    last = (Frame){ 0 };
    if (AudioUnitSetProperty(unit, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Input, 0, &format, sizeof format) == noErr
        && AudioUnitSetProperty(unit, kAudioUnitProperty_SetRenderCallback, kAudioUnitScope_Input, 0, &callback, sizeof callback) == noErr
        && AudioUnitInitialize(unit) == noErr && AudioOutputUnitStart(unit) == noErr) return true;
    bq_speaker_close();
    return false;
}

uint32_t bq_speaker_waiting(void) {
    if (!unit) return 0;
    return atomic_load_explicit(&added, memory_order_relaxed) - atomic_load_explicit(&played, memory_order_acquire);
}

uint32_t bq_speaker_add(const float *samples, size_t count) {
    if (!unit) return 0;
    uint32_t at = atomic_load_explicit(&added, memory_order_relaxed);
    uint32_t room = ROOM - bq_speaker_waiting();
    uint32_t frames = count / 2 < room ? (uint32_t)(count / 2) : room;
    for (uint32_t i = 0; i < frames; i++) ring[(at + i) % ROOM] = (Frame){ samples[i * 2], samples[i * 2 + 1] };
    atomic_store_explicit(&added, at + frames, memory_order_release);
    return frames;
}
