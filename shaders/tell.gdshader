shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled, shadows_disabled;
void fragment(){
 vec2 xy=UV*2.-1.;
 float cov=1.-smoothstep(.16,1.,dot(xy,xy));
 ALBEDO=COLOR.rgb;
 ALPHA=cov*COLOR.a;
}
