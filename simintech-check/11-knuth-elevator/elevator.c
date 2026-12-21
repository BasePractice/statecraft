#include "elevator.h"
#include <stdlib.h>
#include <string.h>

static int direction_of(int from, int to) { return to > from ? 1 : -1; }

void elevator_init(struct Elevator *e) {
    memset(e, 0, sizeof(*e));
    e->floor = e->target = 2;
    e->cabin = 2000;
    e->exchange_index = -1;
}

int elevator_request(struct Elevator *e, int id, int from, int to,
                     int arrival, int patience) {
    struct Passenger *p;
    int i;
    if (e->count >= ELEVATOR_MAX_PASSENGERS || from < 0 || from >= 5 ||
        to < 0 || to >= 5 || from == to || arrival < e->time || patience < 0)
        return 0;
    for (i = 0; i < e->count; ++i) if (e->passengers[i].id == id) return 0;
    p = &e->passengers[e->count++];
    p->id = id; p->from = from; p->to = to;
    p->arrival = arrival; p->patience = patience;
    p->status = arrival > e->time ? SCHEDULED : WAITING;
    return 1;
}

int elevator_count(const struct Elevator *e, int status) {
    int i, count = 0;
    for (i = 0; i < e->count; ++i) if (e->passengers[i].status == status) ++count;
    return count;
}

int elevator_floor_sensor(const struct Elevator *e, int floor) {
    return floor >= 0 && floor < 5 && e->cabin == floor * 1000;
}

int elevator_traction(const struct Elevator *e) {
    return e->phase == ELEVATOR_TRAVEL ? e->direction : 0;
}

int elevator_door_motor(const struct Elevator *e) {
    return e->phase == ELEVATOR_OPENING ? 1 :
           e->phase == ELEVATOR_CLOSING ? -1 : 0;
}

static int waiting_at(const struct Elevator *e, int floor, int direction) {
    int i;
    for (i = 0; i < e->count; ++i) {
        const struct Passenger *p = &e->passengers[i];
        if (p->status == WAITING && p->from == floor &&
            direction_of(p->from, p->to) == direction) return 1;
    }
    return 0;
}

static int dropping_at(const struct Elevator *e, int floor) {
    int i;
    for (i = 0; i < e->count; ++i)
        if (e->passengers[i].status == RIDING && e->passengers[i].to == floor)
            return 1;
    return 0;
}

static void open_doors(struct Elevator *e) {
    e->phase = ELEVATOR_OPENING;
    e->elapsed = 0; e->timer = 76; e->exchange_index = -1;
}

static void dispatch(struct Elevator *e) {
    int i, best = 100, target = -1, direction = 0;
    for (i = 0; i < e->count; ++i) {
        const struct Passenger *p = &e->passengers[i];
        int distance;
        if (p->status != RIDING) continue;
        distance = abs(p->to - e->floor);
        if (distance < best) {
            best = distance;
            target = p->to;
            direction = direction_of(e->floor, p->to);
        }
    }
    if (target < 0) {
        for (i = 0; i < e->count; ++i) {
            const struct Passenger *p = &e->passengers[i];
            int distance;
            if (p->status != WAITING) continue;
            distance = abs(p->from - e->floor);
            if (distance < best || (distance == best && p->from < target)) {
                best = distance; target = p->from;
                direction = p->from == e->floor ? direction_of(p->from, p->to) :
                            direction_of(e->floor, p->from);
            }
        }
    }
    if (target < 0) {
        if (++e->idle_ticks < 300 || e->floor == 2) return;
        target = 2; direction = direction_of(e->floor, target); e->parking = 1;
    } else e->parking = 0;
    e->target = target;
    e->direction = direction;
    e->idle_ticks = 0;
    if (target == e->floor) open_doors(e);
    else { e->phase = ELEVATOR_PREPARE; e->elapsed = 0; }
}

