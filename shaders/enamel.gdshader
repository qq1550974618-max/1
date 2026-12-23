shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled,depth_draw_never;
#include "res://shaders/shade_tree.gdshaderinc"
#include "res://shaders/courtyard_air.gdshaderinc"
uniform sampler2D inlay:source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform float life=0.;
varying vec3 wp;
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec4 paint=texture(inlay,UV,.56);
 if(paint.a<.009)discard;
 float sun=field(wp);
 float x=CAMERA_POSITION_WORLD.x;
 vec3 copper=paint.rgb;
 vec3 umber=ash_ice(x)*.76+sun_fire(x)*(.21+.613*sun);
 float lit=0.;
 {
   lit=smoothstep(.092,.386,paint.r-paint.b)*smoothstep(.19,.7,paint.r);
   float breath=.842+.096*sin(.87*dusk_time+life)+.057*cos(.651*dusk_time-2.63*life);
   float lit_room=.52+.26*fract(sin(life*12.2)*1643.91);
   copper*=mix(umber,vec3(1.18,1.042,.831)*breath*lit_room,lit);
   copper+=vec3(.12,.034,.008)*lit;
   copper=courtyard_air(copper,wp,x,lit);
 }
 ALBEDO=(copper+vec3(.062,.142,.197)*shard_light.w*exp(-abs(wp.x-shard_light.x)*.791))*glaze;
 ALPHA=paint.a*.79;
}
