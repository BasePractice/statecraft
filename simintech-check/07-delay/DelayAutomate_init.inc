/*  ------------------------------------------------------
     Routine name:  DelayAutomate
     Description:
     Project file:  controller.prt

------------------------------------------------------  */

g_int_type i;
g_int_type j;
g_int_type c;
ret = 0;
memcpy(&state_vars->delayautomatev0_out_0_,&delayautomatev0_out_0_dft,sizeof(delayautomatev0_out_0_dft));
memcpy(&state_vars->delayautomatev1_out_0_,&delayautomatev1_out_0_dft,sizeof(delayautomatev1_out_0_dft));
delay_init(&engine);

delay_tick = -1;
delay_value = DELAY_OUTPUT_ZERO;