static int next_exchange(struct Elevator *e) {
    int i, best = -1, arrival = 2147483647;
    for (i = 0; i < e->count; ++i)
        if (e->passengers[i].status == RIDING && e->passengers[i].to == e->floor) {
            e->exchange_kind = 0; return i;
        }
    if (elevator_count(e, RIDING) >= ELEVATOR_CAPACITY) return -1;
    for (i = 0; i < e->count; ++i) {
        const struct Passenger *p = &e->passengers[i];
        if (p->status == WAITING && p->from == e->floor &&
            direction_of(p->from, p->to) == e->direction && p->arrival < arrival) {
            best = i; arrival = p->arrival;
        }
    }
    if (best >= 0) e->exchange_kind = 1;
    return best;
}

void elevator_tick(struct Elevator *e) {
    int i;
    for (i = 0; i < e->count; ++i) {
        struct Passenger *p = &e->passengers[i];
        if (p->status == SCHEDULED && p->arrival <= e->time) p->status = WAITING;
        if (p->status == WAITING && e->time - p->arrival >= p->patience &&
            !(e->exchange_index == i && e->exchange_kind == 1))
            p->status = WALKED;
    }
    switch (e->phase) {
    case ELEVATOR_IDLE:
        dispatch(e);
        break;
    case ELEVATOR_PREPARE:
        if (++e->elapsed >= 15) {
            e->phase = ELEVATOR_TRAVEL; e->segment_start = e->cabin;
            e->segment_ticks = 0; e->segment_length = e->direction > 0 ? 51 : 61;
        }
        break;
    case ELEVATOR_TRAVEL:
        ++e->segment_ticks;
        e->cabin = e->segment_start + e->direction *
            (1000 * e->segment_ticks / e->segment_length);
        if (e->segment_ticks >= e->segment_length) {
            e->floor += e->direction; e->cabin = e->floor * 1000;
            if (dropping_at(e, e->floor) || waiting_at(e, e->floor, e->direction) ||
                e->floor == e->target) {
                if (!dropping_at(e, e->floor) && !waiting_at(e, e->floor, e->direction) &&
                    waiting_at(e, e->floor, -e->direction))
                    e->direction = -e->direction;
                e->phase = ELEVATOR_BRAKE; e->elapsed = 0;
            } else {
                e->segment_start = e->cabin; e->segment_ticks = 0;
            }
        }
        break;
    case ELEVATOR_BRAKE:
        if (++e->elapsed >= (e->segment_length == 51 ? 14 : 23)) {
            if (e->parking && !dropping_at(e, e->floor) &&
                !waiting_at(e, e->floor, e->direction)) {
                e->phase = ELEVATOR_IDLE; e->parking = 0;
            } else open_doors(e);
        }
        break;
    case ELEVATOR_OPENING:
        if (e->timer > 0) --e->timer;
        e->door = (++e->elapsed * 100) / 20;
        if (e->elapsed >= 20) {
            e->door = 100; e->phase = ELEVATOR_EXCHANGE; e->elapsed = 0;
        }
        break;
    case ELEVATOR_EXCHANGE:
        if (e->timer > 0) --e->timer;
        if (e->exchange_index < 0) {
            e->exchange_index = next_exchange(e); e->elapsed = 0;
        }
        if (e->exchange_index >= 0) {
            if (++e->elapsed >= 25) {
                e->passengers[e->exchange_index].status =
                    e->exchange_kind ? RIDING : DELIVERED;
                e->exchange_index = -1; e->timer = 40;
            }
        } else if (e->timer == 0) {
            e->phase = ELEVATOR_CLOSING; e->elapsed = 0;
        }
        break;
    case ELEVATOR_CLOSING:
        if (elevator_count(e, RIDING) < ELEVATOR_CAPACITY &&
            waiting_at(e, e->floor, e->direction)) {
            e->phase = ELEVATOR_OPENING;
            e->elapsed = e->door / 5; e->timer = 76;
        } else {
            e->door = 100 - (++e->elapsed * 100) / 20;
            if (e->elapsed >= 20) {
                e->door = 0; e->phase = ELEVATOR_IDLE; e->idle_ticks = 0;
            }
        }
        break;
    }
    ++e->time;
}
