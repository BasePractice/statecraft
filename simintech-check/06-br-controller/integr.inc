/*  ------------------------------------------------------
     Routine name:  integr
     Description:
     Project file:  codegen.prt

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

switch (action){
case f_Stop:{
};break;
case f_GetDeri:{

/* Index=1
   UID=1
   GeneratorClassName=TIntegrator
   Name=Regulator
   Type=���������� */

integrv1_out_0_deri = consts->integrv1_k_*locals->integrv2_out_0_;
};break;
case f_GetAlgFun:{
};break;
default:{

/* Index=0
   UID=0
   GeneratorClassName=TInputPin
   Name=Setpoint
   Type=������� ������� */

state_vars->integrv0_out_0_ = ((input_0));

/* Index=2
   UID=2
   GeneratorClassName=TSumSrc
   Name=Error
   Type=�������� */

locals->integrv2_out_0_ = state_vars->integrv0_out_0_-integrv1_out_0;

/* Index=3
   UID=3
   GeneratorClassName=TOutPin
   Name=RegOutput
   Type=�������� ������� */

out_0 = integrv1_out_0;
};break;
};
