#ifndef STATECRAFT_TIMING_H
#define STATECRAFT_TIMING_H

enum TimingPhase { TIMING_IDLE, TIMING_START, TIMING_WELD, TIMING_STOP };
struct TimingProfile {
    int delay, rise, fall;
    double maximum;
};
struct TimingSettings {
    struct TimingProfile current, voltage, travel, wire;
    int gas_tail, oscillator_delay, oscillator_duration, melting;
};
struct Timing {
    enum TimingPhase phase;
    int age, gas_left, gas, oscillator;
    double current, voltage, travel, wire;
};

void timing_init(struct Timing *state);
void timing_step(struct Timing *state, const struct TimingSettings *settings, int button);
#endif
