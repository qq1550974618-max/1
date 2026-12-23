shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,depth_test_disabled,cull_disabled,fog_disabled,shadows_disabled;
#define TIDE_FRONT
#include "res://shaders/lunar_mask.gdshaderinc"
#include "res://shaders/lace_paint.gdshaderinc"
