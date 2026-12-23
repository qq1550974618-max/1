shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,fog_disabled,blend_add;
uniform float depth_grade=0.;
#include "res://shaders/shade_tree.gdshaderinc"
varying vec3 wp;
uniform int kind=0;
uniform bool local_spray=false;
uniform vec3 power=vec3(1.);
uniform float strength=1.;
uniform float bias=0.;
uniform vec4 wind_pulse=vec4(0.);
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float dust(vec2 uv){return texture(weather_map,uv).r;}
void fragment(){
 vec3 color=power;
 float a=.0;
 vec2 q=2.*UV-1.;
 float t=dusk_time*.861;
 if(kind==1){
   float radius=length(q);
   float fade=1.-smoothstep(.09,.93,radius);
   float f=exp(-radius*5.4);
   float streak=exp(-abs(q.y)*54.-abs(q.x)*4.92);
   a=fade*(f+.156*streak+.118*exp(-radius*2.3))*(.947+.035*sin(9.02*dusk_time+bias)+.043*cos(13.7*t+3.8*bias));
 }else if(kind==5){
   // Low gas lamps in the bridge painting, breathing independently of the torches.
   vec2 uv=vec2(q.x+.018*sin(t*6.8+bias),q.y);
   float r=length(uv);
   float wind=.56+.72*dust(wp.xy*.19+vec2(t*.053,.0));
   float heart=exp(-r*11.5)+.238*exp(-r*3.83);
   a=heart*(1.-smoothstep(.48,.96,r))*wind*(.936+.087*sin(bias+6.15*t)+.054*sin(9.12*t-3.2*bias));
   color*=glaze;
 }else if(kind==6){
   // A hot bed inside the basket. Four staggered tongues carry a coherent
   // current upwards; tiny cinders detach from that same column of air.
   float clock=t+2.31*bias;
   float height=1.-UV.y;
   float y=(height-.141)*1.396;
   vec2 stream=vec2(q.x*.61+bias*.12,height*.52-t*.84);
   float w=dust(stream*1.14+vec2(t*.047,.0));
   float flutter=dust(stream*2.63+w*.35+vec2(.0,.35*t));
   float fine=dust(vec2(wp.x*.67,wp.y*1.35-t*1.83)+.29*flutter);
   float gust=wind_pulse.z*wind_pulse.w*exp(-.178*abs(wp.x-wind_pulse.x)*abs(wp.x-wind_pulse.x));
   float lean=.13*sin(t*2.7+bias)+.089*sin(t*4.98+bias*.81)+.34*gust;
   float path=q.x-(lean*y+.145*sin(7.2*y-t*5.1+bias)*y+.27*(w-.5)*y)*y;
   path+=(flutter-.5)*(.077+.123*y);
   float split=dust(vec2(q.x*2.38+2.6*bias,3.4*height-2.05*clock)+vec2(.733*w,.527*flutter));
   path+=.151*(split-.5)*(.52+y)+(.063*sin(y*11.12-6.117*clock+flutter*3.67)+.07*(w-.5))*y;
   float flame=.0;
   for(int i=0;i<4;i++){
     float f=float(i);
     float seed=clock+f*1.827;
     float sway=sin(seed*2.37-y*6.3)*.037+sin(seed*4.36-13.4*y)*.034;
     float x=path-(f-1.5)*(.184-.081*y)+sway*y*1.39;
     float length0=(.854-.193*abs(f-1.5))+.117*sin(seed*4.01)+.074*sin(6.17*seed-y*2.18);
     float lift=clamp(y/length0,.0,1.);
     float width=(.035+.118*(1.-lift))*(.84+.33*sin(8.63*seed-y*13.7));
     float core=abs(x)/width+pow(lift,1.23)*1.37+(w-.5)*.91+(flutter-.5)*.68+(fine-.5)*.63+(split-.5)*.72;
     float part=(1.-smoothstep(.52,1.625,core))*(1.-smoothstep(length0-.126,length0+.135,y));
     flame=max(flame,part);
   }
   float base=smoothstep(-.091,.042,y);
   flame*=base;
   float coals=exp(-q.x*q.x*7.61-95.*pow(abs(y-.091),2.))*(.59+.32*flutter);
   float heat=clamp(flame*(.632+.289*split+.16*flutter)+.419*coals-.231*y,.0,1.);
   flame*=.72+.37*split;
   vec3 ash=vec3(.867,.054,.011);
   vec3 ember=mix(ash,vec3(1.28,.253,.032),smoothstep(.084,.561,heat));
   color=mix(ember,vec3(1.92,1.02,.301),smoothstep(.52,1.,heat)*(.94-.48*y));
   color+=vec3(.85,.767,.419)*smoothstep(.821,.997,heat)*(1.-smoothstep(.042,.251,y));
   a=flame+.272*coals;
   for(int i=0;i<8;i++){
     float k=float(i);
     float v=fract(t*(.686+.09*k)+17.2*sin(2.34*k+.9*bias));
     float x=.32*sin(4.73*k+bias)+v*(.235*sin(5.17*v+2.13*k+t*2.)+.11+lean*.84);
     float mote=length((vec2(q.x,y)-vec2(x,.083+.981*v))*vec2(1.,.57));
     float ash1=(1.-smoothstep(.003,.015,mote))*sin(3.14159*v)*.86;
     a+=ash1;
     color+=ash1*vec3(.469,.445,.121);
   }
   a*=smoothstep(.0,.067,height)*(1.-smoothstep(.85,.991,height))*(1.-smoothstep(.76,.98,abs(q.x)));
 }else if(kind==4){
   float up=q.y*.5+.5;
   float flames=1.-up;
   float t1=dust(wp.xy*vec2(1.976,.831)-vec2(.07,t*.918));
   float t2=dust(wp.xy*vec2(3.6,1.81)-vec2(-.13,t*1.017)+t1*.57);
   float twist=q.x-flames*flames*.209+.19*sin(3.64*wp.y+5.*t)*flames+.381*(t1-.46);
   float k=abs(twist)*2.171+flames*.892-.454*t2-.32*t1;
   float tongue=(1.-smoothstep(.092,.419,k))*smoothstep(.024,.356,up)*(1.-smoothstep(.711,.92,up));
   color=power*mix(vec3(1.62,.464,.106),vec3(1.687,1.633,1.267),smoothstep(.28,.704,up));
   a=tongue*t2*1.671;
 }else if(kind==2){
   vec2 st=wp.xy*vec2(.083,.231)+vec2(-.014,.003)*dusk_time+wp.z*.441;
   float sw=dust(st)*.68+.32*dust(st*2.2+t*.008);
   // Break up the spray in strips following the downhill flow.
   float eddy=dust(st*vec2(1.68,4.11)+vec2(-.036*t,.063*sw-.01*t));
   sw*=.38+1.16*smoothstep(.17,.86,eddy);
   float wind=sin(wp.x*1.07+wp.y*.356+wp.z+dusk_time*.41);
   float h=exp(-pow(abs(q.y+.142*wind+.122*(sw-.43))*1.84,2.));
   a=sw*h*(1.-smoothstep(.454,1.,abs(q.y)))*rain_mist;
   // Keep the cross-stage mist continuous. Spray billboards need a
   // lateral falloff as well as the vertical one or their edges show.
   if(local_spray){
     float width=.68+.23*eddy;
     float end=smoothstep(.33,.98,abs(q.x));
     float rad=length(vec2((q.x+.079*wind)/width,q.y+.087*(eddy-.5)));
     float cloud=(1.-smoothstep(.12,1.12,rad))*(1.-end);
     a*=cloud*(.43+.221*eddy)*mix(1.,.91,depth_grade);
   }
   float stream=estuary(wp.x);
   a*=1.-.68*stream*smoothstep(1.57,4.98,wp.y);
  if(!local_spray)a*=.54+.48*smoothstep(2.2,8.65,-wp.z);
   a*=.88+.286*stream*(1.-smoothstep(.1,1.8,wp.y));
   color=mix(power,power*sun_fire(wp.x),.31*hearth(wp.x));
 }else if(kind==3){
   a=exp(-dot(q,q)*4.)*(1.-smoothstep(.551,1.,length(q)));
 }else{
   // Depth sliced single scattering. Occlusion is integrated toward the
   // camera, not pasted at a fixed screen interval.
   vec3 p=wp;
   vec2 sun_uv=p.xz-p.y*SOL.xz/SOL.y;
   float water=estuary(p.x);
   float west=hearth(p.x);
   float depth=smoothstep(-.8,8.3,-p.z);
   float crown=canopy(p);
   float haze=.0;
   for(int i=0;i<5;i++){
     vec3 w=mix(p,CAMERA_POSITION_WORLD,.023*float(i));
     vec3 sc=sun_co(w);
     haze+=ash_block(sc.xy,sc.z-.217);
   }
   float branch=dust(sun_uv*vec2(.37,.096)+t*vec2(-.014,.008));
   float veins=dust(sun_uv*vec2(1.216,.138)+vec2(.05*branch,.026*t));
   float sway=dust(vec2(.063*p.x+.0051*t,.128*p.y+.033*p.z-.01*t));
   float texture_beam=.203+.89*smoothstep(.29,.71,.56*branch+.44*veins);
   float surround=(1.-smoothstep(.709,.998,abs(q.x)))*(1.-smoothstep(.525,.987,abs(q.y)));
   float clear_ray=(.096+.192*haze)*overshot(p)*(.521+.72*thin_cloud(p));
   float dappled=clear_ray*texture_beam*crown*(.311+1.527*sway);
   float height=1.-smoothstep(3.1,11.,p.y);
   // Higher branches form one warm slit on the west edge of the blue pool.
   // Five slices share the same shafts and shadows, but each aperture has
  // its own source and cut-off. The air nearest the playable lane stays clear.
  float cut=sun_uv.x+(.42-branch)*.287;
  float gate=glade(p.x,-19.,6.24,3.77);
  float shelf=glade(p.x,4.63,22.13,4.2);
  float race=glade(p.x,20.8,37.83,3.17);
  float body=glade(p.x,36.81,73.21,4.8);
  float low=1.-smoothstep(.21,3.46,p.y);
  float blade=smoothstep(.243,.751,.64*branch+.36*veins);
  float broken=.36+.47*blade+.31*pow(blade,3.);
  float sun_shade=clear_ray*broken*(.37+.91*sway);
  float crown_gap=.91*glade(cut,-8.44,-5.35,1.28)+.274*glade(cut,-5.56,-3.82,1.24);
  float entry=glade(cut,2.61,5.02,1.63);
  float glen=gate*(.39*dappled+sun_shade*(crown_gap+entry*.692)*(.73+.691*depth));
  // Diffuse sky above the ravine. A thin moving current stays under the arch.
  float low_mist=exp(-.60*abs(p.y-1.31+.71*sway))*(.47+.79*sway);
  float gorge=shelf*(.73*low_mist+.142*sun_shade+.183*dappled*(1.-low))*(.25+.75*depth);
  // Steep, oblique light comes from beyond the chute, not through its deck.
  float fork=glade(cut,24.87,26.978,1.25)+.52*glade(cut,26.81,28.42,.73);
  float eaves=glade(sun_uv.x,27.84,37.75,1.19)*glade(p.z,-9.18,-1.76,2.03);
  float crest=1.-smoothstep(2.65,6.18,p.y);
  float wheel_bay=race*(.38*dappled+1.75*fork*sun_shade)*(.46+.41*depth)*(.86-.59*eaves);
  wheel_bay+=race*(.19+.27*sway)*crest*depth*smoothstep(1.35,6.41,-p.z);
  vec2 ray=(p.xy-CAMERA_POSITION_WORLD.xy)/(CAMERA_POSITION_WORLD.z-p.z)-vec2(.236-CAMERA_POSITION_WORLD.x*.00364,.085);
  float fringe=dust(vec2((ray.x*.851-.57*ray.y)*11.13+.006*t,.128*p.z-.007*t));
  float fire=exp(-5.15*length(ray))*(.185+.89*fringe)*(.21+.124*haze);
  float backlit=body*(.376*dappled+fire*.54+.086*low_mist*depth)*(.31+.64*depth);
  float air=(.012+glen+gorge+wheel_bay+backlit)*(.296+.721*depth);
  float waterline=smoothstep(1.29,6.14,-p.z);
  float blue_air=smoothstep(4.17,13.14,-p.z)*(1.-west);
  vec3 opening=mix(vec3(.271,.363,.494),vec3(1.095,.678,.386),smoothstep(.02,.89,crown_gap+entry*.74));
  vec3 river=mix(vec3(.103,.266,.331),vec3(.316,.626,.708),smoothstep(.18,.76,sway)*.78+blade*.19);
  vec3 mill=mix(vec3(.254,.341,.427),vec3(1.16,.731,.376),smoothstep(.03,.78,fork)*(.61+.36*(1.-crest)));
  vec3 dusk=mix(vec3(.418,.202,.169),vec3(1.24,.594,.258),.62*blade+.33*sway);
  color=mix(opening,river,smoothstep(2.44,10.6,p.x));
  color=mix(color,mill,smoothstep(19.4,26.,p.x));
  color=mix(color,dusk,smoothstep(34.,43.1,p.x));
  color=mix(color,vec3(.175,.349,.48),blue_air*.37*(1.-crown_gap));
  color*=glaze*power*(1.+.086*vigil*west);
  a=surround*rain_mist*air*mix(.916,1.08,depth_grade)*(1.-.35*low*(1.-waterline));
 }
 ALBEDO=color;
 ALPHA=clamp(strength*a,.0,1.);
}
