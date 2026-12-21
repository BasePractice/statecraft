#include "elevator.h"
#include <stdio.h>
#include <stdlib.h>

static int run_case(int scenario) {
    struct Elevator e;
    FILE *trace;
    char filename[40];
    int step, reopened = 0, previous_phase = ELEVATOR_IDLE, added = 0;
    elevator_init(&e);
    if (scenario == 1) elevator_request(&e, 1, 2, 3, 0, 36000);
    if (scenario == 2) elevator_request(&e, 1, 4, 0, 0, 36000);
    if (scenario == 3) {
        for (step = 0; step < 5; ++step)
            elevator_request(&e, step + 1, 2, 3, 0, 100000);
    }
    if (scenario == 4) elevator_request(&e, 1, 2, 3, 0, 36000);
    if (scenario == 5) elevator_request(&e, 1, 0, 4, 0, 50);
    sprintf(filename, "scenario-%d.csv", scenario);
    trace = fopen(filename, "w");
    if (!trace) return 1;
    fprintf(trace, "tick,phase,cabin,door,traction,door_motor,k0,k1,k2,k3,k4,kd0,kd1,waiting,riding,delivered,walked\n");
    for (step = 0; step < 6000; ++step) {
        int i, total = 0;
        if (scenario == 4 && !added && e.phase == ELEVATOR_CLOSING && e.floor == 2) {
            elevator_request(&e, 2, 2, 4, e.time, 36000);
            added = 1;
        }
        elevator_tick(&e);
        if (previous_phase == ELEVATOR_CLOSING && e.phase == ELEVATOR_OPENING) reopened = 1;
        previous_phase = e.phase;
        for (i = 0; i < e.count; ++i) if (e.passengers[i].status != SCHEDULED) ++total;
        if (elevator_count(&e, RIDING) > 4 ||
            (scenario == 2 && e.door && e.cabin != 4000 && e.cabin != 0) ||
            total != elevator_count(&e, WAITING) + elevator_count(&e, RIDING) +
                     elevator_count(&e, DELIVERED) + elevator_count(&e, WALKED) ||
            (elevator_traction(&e) && (e.door != 0 || elevator_door_motor(&e))) ||
            (elevator_door_motor(&e) && (elevator_traction(&e) || e.cabin % 1000))) {
            fclose(trace); return 1;
        }
        fprintf(trace, "%d,%d,%d,%d,%d,%d", e.time, e.phase, e.cabin, e.door,
                elevator_traction(&e), elevator_door_motor(&e));
        for (i = 0; i < 5; ++i) fprintf(trace, ",%d", elevator_floor_sensor(&e, i));
        fprintf(trace, ",%d,%d,%d,%d,%d,%d\n", e.door == 0, e.door == 100,
                elevator_count(&e, WAITING), elevator_count(&e, RIDING),
                elevator_count(&e, DELIVERED), elevator_count(&e, WALKED));
    }
    fclose(trace);
    if ((scenario == 1 || scenario == 2) && elevator_count(&e, DELIVERED) != 1) return 1;
    if (scenario == 3 && elevator_count(&e, DELIVERED) != 5) return 1;
    if (scenario == 4 && (!reopened || elevator_count(&e, DELIVERED) != 2)) return 1;
    if (scenario == 5 && elevator_count(&e, WALKED) != 1) return 1;
    return e.cabin != 2000 || e.phase != ELEVATOR_IDLE;
}

int main(void) {
    int scenario;
    for (scenario = 1; scenario <= 5; ++scenario) {
        if (run_case(scenario)) {
            fprintf(stderr, "Elevator scenario %d failed\n", scenario);
            return EXIT_FAILURE;
        }
    }
    puts("Five elevator scenarios passed");
    return EXIT_SUCCESS;
}
