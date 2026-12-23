shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void fragment(){
 vec2 d=UV*2.-1.;
 ALBEDO=vec3(.004,.002,.009);
 ALPHA=.52*pow(max(0.,1.-dot(d,d)),2.);
}
