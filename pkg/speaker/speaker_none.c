// There's no sound here yet, so a game goes on in silence.
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

bool bq_speaker_open(void) { return false; }

void bq_speaker_close(void) {}

uint32_t bq_speaker_waiting(void) { return 0; }

uint32_t bq_speaker_add(const float *samples, size_t count) { (void)samples; (void)count; return 0; }
