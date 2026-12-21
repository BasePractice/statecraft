/*  ------------------------------------------------------
     Routine name:  PneumoAutomate
     Description:
     Project file:  controller.prt

------------------------------------------------------  */

g_int_type i;
g_int_type j;
g_int_type c;
ret = 0;
memcpy(&state_vars->pneumoautomatev4_out_0_,&pneumoautomatev4_out_0_dft,sizeof(pneumoautomatev4_out_0_dft));
memcpy(&state_vars->pneumoautomatev4_out_1_,&pneumoautomatev4_out_1_dft,sizeof(pneumoautomatev4_out_1_dft));
memcpy(&state_vars->pneumoautomatev4_out_2_,&pneumoautomatev4_out_2_dft,sizeof(pneumoautomatev4_out_2_dft));
memcpy(&state_vars->pneumoautomatev0_out_0_,&pneumoautomatev0_out_0_dft,sizeof(pneumoautomatev0_out_0_dft));
memcpy(&state_vars->pneumoautomatev1_out_0_,&pneumoautomatev1_out_0_dft,sizeof(pneumoautomatev1_out_0_dft));
memcpy(&state_vars->pneumoautomatev2_out_0_,&pneumoautomatev2_out_0_dft,sizeof(pneumoautomatev2_out_0_dft));
memcpy(&state_vars->pneumoautomatev3_out_0_,&pneumoautomatev3_out_0_dft,sizeof(pneumoautomatev3_out_0_dft));
pneumo_engine_init(&engine);

pneumo_tick = -1;
pneumo_active = 1;
