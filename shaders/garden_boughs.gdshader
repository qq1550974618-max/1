shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float clock;
uniform vec3 observer;
uniform vec3 hero;
uniform vec4 gust;
uniform vec3 grade=vec3(1.);
varying vec3 wp;
varying float out_of_focus;
varying float pressure;
varying float cover;

void vertex(){
 vec3 v=VERTEX;
 float top=step(4.5,v.y);
 float tip=COLOR.a*clamp(UV.y*.64+.5,0.,1.);
 float span=smoothstep(.0,2.16,mix(v.y+.78,8.39-v.y,top));
 float wind=clock*.813+.358*v.x+.13*v.z;
 float gust_here=gust.z*exp(-abs(v.x-gust.x)*.528);
 float flex=span*(.72+.2*COLOR.b);
 v.x+=flex*(.083*sin(wind)+.046*sin(.51*wind+.41)+gust_here*gust.w*.12);
 v.x+=tip*(.026*sin(wind*1.72+COLOR.b*2.)+.026*gust_here*gust.w);
 wp=v;
 VERTEX=v;
 out_of_focus=smoothstep(6.7,11.3,v.z);
 // Let cinematic close-ups pass the boughs before they approach the lens.
 cover=smoothstep(14.62,19.94,observer.z);
 pressure=gust_here;
}
void fragment(){
 vec2 p=UV;
 float leaf=COLOR.a;
 float r=mix(.185,.365,out_of_focus);
 float opacity=.0;
 if(leaf<.5){
  float core=COLOR.g*(1.-.17*p.y);
  float d=abs(p.x);
  opacity=(1.-smoothstep(-.38,.991,d-core))*(1.-smoothstep(.57,1.,abs(p.y)))*min(1.,core*2.2);
 }else{
  p.x+=.186*(p.y*p.y-.28)+.124*(COLOR.g-.5);
  vec2 u=vec2(abs(p.x)+.071*p.y,p.y);
  float stem=length(vec2(p.x,p.y*.68));
  float notch=sin((u.y+.75)*7.52+u.x)*.073;
  float silhouette=stem-.493+.144*p.y+notch;
  float lobe=length(vec2((u.x-.413)-.47*u.y,(u.y+.052)*.925))-.269;
  float shape=min(silhouette,lobe);
  opacity=(1.-smoothstep(-r,r,shape))*(1.-smoothstep(.72,.998,max(abs(p.x),abs(p.y))));
 }
 vec2 q=SCREEN_UV;
 float flank=smoothstep(.245,.488,abs(q.x-.5));
 float edge=max(1.-smoothstep(.066,.149+.117*flank,q.y),smoothstep(.813-.024*flank,.923-.072*flank,q.y));
 float lens=1.-smoothstep(12.,18.,abs(wp.x-observer.x));
 float water=smoothstep(3.,9.,wp.x)*(1.-smoothstep(24.,38.,wp.x));
 float setting=smoothstep(33.,49.,wp.x);
 vec3 base=mix(vec3(.0055,.005,.011),vec3(.0038,.0096,.016),water);
 float flame=.3+.33*setting+.123*sin(1.34*wp.x-1.17*wp.y+.33*clock)+.073*sin(4.06*wp.x+clock*.22);
 float warmth=leaf*COLOR.r*COLOR.r*(.18+.82*smoothstep(.05,.82,flame))*(.89-.61*water);
 float upper=smoothstep(3.1,6.2,wp.y);
 vec3 tint=mix(vec3(.069,.012,.006),vec3(.171,.044,.009),COLOR.g);
 // Broad shafts pick up the leaf tips. In the spillway use scattered sky light.
 float shaft=smoothstep(-.72,.68,sin(wp.x*2.27-wp.y*.63+.135*clock)+.31*sin(1.53*wp.y-.27*clock));
 float turned=smoothstep(-.8,.76,p.y+.45*p.x);
 vec3 transmission=mix(tint*vec3(1.63,1.23,.95),vec3(.104,.097,.033),water*.65);
 vec3 glint=transmission*warmth*(.686+.406*upper)*(.78+.636*turned+.146*pressure)*(.79+.77*shaft);
 glint+=mix(vec3(.069,.021,.004),vec3(.008,.034,.043),water)*leaf*COLOR.r*turned*shaft;
 ALBEDO=(base+glint+water*leaf*vec3(.001,.007,.009)*COLOR.r)*grade;
 ALPHA=opacity*cover*lens*edge*mix(.872,.778,out_of_focus);
}
