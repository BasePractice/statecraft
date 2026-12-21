
/*  ------------------------------------------------------
     Routine name:  integr
     Description:
     Project file:  model.prt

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
const g_boolean_type input_0_dft=0;
const g_boolean_type input_1_dft=0;
const g_boolean_type input_2_dft=0;
const g_boolean_type out_0_dft=0;
const g_boolean_type out_1_dft=0;
const g_boolean_type out_2_dft=0;
const g_boolean_type out_3_dft=0;
const g_boolean_type out_4_dft=0;
const g_real_type integrv8_t_dft=0;
const g_real_type integrv8_last_t_dft=0;
const g_real_type integrv9_t_dft=7;
const g_real_type integrv9_last_t_dft=7;
const g_boolean_type integrv0_out_0_dft=0;
const g_boolean_type integrv1_out_0_dft=0;
const g_boolean_type integrv2_out_0_dft=0;
const g_boolean_type integrv8_out_0_dft=0;
const g_boolean_type integrv8_timer_dft=0;
const g_boolean_type integrv8_last_timer_dft=0;
const g_boolean_type integrv9_out_0_dft=0;
const g_boolean_type integrv9_timer_dft=1;
const g_boolean_type integrv9_last_timer_dft=1;
const g_real_type integrv8_tau_dft=7;
const g_real_type integrv9_tau_dft=7;
const g_boolean_type integrv3_out_0_dft=1;
const g_boolean_type integrv4_out_0_dft=1;
const g_boolean_type integrv5_out_0_dft=1;
const g_boolean_type integrv6_out_0_dft=0;
const g_boolean_type integrv7_out_0_dft=1;

/* Project signal database hash */
const unsigned int sp_database_hash_32=0;
/* Project sheme structure hash */
const unsigned int sp_sheme_hash_32=3651446622;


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
#define STATE_SECTION_DEF

/* External variables */
#define ext_vars_count 8

#define input_0 (*(g_boolean_type*)(ext_vars_addr[0]))
#define input_1 (*(g_boolean_type*)(ext_vars_addr[1]))
#define input_2 (*(g_boolean_type*)(ext_vars_addr[2]))
#define out_0 (*(g_boolean_type*)(ext_vars_addr[3]))
#define out_1 (*(g_boolean_type*)(ext_vars_addr[4]))
#define out_2 (*(g_boolean_type*)(ext_vars_addr[5]))
#define out_3 (*(g_boolean_type*)(ext_vars_addr[6]))
#define out_4 (*(g_boolean_type*)(ext_vars_addr[7]))

const ext_var_info_record ext_vars_names[ext_vars_count] = {
  {"input:0", "", (void*)&input_0_dft, vt_bool,   {1}, 0, dir_input, sizeof(g_boolean_type)} ,
  {"input:1", "", (void*)&input_1_dft, vt_bool,   {1}, 1, dir_input, sizeof(g_boolean_type)} ,
  {"input:2", "", (void*)&input_2_dft, vt_bool,   {1}, 2, dir_input, sizeof(g_boolean_type)} ,
  {"out:0", "", (void*)&out_0_dft, vt_bool,   {1}, 3, dir_out, sizeof(g_boolean_type)} ,
  {"out:1", "", (void*)&out_1_dft, vt_bool,   {1}, 4, dir_out, sizeof(g_boolean_type)} ,
  {"out:2", "", (void*)&out_2_dft, vt_bool,   {1}, 5, dir_out, sizeof(g_boolean_type)} ,
  {"out:3", "", (void*)&out_3_dft, vt_bool,   {1}, 6, dir_out, sizeof(g_boolean_type)} ,
  {"out:4", "", (void*)&out_4_dft, vt_bool,   {1}, 7, dir_out, sizeof(g_boolean_type)}
};
/* State variables */
#define state_vars_count 13


typedef struct {
  g_real_type integrv8_t_;
  g_real_type integrv8_last_t_;
  g_real_type integrv9_t_;
  g_real_type integrv9_last_t_;
  g_boolean_type integrv0_out_0_;
  g_boolean_type integrv1_out_0_;
  g_boolean_type integrv2_out_0_;
  g_boolean_type integrv8_out_0_;
  g_boolean_type integrv8_timer_;
  g_boolean_type integrv8_last_timer_;
  g_boolean_type integrv9_out_0_;
  g_boolean_type integrv9_timer_;
  g_boolean_type integrv9_last_timer_;
} t_state_vars;



