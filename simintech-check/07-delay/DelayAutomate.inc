ret = 0;
if (action == 3) {
    int tick = (int)(modeltime + 0.0000001);
    if (tick < delay_tick) {
        delay_init(&engine);
        delay_tick = -1;
        delay_value = DELAY_OUTPUT_ZERO;
    }
    if (tick != delay_tick) {
        symbol = (enum DelayInputSymbol)input_0;
        delay_value = delay_engine(&engine, symbol);
        delay_tick = tick;
    }
}
if (action == 2 || action == 3) out_0 = delay_value;