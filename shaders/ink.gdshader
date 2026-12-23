shader_type spatial;
render_mode unshaded,cull_front,fog_disabled;
uniform float width=1.8;
uniform vec3 color:source_color=vec3(.105,.085,.159);
#include "res://shaders/bob_motion.gdshaderinc"
instance uniform float cuff_depth : instance_index(0) = 0.;
void vertex(){
 bob_motion(VERTEX,NORMAL);
 vec3 eye=(MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz;
 vec3 n=normalize(MODELVIEW_NORMAL_MATRIX*NORMAL);
 eye+=n*.002*width;
 eye.z+=cuff_depth*(1.-smoothstep(7.,52.,VERTEX.y));
 POSITION=PROJECTION_MATRIX*vec4(eye,1.);
}
void fragment(){ALBEDO=color;
 // Orthographic relief. R = depth along camera axis, GB = view normal XY.
 if(CAMERA_VISIBLE_LAYERS==12u) {
    vec3 rel_n=normalize(NORMAL);
    if(rel_n.z<.0)rel_n=-rel_n;
    ALBEDO=vec3(clamp(.5+(VERTEX.z+4.)*.32,.01,.99),rel_n.xy*.5+.5);
 }
}
