shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,fog_disabled;
uniform bool prior_court=false;
uniform float depth_grade=0.;
uniform float clock;
uniform vec3 observer;
uniform vec3 hero;
uniform vec4 gust;
uniform vec3 grade=vec3(1.);
uniform int band=0;
varying vec4 dye;
varying float soft;
varying float side;
varying float shaft;
mat2 rotation(float a){return mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));}
void vertex(){
 vec4 rnd=INSTANCE_CUSTOM;
 float s=rnd.x*6.2832;
 float r=rnd.w;
 float t=clock*(.74+.41*rnd.z);
 float flow=sin(clock*.395+1.21)+.52*sin(clock*.784);
 vec3 anchor=MODEL_MATRIX[3].xyz;
 float fall_phase=anchor.x*.163+anchor.z*.27+s;
 // Shared wind moves whole flights together. Local eddies give each
 // leaf its own bank, pause, tumble and gliding descent.
 float swell=sin(clock*.81+anchor.x*.31+anchor.z*.18);
 float breeze=.73*sin(.54*clock+.12*anchor.x)+.37*sin(.95*clock+anchor.z);
 float loft,roll,twist,span_x,h,drift,x,down,y,z,alpha,sc,angle;
  if(prior_court){
 float tumble=t*(.95+1.02*rnd.z)+s+.38*sin(1.72*t+fall_phase);
 loft=sin(tumble*.77+s);
 roll=tumble*.947+.687*sin(t*.73+r*3.)+2.81*r;
 twist=cos(roll);
 span_x=band==2?24.:40.;
 h=band==2?12.58:15.83;
 drift=t*(.374+.481*r)+(.493+.443*rnd.z)*loft+.584*cos(t*.497+5.7*r)+.828*breeze;
 x=observer.x+mod(anchor.x+drift-observer.x+span_x*.5,span_x)-span_x*.5;
 down=t*(.51+r*.438)+(.169+.129*rnd.z)*cos(tumble*.82+s)+.146*sin(t*2.16+2.*s);
 y=-1.97+mod(anchor.y+2.-down,h);
 z=anchor.z+.614*cos(t*.928+fall_phase)+.28*swell;
 alpha=1.;
 sc=(.083+.103*rnd.y*rnd.y)*(band==2?1.55:(band==1?1.31:1.));
 angle=.52*t+s+1.121*loft+.443*sin(tumble+3.*r);
  }else{
 // The broad face of each leaf stays visible from the side. Gusts carry it
 // over the stage in a shallow descending arc, with no end-over-end bob.
 float sweep=.87*t+fall_phase;
 loft=sin(sweep)+.22*sin(.62*sweep+2.*s);
 roll=.49*sin(.84*sweep+.13*flow)+.126*sin(sweep*1.73+r)+.18*(r-.5);
 twist=sin(sweep*.62+4.*r);
 span_x=band==2?24.:40.;
 h=band==2?12.58:15.83;
 drift=t*(.76+.61*r)+(.31+.169*rnd.z)*loft+.308*cos(.52*t+4.*r)+.416*breeze;
 x=observer.x+mod(anchor.x+drift-observer.x+span_x*.5,span_x)-span_x*.5;
 down=t*(.29+r*.292)+.072*sin(1.37*sweep)+.047*sin(.61*t+s);
 y=-1.97+mod(anchor.y+2.-down,h);
 z=anchor.z+.082*cos(t*.63+fall_phase);
 alpha=1.;
 sc=(.064+.079*rnd.y*rnd.y)*(band==2?1.56:(band==1?1.22:1.));
 angle=.67+.72*(r-.5)+.62*loft+.124*sin(.84*sweep+3.*r);
  }
 float closeup=smoothstep(4.3,9.08,z);
 vec2 p=VERTEX.xy;
 soft=.027+.021*rnd.z+closeup*(.153+.16*rnd.z);
 float depth_bend=0.;
 float glade_x=x-.5735*y;
 float sun_stripe=exp(-.25*abs(glade_x+6.))+.71*exp(-.325*abs(glade_x-4.))+.61*exp(-.23*abs(glade_x-25.6))+.77*smoothstep(37.,49.,x);
 shaft=clamp(sun_stripe*(.74+.26*sin(glade_x*2.67+clock*.413+z*.417)),.0,1.);
 if(band<=2){
  float pull=exp(-.61*length(vec2(x-gust.x,(y-gust.y)*1.33)))*gust.z;
  x+=pull*gust.w*.91;
  if(prior_court)y+=pull*.57;
  float curl=(p.x*p.x*.226-.116*p.y*p.y+.043*abs(p.x))*(.75+.34*rnd.z);
  float lean=mix(.751,.514,step(.61,r));
  float bank=roll+.176*p.y+.16*swell+.286*pull;
  if(prior_court)bank=roll+.43*p.y+.25*swell+.53*pull;
  float off=p.x*lean+.081*(p.y*p.y-.41);
  depth_bend=off*sin(bank)+curl*cos(bank);
  p.x=off*cos(bank)-curl*sin(bank);
  p.y+=.103*(p.x*p.x-.3)+.048*sin(p.x*3.1416)*p.y;
  p=rotation(angle+pull)*p;
  alpha=smoothstep(-.81,.15,y)*(1.-smoothstep(h-3.21,h-2.15,y));
  if(prior_court){
  alpha*=.774+.215*rnd.x;
  }else{
  alpha*=.73+.194*rnd.x;
  alpha*=smoothstep(.0,.143,span_x*.5-abs(x-observer.x));
  }
  if(band==0)alpha*=.83;
  if(band==2){
   float room=smoothstep(14.,19.9,observer.z);
   alpha*=.69*room*smoothstep(1.72,3.94,distance(vec2(hero.x,hero.y+1.),vec2(x,y)));
   sc*=1.04+.52*rnd.z*rnd.z;
   soft+=.057;
  }
 } else {
  x=observer.x+mod(anchor.x+.7*sin(t*.83+s)+.41*t-observer.x+20.,40.)-20.;
  y=anchor.y+.357*sin(1.2*t+s);
  sc=.014+.047*rnd.z*rnd.z;
  alpha=.13+.78*pow(.5+.5*sin(t*1.311+s),2.);
   shaft*=.443+.557*smoothstep(.17,4.41,y);
  if(band==6){
   // Flecks of light on the near bank. Their spacing follows the shaft
   // between the trees, while their drift follows the same wind as the leaves.
   float phase=t*.69+s;
   x=observer.x+mod(anchor.x+.47*t+.64*breeze+.52*sin(phase)-observer.x+12.,24.)-12.;
   y=anchor.y-.247*cos(phase)+.131*loft;
   float rolloff=smoothstep(14.5,20.1,observer.z);
   alpha=(.09+.24*shaft)*(.19+.81*pow(.5+.5*sin(phase*1.82),2.))*rolloff;
   alpha*=smoothstep(2.41,4.4,distance(vec2(hero.x,hero.y+.84),vec2(x,y)));
   sc=.032+.107*pow(rnd.y,2.6)+.034*closeup;
  }else if(band==4){
   float a=fract(1.32*t+s);
   x=anchor.x+(.071+.127*r)*a*sign(rnd.y-.5);
   y=anchor.y+(.28+.69*rnd.z)*a*(1.-a);
   alpha=.68*sin(a*3.14159);
   sc=.009+.026*r;
  }else if(band==5){
   // The 33 paddles leave the lip every 2pi/(33*0.25) seconds.
   float beat=clock*(.25*33./6.283185);
   float wait=floor(r*3.)+1.;
   float phase=fract((beat+floor(3.*rnd.x)+.11*(rnd.z-.5))/wait);
   float age=phase*wait*.7615982;
   float arc=mix(.33,.917,rnd.y);
   float impulse=1.13+2.25*rnd.x;
   float vx=cos(arc)*impulse+.38*rnd.z;
   float vy=-sin(arc)*impulse+2.15*r;
   float ring=3.034+.247*rnd.z;
   x=anchor.x+.98275*sin(arc)*ring+vx*age;
   y=anchor.y+cos(arc)*ring+vy*age-5.79*age*age;
   z=anchor.z+.185*sin(arc)*ring+1.62*(rnd.z-.38)+age*(rnd.y-.12);
   float speed=vy-11.58*age;
   p.y*=1.+min(2.07,.231*abs(speed));
   p=rotation(atan(-vx,speed))*p;
   sc=.005+.017*pow(r,1.63);
   alpha=smoothstep(.0,.052,age)*(1.-smoothstep(.439,.755,age))*(.27+.569*r);
  }
 }
 side=twist;
 dye=vec4(rnd.y,r,alpha,rnd.z);
 vec3 center=vec3(x,y,z);
 vec3 pos=center+vec3(p*sc,sc*depth_bend);
 VERTEX=pos-anchor;
}
float leaf_lobe(vec2 p, vec2 endpt, float width) {
 float q=clamp(dot(p,endpt)/dot(endpt,endpt),.0,1.);
 float w=width*pow(max(.0,sin(3.141593*q)),.74)*(1.13-.43*q);
 float serration=.017*sin(34.*q+1.4*p.x)*smoothstep(.16,.54,q);
 return length(p-q*endpt)-w+serration;
}
float ribline(vec2 p, vec2 endpt){
 float q=clamp(dot(p,endpt)/dot(endpt,endpt),.0,1.);
 return length(p-q*endpt);
}
void fragment(){
 vec2 u=UV*2.-1.;
 float d=length(u);
 if(band>=3){
  float f=max(0.,1.-smoothstep(.012,1.,d));
  if(band==6){
   float fringe=smoothstep(.045,.36,abs(SCREEN_UV.y-.5))+.34*smoothstep(.18,.45,abs(SCREEN_UV.x-.5));
   float focus=(1.-smoothstep(.13,.87,d))*.456+f*f*.79;
   ALBEDO=mix(vec3(1.12,.563,.204),vec3(.18,.465,.59),step(.74,dye.w))*grade;
   ALPHA=focus*dye.z*clamp(fringe,.11,1.);
  }else if(band==3){
   vec3 sunlit=mix(vec3(.614,.573,.492),vec3(2.317,1.677,.804),shaft);
   ALBEDO=mix(sunlit,vec3(.394,.912,1.19),.56*step(.83,dye.w))*grade;
   ALPHA=f*f*dye.z*(.527+1.21*shaft);
  }else{
   ALBEDO=mix(vec3(.68,.991,1.233),vec3(1.281,1.94,2.08),dye.x)*grade;
   ALPHA=f*dye.z*(band==5?.68:.82);
  }
 }else{
  // Five-lobed maple, a folded narrow hornbeam, and the petiole.
  u.x-=.113*(u.y*u.y-.38);
  vec2 p=u-vec2(.0,.392);
  vec2 tip=vec2(-.06,-1.302);
  float blade;
  float nerve=ribline(p,tip);
  if(dye.y<.61){
   vec2 wing=vec2(.747,-.992);
   vec2 outer=vec2(.875,-.366);
   vec2 f=vec2(abs(p.x),p.y+.13*p.x);
   blade=min(leaf_lobe(p,tip,.339),min(leaf_lobe(f,wing,.312),leaf_lobe(f,outer,.237)));
   blade=min(blade,leaf_lobe(f,vec2(.571,.158),.152));
   nerve=min(nerve,min(ribline(f,wing),ribline(f,outer)));
  }else{
   p.y-=.27;
   tip.y=-1.603;
   blade=leaf_lobe(p,tip,.789);
   nerve=min(ribline(p,tip),.186*abs(fract((p.y+.67*abs(p.x))*3.41)-.5));
  }
  float stem=ribline(u,vec2(.116,.893))-.032;
  float edge=min(blade,stem);
  float aa=max(.68*fwidth(edge),soft);
  float mask=(1.-smoothstep(-aa,aa,edge))*(1.-smoothstep(.794,1.011,max(abs(u.x),abs(u.y))));
  float vein=(1.-smoothstep(.008,.041+aa,nerve))*(1.-soft*2.);
  float back=smoothstep(-.31,.32,side+.153*u.y);
  vec3 fig=mix(vec3(.077,.038,.015),vec3(.429,.083,.021),smoothstep(.11,.81,dye.w));
  fig=mix(fig,vec3(.589,.257,.052),smoothstep(.59,.88,dye.y));
  fig=mix(fig,vec3(.311,.092,.021),step(.909,dye.x)*.636);
  fig*=mix(.68,1.03,back)*(.821+.23*smoothstep(-.09,.33,u.x)+.11*vein);
  fig+=vec3(.106,.047,.014)*smoothstep(-.116,.012,edge)*(.29+.62*shaft);
  if(prior_court){
  fig*=.843+.964*shaft;
  }else{
  fig*=.739+.524*shaft;
  }
  if(band==0)fig=mix(fig,vec3(.073,.061,.051),.24);
  if(band==2)fig=mix(fig,vec3(.064,.032,.015),.35);
  ALBEDO=fig*grade;
  ALPHA=dye.z*mask;
 }
}
