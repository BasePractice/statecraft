/*  ------------------------------------------------------
     Routine name:  integr
     Description:
     Project file:  model.prt

------------------------------------------------------  */

g_int_type i;
g_int_type j;
g_int_type c;
ret = 0;
memcpy(&state_vars->integrv8_t_,&integrv8_t_dft,sizeof(integrv8_t_dft));
memcpy(&state_vars->integrv8_last_t_,&integrv8_last_t_dft,sizeof(integrv8_last_t_dft));
memcpy(&state_vars->integrv9_t_,&integrv9_t_dft,sizeof(integrv9_t_dft));
memcpy(&state_vars->integrv9_last_t_,&integrv9_last_t_dft,sizeof(integrv9_last_t_dft));
memcpy(&state_vars->integrv0_out_0_,&integrv0_out_0_dft,sizeof(integrv0_out_0_dft));
memcpy(&state_vars->integrv1_out_0_,&integrv1_out_0_dft,sizeof(integrv1_out_0_dft));
memcpy(&state_vars->integrv2_out_0_,&integrv2_out_0_dft,sizeof(integrv2_out_0_dft));
memcpy(&state_vars->integrv8_out_0_,&integrv8_out_0_dft,sizeof(integrv8_out_0_dft));
memcpy(&state_vars->integrv8_timer_,&integrv8_timer_dft,sizeof(integrv8_timer_dft));
memcpy(&state_vars->integrv8_last_timer_,&integrv8_last_timer_dft,sizeof(integrv8_last_timer_dft));
memcpy(&state_vars->integrv9_out_0_,&integrv9_out_0_dft,sizeof(integrv9_out_0_dft));
memcpy(&state_vars->integrv9_timer_,&integrv9_timer_dft,sizeof(integrv9_timer_dft));
memcpy(&state_vars->integrv9_last_timer_,&integrv9_last_timer_dft,sizeof(integrv9_last_timer_dft));
memcpy(&consts->integrv8_tau_,&integrv8_tau_dft,sizeof(integrv8_tau_dft));
memcpy(&consts->integrv9_tau_,&integrv9_tau_dft,sizeof(integrv9_tau_dft));
memcpy(&locals->integrv3_out_0_,&integrv3_out_0_dft,sizeof(integrv3_out_0_dft));
memcpy(&locals->integrv4_out_0_,&integrv4_out_0_dft,sizeof(integrv4_out_0_dft));
memcpy(&locals->integrv5_out_0_,&integrv5_out_0_dft,sizeof(integrv5_out_0_dft));
memcpy(&locals->integrv6_out_0_,&integrv6_out_0_dft,sizeof(integrv6_out_0_dft));
memcpy(&locals->integrv7_out_0_,&integrv7_out_0_dft,sizeof(integrv7_out_0_dft));
