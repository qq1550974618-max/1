shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,depth_test_disabled,fog_disabled;
#define TIDE_FRONT
#include "res://shaders/lunar_mask.gdshaderinc"
#include "res://shaders/swallowtail_paint.gdshaderinc"
