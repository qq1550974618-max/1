shader_type spatial;
render_mode unshaded,fog_disabled,depth_draw_never,cull_disabled,blend_mix;
void fragment(){
 ALBEDO=COLOR.rgb*.47+vec3(.012,.021,.039);
 ALPHA=COLOR.a;
}
