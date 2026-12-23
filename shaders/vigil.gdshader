shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;
uniform float clock;
uniform vec4 gust;
uniform vec3 flare;
uniform float warmth=1.;
uniform float rite=0.;
varying vec4 wax;
void vertex(){
 vec3 p=MODEL_MATRIX[3].xyz;
 float seed=INSTANCE_CUSTOM.r;
 vec2 ray=p.xy-gust.xy;
 float local=exp(-dot(ray,ray)*.166)*gust.z;
 float shock=exp(-abs(p.x-flare.x)*.42)*flare.z;
 float w=sin(.91*clock-.45*p.x)+.55*sin(clock*2.43+.71*p.z);
 float flutter=sin(clock*(6.71+3.24*seed)+31.*seed)+.35*sin(clock*16.52+seed*11.);
 wax=vec4(seed,.064*w+.033*flutter-.45*gust.w*local+.33*shock*sign(p.x-flare.x),.96+.081*flutter-.14*local-.13*shock,.26+.71*seed);
}
void fragment(){
 vec2 p=(UV-.5)*vec2(5.8,-5.8);
 float s=clamp(p.y+.52,0.,1.4);
 float u=p.x-wax.y*s*s-.041*sin(wax.x*21.+clock*7.13+s*3.)*s;
 float v=(p.y+.48)/wax.z;
 float wide=.164*sqrt(clamp(sin(clamp(v,0.,1.)*3.14159),.0,1.))*(1.26-.76*v);
 float body=(1.-smoothstep(wide*.34,wide+.042,abs(u)))*smoothstep(-.048,.06,v)*(1.-smoothstep(.85,1.06,v));
 float hearth=exp(-94.*u*u-23.*(v-.22)*(v-.22));
 float mist=exp(-dot(p,p)*1.51)+.28*exp(-dot(p,p)*.52);
 vec3 wick=mix(vec3(1.,.28,.041),vec3(1.,.72,.29),(1.-smoothstep(.04,.81,v)));
 vec3 light=(body*wick*2.68+hearth*vec3(2.46,2.27,1.52)+mist*vec3(.128,.043,.012))*warmth;
 ALBEDO=mix(light,light.bgr*vec3(1.16,.94,.79),rite*.73);
 ALPHA=clamp(wax.z*(.55+wax.w*.62),0.,1.)*(1.-smoothstep(2.04,2.89,length(p)));
}
