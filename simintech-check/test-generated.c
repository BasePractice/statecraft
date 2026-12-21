#include <windows.h>
#include <stdio.h>
#include <string.h>
#include "pneumo_ctrl.h"

typedef int (*InitFunction)(double, double, void **, double *, double *, double *,
                            double *, void *, void *, void *, void *, void *);
typedef int (*RunFunction)(int, double, double, void **, double *, double *, double *,
                           double *, void *, void *, void *, void *, void *);

union StateBuffer {
    double alignment;
    unsigned char bytes[4096];
};

static int test_delay(void) {
    HMODULE library = LoadLibraryA("07-delay/DelayAutomate.dll");
    InitFunction initialize;
    RunFunction run;
    union StateBuffer state;
    char input = 0;
    char output = 0;
    void *ports[] = { &input, &output };
    const char *sequence = "10110";
    const char *expected = "01011";
    int index;
    if (!library) return 1;
    initialize = (InitFunction)(void (*)(void))GetProcAddress(library, "INIT_FUNC");
    run = (RunFunction)(void (*)(void))GetProcAddress(library, "RUN_FUNC");
    if (!initialize || !run) { FreeLibrary(library); return 1; }
    memset(&state, 0, sizeof(state));
    initialize(1, 0, ports, NULL, NULL, NULL, NULL, &state, NULL, NULL, NULL, NULL);
    for (index = 0; sequence[index]; ++index) {
        input = sequence[index] - '0';
        run(3, 1, index, ports, NULL, NULL, NULL, NULL, &state, NULL, NULL, NULL, NULL);
        if (output != expected[index] - '0') {
            fprintf(stderr, "Delay mismatch at step %d\n", index);
            FreeLibrary(library);
            return 1;
        }
    }
    FreeLibrary(library);
    return 0;
}

static int test_pneumatics(void) {
    HMODULE library = LoadLibraryA("09-pneumatics/PneumoAutomate.dll");
    InitFunction initialize;
    RunFunction run;
    union StateBuffer state;
    struct PneumoEngine reference;
    char signals[7] = {0};
    void *ports[7];
    int index;
    int step;
    int active;
    if (!library) return 1;
    initialize = (InitFunction)(void (*)(void))GetProcAddress(library, "INIT_FUNC");
    run = (RunFunction)(void (*)(void))GetProcAddress(library, "RUN_FUNC");
    if (!initialize || !run) { FreeLibrary(library); return 1; }
    for (index = 0; index < 7; ++index) ports[index] = &signals[index];
    memset(&state, 0, sizeof(state));
    initialize(1, 0, ports, NULL, NULL, NULL, NULL, &state, NULL, NULL, NULL, NULL);
    pneumo_engine_init(&reference);
    for (step = 0; step < 1000; ++step) {
        signals[0] = (step % 8) >= 4;
        signals[1] = !signals[0];
        signals[2] = (step % 12) >= 6;
        signals[3] = !signals[2];
        reference.cylinders[0].input_signal[0] = signals[0];
        reference.cylinders[0].input_signal[1] = signals[1];
        reference.cylinders[1].input_signal[0] = signals[2];
        reference.cylinders[1].input_signal[1] = signals[3];
        active = pneumo_engine_tick(&reference);
        run(3, 1, step, ports, NULL, NULL, NULL, NULL, &state, NULL, NULL, NULL, NULL);
        if (signals[4] != reference.cylinders[0].output_signal ||
            signals[5] != reference.cylinders[1].output_signal || signals[6] != active) {
            fprintf(stderr, "Pneumatics mismatch at step %d\n", step);
            pneumo_engine_destroy(&reference);
            FreeLibrary(library);
            return 1;
        }
    }
    pneumo_engine_destroy(&reference);
    FreeLibrary(library);
    return 0;
}

int main(void) {
    if (test_delay() || test_pneumatics()) return 1;
    puts("Generated controller checks passed");
    return 0;
}
