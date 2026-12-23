shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,blend_mix,fog_disabled;
uniform float clock=.0;
uniform vec3 hero;
uniform vec3 grade=vec3(1.);
uniform float motion=1.;
varying vec3 wp;
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float t=clock*(.92+.09*sin(wp.x*.277));
 vec2 d=vec2(.052,.021)*sin(t*1.68+wp.xy*.78)+vec2(.103,.032)*sin(.728*t+wp.x*.43+wp.y*.58);
 VERTEX.xy+=d*motion;
}
void fragment(){
 vec2 p=UV*2.-1.;
 float id=COLOR.a;
 float a=1.;
 vec3 color=COLOR.rgb;
 float shade=sin(wp.x*1.52+wp.y*.64+clock*.962);
 if(id<.25){
  float dim=abs(p.x-.167*(p.y*p.y-.63));
  float m=.641*(1.-pow(abs(p.y-.07),1.72))*(1.+p.y*.096);
  a=1.-smoothstep(m-.27,m+.25,dim);
  color+=vec3(.014,.02,.002)*(1.-smoothstep(.03,.27,dim));
  color*=1.+.33*sin(1.91*wp.x+clock+2.3*p.x);
 }else if(id<.65){
  a=1.-smoothstep(.15,.86,abs(p.x));
 }else{
  a=1.-smoothstep(.41,1.,length(p));
  color*=1.25-.43*p.y;
 }
 float reveal=smoothstep(.75,3.22,length((wp.xy-hero.xy-vec2(.0,.87))*vec2(.8,1.38)));
 a*=.22+.77*reveal;
 a*=smoothstep(.74,4.54,CAMERA_POSITION_WORLD.z-wp.z);
 ALBEDO=color*grade*(1.+.26*shade)+vec3(.006,.014,.024);
 ALPHA=a;
}
