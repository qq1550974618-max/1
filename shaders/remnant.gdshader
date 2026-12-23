shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, fog_disabled, shadows_disabled;
#include "res://shaders/departure.gdshaderinc"
uniform sampler2D portrait:source_color, filter_linear, repeat_disable;
uniform float residue_time=0.;
uniform float heading=1.;
varying vec4 tint;
varying float rarity;
void vertex(){
 vec2 uv0=INSTANCE_CUSTOM.xy;
 float k=INSTANCE_CUSTOM.z;
 float f=INSTANCE_CUSTOM.w;
 float when=lift_at(uv0,heading);
 float life=.52+.81*k;
 float a=(residue_time-when*1.13+.018)/life;
 float t=clamp(a,0.,1.);
 float seed=f*6.2831853;
 vec4 source=textureLod(portrait,uv0,0.);
 float gold=step(.847,f);
 float star=step(.92,k);
 float shape=fract(29.875*k);
 vec2 v=VERTEX.xy;
 vec3 begin=vec3((uv0-vec2(.5))*vec2(3.2,-3.2),.062+.112*shape);
 vec2 dir=vec2(-heading*(.09+.22*k)+sin(seed)*.35,.46+.97*k);
 vec2 offset=dir*t+vec2(.17*(sin(t*6.+seed)-sin(seed))*t,.096*sin(t*4.+seed)*t);
 offset.x+=t*t*.71+sin((uv0.y+uv0.x)*7.-t*4.7)*.23*t;
 float size=(.017+.031*f+.048*star)*(.87+.31*cos(t*8.+seed))*(1.-.53*t*t);
 float r=seed+(.6+t*3.)*sin(seed);
 VERTEX=begin+vec3(offset,t*.46*sin(seed))+
     vec3(mat2(vec2(cos(r),sin(r)),vec2(-sin(r),cos(r)))*(v*vec2(.86,1.4))*size,0.);
 vec3 pearl=mix(vec3(.43,1.,1.45),vec3(.92,.85,1.53),shape);
 pearl=mix(pearl,vec3(1.55,1.06,.57),gold);
 tint=vec4(pearl*(.741+min(source.b,.6)*.5),smoothstep(.43,.85,source.a)*smoothstep(0.,.048,a)*(1.-smoothstep(.33,1.,a))*(.58+star*.32));
 rarity=star;
}
void fragment(){
 vec2 p=abs(UV*2.-1.);
 float d=dot(p,p);
 float seedling=exp(-d*5.8)+.22*exp(-d*2.9);
 float ray=rarity*max(0.,1.-min(p.x,p.y)*23.)*(1.-smoothstep(.1,.92,max(p.x,p.y)));
 ALBEDO=tint.rgb;
 ALPHA=tint.a*(seedling+.67*ray);
}
