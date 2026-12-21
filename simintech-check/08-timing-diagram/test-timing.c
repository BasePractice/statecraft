#include "timing.h"
#include <assert.h>
#include <stdio.h>

int main(void) {
    struct Timing s;
    struct TimingProfile arc = {3, 2, 2, 1.0};
    struct TimingProfile travel = {5, 2, 2, 1.0};
    struct TimingProfile wire = {2, 2, 2, 1.0};
    struct TimingSettings p;
    int i, mode;
    p.current = p.voltage = arc; p.travel = travel; p.wire = wire;
    p.gas_tail = 4; p.oscillator_delay = 1; p.oscillator_duration = 1;
    for (mode = 0; mode < 2; ++mode) {
        p.melting = mode;
        timing_init(&s);
        for (i = 0; i < 10; ++i) {
            timing_step(&s, &p, 1);
            assert(s.gas);
            if (i == 1) assert(s.oscillator == !mode);
            if (i == 2) assert(s.current == 0);
            if (i == 4) assert(s.current == 1);
            if (i == 8) assert(s.travel == 1 && s.phase == TIMING_WELD);
        }
        for (i = 0; i < 5; ++i) {
            timing_step(&s, &p, 0);
            assert(s.gas == (i < 4));
        }
        assert(s.phase == TIMING_IDLE);
        p.travel.delay = 2;
        for (i = 0; i < 6; ++i) timing_step(&s, &p, 1);
        assert(s.travel == 1);
        for (i = 0; i < 5; ++i) timing_step(&s, &p, 0);
        p.travel.delay = 5;
    }
    puts("Timing model passed");
    return 0;
}
