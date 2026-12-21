#include "elevator.c"

static struct Elevator machine;
static unsigned int previous_buttons;
static int next_id, last_tick, buttons_armed;

void elevator_bridge_read(double *outputs) {
    int i;
    outputs[0] = machine.cabin;
    outputs[1] = machine.door;
    outputs[2] = elevator_traction(&machine);
    outputs[3] = elevator_door_motor(&machine);
    for (i = 0; i < 5; ++i) outputs[4 + i] = elevator_floor_sensor(&machine, i);
    outputs[9] = machine.door == 0;
    outputs[10] = machine.door == 100;
    outputs[11] = elevator_count(&machine, WAITING);
    outputs[12] = elevator_count(&machine, RIDING);
    outputs[13] = elevator_count(&machine, DELIVERED);
    outputs[14] = elevator_count(&machine, WALKED);
}

void elevator_bridge_init(void) {
    elevator_init(&machine);
    previous_buttons = 0;
    next_id = 1;
    last_tick = -1;
    buttons_armed = 0;
}

void elevator_bridge(double time, unsigned int buttons, double *outputs) {
    int tick = (int)(time * 10.0 + 0.00001);
    unsigned int pressed = buttons & ~previous_buttons;
    int i;
    if (tick < last_tick) elevator_bridge_init();
    if (!buttons_armed) {
        previous_buttons = buttons;
        if (time >= 0.1 && buttons == 0) buttons_armed = 1;
        elevator_bridge_read(outputs);
        return;
    }
    for (i = 0; i < 5; ++i) {
        if (pressed & (1u << i)) {
            int destination = i < 2 ? 4 : 0;
            elevator_request(&machine, next_id++, i, destination,
                             machine.time, 36000);
        }
    }
    for (i = 0; i < 5; ++i) {
        if (pressed & (1u << (i + 5))) {
            int j;
            for (j = 0; j < machine.count; ++j) {
                struct Passenger *p = &machine.passengers[j];
                if (p->status == RIDING && p->from == machine.floor && i != p->from) {
                    p->to = i;
                    break;
                }
            }
        }
    }
    previous_buttons = buttons;
    while (last_tick < tick) { elevator_tick(&machine); ++last_tick; }
    elevator_bridge_read(outputs);
}
