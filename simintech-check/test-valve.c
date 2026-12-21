#include <windows.h>
#include <stdio.h>
#include <string.h>

typedef int (*InitFunction)(double, double, void **, double *, double *,
                            double *, double *, void *, void *, void *,
                            void *, void *);
typedef int (*RunFunction)(int, double, double, void **, double *, double *,
                           double *, double *, void *, void *, void *,
                           void *, void *);
union Buffer {
    double alignment;
    unsigned char bytes[8192];
};

int main(void) {
    HMODULE library = LoadLibraryA("04-valve-dll/integr.dll");
    InitFunction initialize;
    RunFunction run;
    union Buffer state, constants, locals, solver;
    char signals[8] = {0};
    void *ports[8];
    int index;
    if (!library) return 1;
    initialize = (InitFunction)(void (*)(void))GetProcAddress(library, "INIT_FUNC");
    run = (RunFunction)(void (*)(void))GetProcAddress(library, "RUN_FUNC");
    if (!initialize || !run) { FreeLibrary(library); return 1; }
    memset(&state, 0, sizeof(state));
    memset(&constants, 0, sizeof(constants));
    memset(&locals, 0, sizeof(locals));
    memset(&solver, 0, sizeof(solver));
    for (index = 0; index < 8; ++index) ports[index] = &signals[index];
    initialize(1, 0, ports, NULL, NULL, NULL, NULL, &state, &constants,
               &locals, &solver, NULL);
    for (index = 0; index < 20; ++index) {
        signals[0] = index < 10;
        signals[1] = index >= 9 && index < 10;
        signals[2] = index >= 19;
        run(3, 1, index, ports, NULL, NULL, NULL, NULL, &state, &constants,
            &locals, &solver, NULL);
        if (signals[4] != (index < 9) || signals[5] != signals[0] ||
            signals[6] != (index >= 10 && index < 19) || signals[3] ||
            signals[7]) {
            fprintf(stderr, "Valve mismatch at step %d\n", index);
            FreeLibrary(library);
            return 1;
        }
    }
    FreeLibrary(library);
    puts("Valve controller check passed");
    return 0;
}
