// There's no holding the pointer here yet, so a game goes on with its keys alone.
#include <stdbool.h>
#include <stdint.h>

typedef struct { double x, y; uint32_t pressed, down; } Motion;

bool bq_mouse_hold(bool wants) { (void)wants; return false; }

void bq_mouse_take(Motion *to) { *to = (Motion){0}; }
