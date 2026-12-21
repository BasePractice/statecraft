ret = 0;
if (action == 3) {
    int tick = (int)(modeltime * 10.0 + 0.00001);
    if (tick < pneumo_tick) {
        pneumo_engine_init(&engine);
        pneumo_tick = -1;
        pneumo_active = 1;
    }
    if (tick != pneumo_tick) {
        engine.cylinders[0].input_signal[0] = input_0 != 0;
        engine.cylinders[0].input_signal[1] = input_1 != 0;
        engine.cylinders[1].input_signal[0] = input_2 != 0;
        engine.cylinders[1].input_signal[1] = input_3 != 0;
        pneumo_active = pneumo_engine_tick(&engine);
        pneumo_tick = tick;
    }
}
if (action == 2 || action == 3) {
    out_0 = (g_boolean_type)(engine.cylinders[0].output_signal != 0);
    out_1 = (g_boolean_type)(engine.cylinders[1].output_signal != 0);
    out_2 = pneumo_active;
}
