
/*  ------------------------------------------------------
     Routine name:  DelayAutomate
     Description:
     Project file:  controller.prt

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
const g_boolean_type out_0_dft=0;
const g_boolean_type delayautomatev0_out_0_dft=0;
const g_boolean_type delayautomatev1_out_0_dft=0;

/* Project signal database hash */
const unsigned int sp_database_hash_32=0;
/* Project sheme structure hash */
const unsigned int sp_sheme_hash_32=3394247223;


/* Structures defines */
/*  --- Source model preferences --- */
/* Minimum integration step */
#define INTEGRATION_MIN_STEP 0.001
/* Maximum integration step */
#define INTEGRATION_MAX_STEP 0.001
/* Integration synchronization step */
#define INTEGRATION_SYNC_STEP 0
/* Integration start step */
#define INTEGRATION_START_STEP 0
/* Model integration method */
#define INTEGRATION_METHOD "0"
/* Model relative error */
#define INTEGRATION_RELATIVE_ERROR 0.0001
/* Model absolute error */
#define INTEGRATION_ABSOLUTE_ERROR 1E-6
/* Model end time */
#define INTEGRATION_END_TIME 10
/* Model maximum iteration count */
#define INTEGRATION_MAX_LOOP_ITER_COUNT 10
/* Enabled code sections */
#define RUN_SECTION_DEF

/* External variables */
#define ext_vars_count 2

#define input_0 (*(g_boolean_type*)(ext_vars_addr[0]))
#define out_0 (*(g_boolean_type*)(ext_vars_addr[1]))

const ext_var_info_record ext_vars_names[ext_vars_count] = {
  {"input:0", "", (void*)&input_0_dft, vt_bool,   {1}, 0, dir_input, sizeof(g_boolean_type)} ,
  {"out:0", "", (void*)&out_0_dft, vt_bool,   {1}, 1, dir_out, sizeof(g_boolean_type)}
};
/* State variables */
#define state_vars_count 2


typedef struct {
  g_boolean_type delayautomatev0_out_0_;
  g_boolean_type delayautomatev1_out_0_;
} t_state_vars;



const ext_var_info_record state_vars_names[state_vars_count] = {
  {"delayautomatev0_out_0", "Input pin state variable", (void*)&delayautomatev0_out_0_dft, vt_bool,   {1}, offsetof(t_state_vars, delayautomatev0_out_0_), dir_input, sizeof(g_boolean_type)} ,
  {"delayautomatev1_out_0", "Language out", (void*)&delayautomatev1_out_0_dft, vt_bool,   {1}, offsetof(t_state_vars, delayautomatev1_out_0_), dir_out, sizeof(g_boolean_type)}
};
typedef char t_consts;
typedef char t_local;
#include "D:/sync/repositories/github/BasePractice/statecraft/simintech-check/07-delay/sources/delay_fsm.h"
#include "D:/sync/repositories/github/BasePractice/statecraft/simintech-check/07-delay/sources/delay_fsm.c"
struct DelayEngine engine = {DEFAULT_DELAY_STATE};
enum DelayInputSymbol symbol;
enum DelayOutputSymbol output;

static int delay_tick;
static enum DelayOutputSymbol delay_value;
