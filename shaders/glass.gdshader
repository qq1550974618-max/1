shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never,blend_add, fog_disabled;
uniform vec3 colour : source_color=vec3(.95,.67,.4);
uniform float strength = 1.;
uniform float power = 4.;
uniform bool beam=false;
void fragment(){
 float l=clamp(1.-length(UV-.5)*2.,0.,1.);
 if(beam) l=(1.-abs(UV.x-.5)*2.)*(1.-UV.y);
 ALBEDO=colour*strength*COLOR.rgb;
 ALPHA=pow(l,power)*COLOR.a;
}
