
/*  ------------------------------------------------------
     Routine name:  integr
     Description:
     Project file:  interface.prt

------------------------------------------------------  */

/*  --- Base generator data types --- */
/* Real data type */
typedef double g_real_type;
/* Integer data type */
typedef int g_int_type;
/* Boolean data type */
typedef char g_boolean_type;
/* Complex data type */
typedef complex_64 g_complex_type;
/* Floating point model */
#define g_fp_model_id 0
#define g_fp_model_double


/* Default initialization values */
const g_real_type input_0_dft=0;
const g_real_type input_1_dft=0;
const g_real_type out_0_dft=0;
const g_real_type out_1_dft=0;
const g_real_type out_2_dft=0;
const g_real_type out_3_dft=0;
const g_real_type out_4_dft=0;
const g_real_type out_5_dft=0;
const g_real_type out_6_dft=0;
const g_real_type out_7_dft=0;
const g_real_type out_8_dft=0;
const g_real_type out_9_dft=0;
const g_real_type out_10_dft=0;
const g_real_type out_11_dft=0;
const g_real_type out_12_dft=0;
const g_real_type out_13_dft=0;
const g_real_type out_14_dft=0;
const g_real_type integrv0_out_0_dft=0;
const g_real_type integrv1_out_0_dft=0;

/* Project signal database hash */
const unsigned int sp_database_hash_32=0;
/* Project sheme structure hash */
const unsigned int sp_sheme_hash_32=216255926;


/* Structures defines */
/*  --- Source model preferences --- */
/* Minimum integration step */
#define INTEGRATION_MIN_STEP 0.1
/* Maximum integration step */
#define INTEGRATION_MAX_STEP 0.1
/* Integration synchronization step */
#define INTEGRATION_SYNC_STEP 0.1
/* Integration start step */
#define INTEGRATION_START_STEP 0
/* Model integration method */
#define INTEGRATION_METHOD "0"
/* Model relative error */
#define INTEGRATION_RELATIVE_ERROR 0.0001
/* Model absolute error */
#define INTEGRATION_ABSOLUTE_ERROR 1E-6
/* Model end time */
#define INTEGRATION_END_TIME 1E19
/* Model maximum iteration count */
#define INTEGRATION_MAX_LOOP_ITER_COUNT 10
/* Real time synchronization flag */
#define MODEL_REAL_TIME_SYNC_FLAG 1
/* Real time synchronization gain */
#define MODEL_REAL_TIME_SYNC_GAIN 1
/* Enabled code sections */
#define RUN_SECTION_DEF

/* External variables */
#define ext_vars_count 17

#define input_0 (*(g_real_type*)(ext_vars_addr[0]))
#define input_1 (*(g_real_type*)(ext_vars_addr[1]))
#define out_0 (*(g_real_type*)(ext_vars_addr[2]))
#define out_1 (*(g_real_type*)(ext_vars_addr[3]))
#define out_2 (*(g_real_type*)(ext_vars_addr[4]))
#define out_3 (*(g_real_type*)(ext_vars_addr[5]))
#define out_4 (*(g_real_type*)(ext_vars_addr[6]))
#define out_5 (*(g_real_type*)(ext_vars_addr[7]))
#define out_6 (*(g_real_type*)(ext_vars_addr[8]))
#define out_7 (*(g_real_type*)(ext_vars_addr[9]))
#define out_8 (*(g_real_type*)(ext_vars_addr[10]))
#define out_9 (*(g_real_type*)(ext_vars_addr[11]))
#define out_10 (*(g_real_type*)(ext_vars_addr[12]))
#define out_11 (*(g_real_type*)(ext_vars_addr[13]))
#define out_12 (*(g_real_type*)(ext_vars_addr[14]))
#define out_13 (*(g_real_type*)(ext_vars_addr[15]))
#define out_14 (*(g_real_type*)(ext_vars_addr[16]))

const ext_var_info_record ext_vars_names[ext_vars_count] = {
  {"input:0", "", (void*)&input_0_dft, vt_double,   {1}, 0, dir_input, sizeof(g_real_type)} ,
  {"input:1", "", (void*)&input_1_dft, vt_double,   {1}, 1, dir_input, sizeof(g_real_type)} ,
  {"out:0", "", (void*)&out_0_dft, vt_double,   {1}, 2, dir_out, sizeof(g_real_type)} ,
  {"out:1", "", (void*)&out_1_dft, vt_double,   {1}, 3, dir_out, sizeof(g_real_type)} ,
  {"out:2", "", (void*)&out_2_dft, vt_double,   {1}, 4, dir_out, sizeof(g_real_type)} ,
  {"out:3", "", (void*)&out_3_dft, vt_double,   {1}, 5, dir_out, sizeof(g_real_type)} ,
  {"out:4", "", (void*)&out_4_dft, vt_double,   {1}, 6, dir_out, sizeof(g_real_type)} ,
  {"out:5", "", (void*)&out_5_dft, vt_double,   {1}, 7, dir_out, sizeof(g_real_type)} ,
  {"out:6", "", (void*)&out_6_dft, vt_double,   {1}, 8, dir_out, sizeof(g_real_type)} ,
  {"out:7", "", (void*)&out_7_dft, vt_double,   {1}, 9, dir_out, sizeof(g_real_type)} ,
  {"out:8", "", (void*)&out_8_dft, vt_double,   {1}, 10, dir_out, sizeof(g_real_type)} ,
  {"out:9", "", (void*)&out_9_dft, vt_double,   {1}, 11, dir_out, sizeof(g_real_type)} ,
  {"out:10", "", (void*)&out_10_dft, vt_double,   {1}, 12, dir_out, sizeof(g_real_type)} ,
  {"out:11", "", (void*)&out_11_dft, vt_double,   {1}, 13, dir_out, sizeof(g_real_type)} ,
  {"out:12", "", (void*)&out_12_dft, vt_double,   {1}, 14, dir_out, sizeof(g_real_type)} ,
  {"out:13", "", (void*)&out_13_dft, vt_double,   {1}, 15, dir_out, sizeof(g_real_type)} ,
  {"out:14", "", (void*)&out_14_dft, vt_double,   {1}, 16, dir_out, sizeof(g_real_type)}
};
/* State variables */
#define state_vars_count 2


typedef struct {
  g_real_type integrv0_out_0_;
  g_real_type integrv1_out_0_;
} t_state_vars;



const ext_var_info_record state_vars_names[state_vars_count] = {
  {"integrv0_out_0", "Input pin state variable", (void*)&integrv0_out_0_dft, vt_double,   {1}, offsetof(t_state_vars, integrv0_out_0_), dir_input, sizeof(g_real_type)} ,
  {"integrv1_out_0", "Input pin state variable", (void*)&integrv1_out_0_dft, vt_double,   {1}, offsetof(t_state_vars, integrv1_out_0_), dir_input, sizeof(g_real_type)}
};
typedef char t_consts;
typedef char t_local;

#include "D:/sync/repositories/github/BasePractice/statecraft/simintech-check/11-knuth-elevator/bridge.c"
static double elevator_values[15];
