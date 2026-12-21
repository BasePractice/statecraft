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

switch (action){
case f_Stop:{
};break;
case f_GetDeri:{
};break;
case f_GetAlgFun:{
};break;
default:{

/* Index=0
   UID=0
   GeneratorClassName=TInputPin
   Name=cmdOpen
   Type=������� ������� */

state_vars->integrv0_out_0_ = ((input_0));

/* Index=1
   UID=1
   GeneratorClassName=TInputPin
   Name=isOpen
   Type=������� ������� */

state_vars->integrv1_out_0_ = ((input_1));

/* Index=2
   UID=2
   GeneratorClassName=TInputPin
   Name=isClose
   Type=������� ������� */

state_vars->integrv2_out_0_ = ((input_2));

/* Index=3
   UID=3
   GeneratorClassName=TNotSrc
   Name=NotOpen
   Type=�������� �� */

locals->integrv3_out_0_ = !state_vars->integrv1_out_0_;

/* Index=4
   UID=4
   GeneratorClassName=TNotSrc
   Name=NotClose
   Type=�������� �� */

locals->integrv4_out_0_ = !state_vars->integrv2_out_0_;

/* Index=5
   UID=5
   GeneratorClassName=TNotSrc
   Name=NotCommand
   Type=�������� �� */

locals->integrv5_out_0_ = !state_vars->integrv0_out_0_;

/* Index=6
   UID=6
   GeneratorClassName=TAndSrc
   Name=Opening
   Type=�������� � */

locals->integrv6_out_0_ = state_vars->integrv0_out_0_ && locals->integrv3_out_0_;

/* Index=7
   UID=7
   GeneratorClassName=TAndSrc
   Name=Closing
   Type=�������� � */

locals->integrv7_out_0_ = locals->integrv5_out_0_ && locals->integrv4_out_0_;

/* Index=8
   UID=8
   GeneratorClassName=TTimeAccept_On
   Name=OpenTimeout
   Type=�������� �� ��������� */

tmp1 = state_vars->integrv8_t_;
u_s = state_vars->integrv8_timer_;
if(u_s){
tmp1 = tmp1-step;
if(tmp1<0){tmp1 = 0;}else{
if(tmp1>consts->integrv8_tau_){tmp1 = consts->integrv8_tau_;};
};
}else{
tmp1 = 0;
};
f = locals->integrv6_out_0_;
if(!f){
u_s = 0;
tmp1 = 0;
};
if(f && (!u_s)){
u_s = 1;
tmp1 = consts->integrv8_tau_;
};
if(f && (tmp1<=0)){
state_vars->integrv8_out_0_ = 1;
}else{
state_vars->integrv8_out_0_ = 0;
};
if(action==f_GoodStep){
state_vars->integrv8_last_t_ = tmp1;
state_vars->integrv8_last_timer_ = u_s;
};
if((solver_data->fPreciseSrcStep)&&(tmp1>0)){
 solver_data->fsetstep = 1;
 solver_data->newstep  = fmin(solver_data->newstep,fmax(tmp1-(0.5*solver_data->Hmin),0));
};

/* Index=9
   UID=9
   GeneratorClassName=TTimeAccept_On
   Name=CloseTimeout
   Type=�������� �� ��������� */

tmp1 = state_vars->integrv9_t_;
u_s = state_vars->integrv9_timer_;
if(u_s){
tmp1 = tmp1-step;
if(tmp1<0){tmp1 = 0;}else{
if(tmp1>consts->integrv9_tau_){tmp1 = consts->integrv9_tau_;};
};
}else{
tmp1 = 0;
};
f = locals->integrv7_out_0_;
if(!f){
u_s = 0;
tmp1 = 0;
};
if(f && (!u_s)){
u_s = 1;
tmp1 = consts->integrv9_tau_;
};
if(f && (tmp1<=0)){
state_vars->integrv9_out_0_ = 1;
}else{
state_vars->integrv9_out_0_ = 0;
};
if(action==f_GoodStep){
state_vars->integrv9_last_t_ = tmp1;
state_vars->integrv9_last_timer_ = u_s;
};
if((solver_data->fPreciseSrcStep)&&(tmp1>0)){
 solver_data->fsetstep = 1;
 solver_data->newstep  = fmin(solver_data->newstep,fmax(tmp1-(0.5*solver_data->Hmin),0));
};

/* Index=10
   UID=10
   GeneratorClassName=TOutPin
   Name=OpenAlarm
   Type=�������� ������� */

out_0 = state_vars->integrv8_out_0_;

/* Index=11
   UID=11
   GeneratorClassName=TOutPin
   Name=OpenRun
   Type=�������� ������� */

out_1 = locals->integrv6_out_0_;

/* Index=12
   UID=12
   GeneratorClassName=TOutPin
   Name=cmdOut
   Type=�������� ������� */

out_2 = state_vars->integrv0_out_0_;

/* Index=13
   UID=13
   GeneratorClassName=TOutPin
   Name=CloseRun
   Type=�������� ������� */

out_3 = locals->integrv7_out_0_;

/* Index=14
   UID=14
   GeneratorClassName=TOutPin
   Name=CloseAlarm
   Type=�������� ������� */

out_4 = state_vars->integrv9_out_0_;
};break;
};
