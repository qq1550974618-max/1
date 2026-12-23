shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,fog_disabled;
uniform float t;
uniform float dissolve;
uniform float gust;
uniform vec3 ink:source_color=vec3(.86,.29,.093);
float rim(float d,float r,float w){return 1.-smoothstep(w*.23,w,abs(d-r));}
void fragment(){
 vec2 p=UV*2.-1.;
 float a=atan(p.y,p.x);
 float r=length(p);
 float k=fract((a-t*.713)*1.909859+.5)-.5;
 vec2 l=vec2(cos(k*.5236),sin(k*.5236))*r;
 float curve=length((l-vec2(.576,.0))*vec2(3.71,7.73));
 float small=abs((l.x-.923)*1.18)+abs(l.y*.73);
 float tick=abs(fract((a+t*.31)*15.279+.5)-.5);
 float bars=(1.-smoothstep(.0,.073,tick))*step(.832,r)*step(r,.909);
 float flowers=rim(curve,.942,.067)+rim(curve,.76,.023);
 float crest=rim(r,.72+.069*cos((a-t*.73)*12.),.004)*.76;
 float glint=rim(small,.079,.008)+rim(small,.044,.005);
 float value=rim(r,.924,.006)+.54*rim(r,.895,.003)+rim(r,.829,.007)+rim(r,.29,.008)+.41*bars+flowers+glint+crest;
 vec3 color=mix(ink,vec3(1.,.84,.51),.5+.5*cos(a*6.-t*6.));
 color=color*value+ink*.12*exp(-abs(r-.68)*6.);
 float bright=pow(max(.0,cos(a*4.+1.7*t)),9.);
 ALBEDO=color*(1.17+gust+bright);
 ALPHA=dissolve*min(1.,.37+value);
}
