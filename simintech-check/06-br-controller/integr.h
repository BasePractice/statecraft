
/*  ------------------------------------------------------
     Routine name:  integr
     Description:
     Project file:  codegen.prt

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
const g_real_type input_0_dft=1;
const g_real_type out_0_dft=0;
const g_real_type integrv1_out_0_dft=0;
const g_real_type integrv0_out_0_dft=1;
const g_real_type integrv1_k_dft=1;
const g_real_type integrv2_out_0_dft=1;

/* Project signal database hash */
const unsigned int sp_database_hash_32=0;
/* Project sheme structure hash */
const unsigned int sp_sheme_hash_32=3646161818;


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
#define ext_vars_count 2

#define input_0 (*(g_real_type*)(ext_vars_addr[0]))
#define out_0 (*(g_real_type*)(ext_vars_addr[1]))

const ext_var_info_record ext_vars_names[ext_vars_count] = {
  {"input:0", "", (void*)&input_0_dft, vt_double,   {1}, 0, dir_input, sizeof(g_real_type)} ,
  {"out:0", "", (void*)&out_0_dft, vt_double,   {1}, 1, dir_out, sizeof(g_real_type)}
};
/* Dynamical variables */
#define din_vars_count 1


#define din_vars_dimension 1
#define integrv1_out_0 din_vars[0]
#define integrv1_out_0_deri derivates[0]

const ext_var_info_record din_vars_names[din_vars_count] = {
  {"integrv1_out_0", "TIntegrator integrator output", (void*)&integrv1_out_0_dft, vt_double,   {1}, 0, dir_input, sizeof(g_real_type)}
};
/* State variables */
#define state_vars_count 1


typedef struct {
  g_real_type integrv0_out_0_;
} t_state_vars;



const ext_var_info_record state_vars_names[state_vars_count] = {
  {"integrv0_out_0", "Input pin state variable", (void*)&integrv0_out_0_dft, vt_double,   {1}, offsetof(t_state_vars, integrv0_out_0_), dir_input, sizeof(g_real_type)}
};
/* Constants */
#define const_count 1


typedef struct {
  g_real_type integrv1_k_;
} t_consts;



const ext_var_info_record const_names[const_count] = {
  {"integrv1_k", "TIntegrator gain", (void*)&integrv1_k_dft, vt_double,   {1}, offsetof(t_consts, integrv1_k_), dir_input, sizeof(g_real_type)}
};
/* Local variables */
#define local_count 1


typedef struct {
  g_real_type integrv2_out_0_;
} t_local;
