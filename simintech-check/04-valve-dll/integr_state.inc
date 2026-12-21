/*  ------------------------------------------------------
     Routine name:  integr
     Description:
     Project file:  model.prt

------------------------------------------------------  */

/*       Local stack variables                */
g_int_type i;
g_int_type j;
g_int_type c;
g_int_type itmp1;
g_int_type itmp2;
g_int_type itmp3;
g_real_type tmp1;
g_real_type tmp2;
g_real_type tmp3;
g_real_type tmp4;
g_real_type tmp5;
g_real_type tmp6;
g_real_type tmp7;
g_boolean_type f;
g_boolean_type tmp_f_1;
g_boolean_type u_s;
g_boolean_type u_r;
ret = 0;


/* Index=8
   UID=8
   GeneratorClassName=TTimeAccept_On
   Name=OpenTimeout
   Type=�������� �� ��������� */

if(action==f_GoodStep){
state_vars->integrv8_t_ = state_vars->integrv8_last_t_;
state_vars->integrv8_timer_ = state_vars->integrv8_last_timer_;
};

/* Index=9
   UID=9
   GeneratorClassName=TTimeAccept_On
   Name=CloseTimeout
   Type=�������� �� ��������� */

if(action==f_GoodStep){
state_vars->integrv9_t_ = state_vars->integrv9_last_t_;
state_vars->integrv9_timer_ = state_vars->integrv9_last_timer_;
};
