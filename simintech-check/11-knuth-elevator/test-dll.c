#include <windows.h>
#include <stdio.h>
#include <string.h>

typedef int (*Init)(double, double, void **, double *, double *, double *,
                    double *, void *, void *, void *, void *, void *);
typedef int (*Run)(int, double, double, void **, double *, double *, double *,
                   double *, void *, void *, void *, void *, void *);
union Buffer { double align; unsigned char bytes[8192]; };

int main(void) {
    HMODULE dll = LoadLibraryA("integr.dll");
    Init init;
    Run run;
    union Buffer state, constants, locals, solver;
    double values[17] = {0};
    void *ports[17];
    int i;
    if (!dll) return 1;
    init = (Init)(void (*)(void))GetProcAddress(dll, "INIT_FUNC");
    run = (Run)(void (*)(void))GetProcAddress(dll, "RUN_FUNC");
    if (!init || !run) return 1;
    memset(&state, 0, sizeof(state)); memset(&constants, 0, sizeof(constants));
    memset(&locals, 0, sizeof(locals)); memset(&solver, 0, sizeof(solver));
    for (i = 0; i < 17; ++i) ports[i] = &values[i];
    init(0.1, 0, ports, NULL, NULL, NULL, NULL, &state, &constants, &locals, &solver, NULL);
    for (i = 0; i < 1000; ++i) {
        values[0] = i * 0.1;
        values[1] = i == 0 ? 16 : 0;
        run(3, 0.1, values[0], ports, NULL, NULL, NULL, NULL,
            &state, &constants, &locals, &solver, NULL);
        if (values[3] < 0 || values[3] > 100 || values[2] < 0 || values[2] > 4000) return 1;
    }
    FreeLibrary(dll);
    puts("Elevator DLL passed");
    return 0;
}
