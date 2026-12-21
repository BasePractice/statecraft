#include "timing.h"
#include <string.h>

void timing_init(struct Timing *state) {
    memset(state, 0, sizeof(*state));
    state->phase = TIMING_IDLE;
}

static double profile_step(double value, const struct TimingProfile *p,
                           int enabled, int age) {
    double delta;
    if (enabled && age > p->delay) {
        delta = p->maximum / (p->rise > 0 ? p->rise : 1);
        value += delta;
        return value > p->maximum ? p->maximum : value;
    }
    if (enabled) return value;
    delta = p->maximum / (p->fall > 0 ? p->fall : 1);
    value -= delta;
    return value < 0 ? 0 : value;
}

void timing_step(struct Timing *s, const struct TimingSettings *p, int button) {
    int active = button != 0;
    if (active) {
        if (s->phase == TIMING_IDLE || s->phase == TIMING_STOP) s->age = 0;
        ++s->age;
        s->gas_left = p->gas_tail;
        s->gas = 1;
    } else {
        s->age = 0;
        s->gas = s->gas_left > 0;
        if (s->gas_left > 0) --s->gas_left;
    }
    s->current = profile_step(s->current, &p->current, active, s->age);
    s->voltage = profile_step(s->voltage, &p->voltage, active, s->age);
    s->travel = profile_step(s->travel, &p->travel, active, s->age);
    s->wire = p->melting ? profile_step(s->wire, &p->wire, active, s->age) : 0;
    s->oscillator = !p->melting && active && s->age > p->oscillator_delay &&
                    s->age <= p->oscillator_delay + p->oscillator_duration;
    if (active) {
        s->phase = s->age > p->travel.delay + p->travel.rise ?
                   TIMING_WELD : TIMING_START;
    } else {
        s->phase = s->gas || s->current || s->voltage || s->travel || s->wire ?
                   TIMING_STOP : TIMING_IDLE;
    }
}
