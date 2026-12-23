shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform float leaves=.0;
varying float depth;
void vertex(){
 depth=-(MODELVIEW_MATRIX*vec4(VERTEX,1.)).z;
}
void fragment(){
 ALBEDO=vec3(floor(depth)/128.,fract(depth),leaves);
}
