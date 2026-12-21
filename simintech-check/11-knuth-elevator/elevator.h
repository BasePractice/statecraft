#ifndef STATECRAFT_ELEVATOR_H
#define STATECRAFT_ELEVATOR_H

#define ELEVATOR_FLOORS 5
#define ELEVATOR_CAPACITY 4
#define ELEVATOR_MAX_PASSENGERS 256

enum ElevatorPhase {
    ELEVATOR_IDLE, ELEVATOR_PREPARE, ELEVATOR_TRAVEL, ELEVATOR_BRAKE,
    ELEVATOR_OPENING, ELEVATOR_EXCHANGE, ELEVATOR_CLOSING
};
enum PassengerStatus { WAITING, RIDING, DELIVERED, WALKED, SCHEDULED };
struct Passenger {
    int id, from, to, arrival, patience, status;
};
struct Elevator {
    struct Passenger passengers[ELEVATOR_MAX_PASSENGERS];
    int count, time, phase, direction, floor, target;
    int cabin, door, timer, elapsed, exchange_index, exchange_kind;
    int idle_ticks, segment_start, segment_ticks, segment_length, parking;
};
void elevator_init(struct Elevator *elevator);
int elevator_request(struct Elevator *elevator, int id, int from, int to,
                     int arrival, int patience);
void elevator_tick(struct Elevator *elevator);
int elevator_count(const struct Elevator *elevator, int status);
int elevator_floor_sensor(const struct Elevator *elevator, int floor);
int elevator_traction(const struct Elevator *elevator);
int elevator_door_motor(const struct Elevator *elevator);
#endif