const ext_var_info_record state_vars_names[state_vars_count] = {
  {"integrv8_t", "TTimeAccept_On curent time", (void*)&integrv8_t_dft, vt_double,   {1}, offsetof(t_state_vars, integrv8_t_), dir_input, sizeof(g_real_type)} ,
  {"integrv8_last_t", "TTimeAccept_On last time", (void*)&integrv8_last_t_dft, vt_double,   {1}, offsetof(t_state_vars, integrv8_last_t_), dir_input, sizeof(g_real_type)} ,
  {"integrv9_t", "TTimeAccept_On curent time", (void*)&integrv9_t_dft, vt_double,   {1}, offsetof(t_state_vars, integrv9_t_), dir_input, sizeof(g_real_type)} ,
  {"integrv9_last_t", "TTimeAccept_On last time", (void*)&integrv9_last_t_dft, vt_double,   {1}, offsetof(t_state_vars, integrv9_last_t_), dir_input, sizeof(g_real_type)} ,
  {"integrv0_out_0", "Input pin state variable", (void*)&integrv0_out_0_dft, vt_bool,   {1}, offsetof(t_state_vars, integrv0_out_0_), dir_input, sizeof(g_boolean_type)} ,
  {"integrv1_out_0", "Input pin state variable", (void*)&integrv1_out_0_dft, vt_bool,   {1}, offsetof(t_state_vars, integrv1_out_0_), dir_input, sizeof(g_boolean_type)} ,
  {"integrv2_out_0", "Input pin state variable", (void*)&integrv2_out_0_dft, vt_bool,   {1}, offsetof(t_state_vars, integrv2_out_0_), dir_input, sizeof(g_boolean_type)} ,
  {"integrv8_out_0", "TTimeAccept_On out value", (void*)&integrv8_out_0_dft, vt_bool,   {1}, offsetof(t_state_vars, integrv8_out_0_), dir_input, sizeof(g_boolean_type)} ,
  {"integrv8_timer", "TTimeAccept_On timer flags", (void*)&integrv8_timer_dft, vt_bool,   {1}, offsetof(t_state_vars, integrv8_timer_), dir_input, sizeof(g_boolean_type)} ,
  {"integrv8_last_timer", "TTimeAccept_On last timer flags", (void*)&integrv8_last_timer_dft, vt_bool,   {1}, offsetof(t_state_vars, integrv8_last_timer_), dir_input, sizeof(g_boolean_type)} ,
  {"integrv9_out_0", "TTimeAccept_On out value", (void*)&integrv9_out_0_dft, vt_bool,   {1}, offsetof(t_state_vars, integrv9_out_0_), dir_input, sizeof(g_boolean_type)} ,
  {"integrv9_timer", "TTimeAccept_On timer flags", (void*)&integrv9_timer_dft, vt_bool,   {1}, offsetof(t_state_vars, integrv9_timer_), dir_input, sizeof(g_boolean_type)} ,
  {"integrv9_last_timer", "TTimeAccept_On last timer flags", (void*)&integrv9_last_timer_dft, vt_bool,   {1}, offsetof(t_state_vars, integrv9_last_timer_), dir_input, sizeof(g_boolean_type)}
};
/* Constants */
#define const_count 2


typedef struct {
  g_real_type integrv8_tau_;
  g_real_type integrv9_tau_;
} t_consts;



const ext_var_info_record const_names[const_count] = {
  {"integrv8_tau", "TTimeAccept_On Tau", (void*)&integrv8_tau_dft, vt_double,   {1}, offsetof(t_consts, integrv8_tau_), dir_input, sizeof(g_real_type)} ,
  {"integrv9_tau", "TTimeAccept_On Tau", (void*)&integrv9_tau_dft, vt_double,   {1}, offsetof(t_consts, integrv9_tau_), dir_input, sizeof(g_real_type)}
};
/* Local variables */
#define local_count 5


typedef struct {
  g_boolean_type integrv3_out_0_;
  g_boolean_type integrv4_out_0_;
  g_boolean_type integrv5_out_0_;
  g_boolean_type integrv6_out_0_;
  g_boolean_type integrv7_out_0_;
} t_local;
