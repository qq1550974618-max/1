shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled,blend_add,depth_draw_never;
uniform sampler2D weave:filter_linear_mipmap,repeat_enable;
uniform sampler2D rose : source_color,filter_linear_mipmap,repeat_disable;
uniform float time;
uniform vec3 tone:source_color;
uniform float power=1.;
uniform float seed=1.;
uniform float lean=.27;
uniform int kind=0;
varying vec3 w;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float softdot(vec2 d,float gain){return exp(-gain*dot(d,d));}
void fragment(){
 vec2 p=(UV-.5)*2.;
 float t=time;
 float y=UV.y;
 vec2 x=w.xy;
 vec3 rgb=tone;
 float value=0.;
 vec3 a=texture(weave,x*vec2(.061,.212)+vec2(.009*t,-.006*t)).rgb;
 if(kind==0||kind==5||kind==6){
  vec2 bcoord=vec2(.034*x.x+.003*t,.058*x.y-.00075*t);
  float air=.35+.48*texture(weave,bcoord).r+.23*a.g;
  // Integrate the actual glazing along a short path into the space. No
  // isolated animated cones. The floor samples the same aperture.
  if(kind==0){
   vec2 ap=vec2(.68,3.46);
   vec2 d=vec2((x.x-.297*x.y+.99)*.72,(3.89-x.y)*.448);
   vec3 source=vec3(.0);
   for(int i=0;i<5;i++){
    float h=float(i)*.25;
    vec2 local=ap+(d+vec2(.46,-2.81)*(h-.5))*(.957+.259*h);
    vec2 uv=(local+vec2(14.5,3.85))/vec2(62.,18.6);
    source+=textureLod(rose,uv,3.6+.52*h).rgb*.2;
   }
   float rosette=dot(source,vec3(.12,.42,.46));
   float ellipse=length(d*vec2(.315,.231));
   float port=x.x-.281*x.y+.879;
   float edge=textureLod(rose,(vec2(.68+port,3.3)+vec2(14.5,3.85))/vec2(62.,18.6),4.1).b;
   float detail=smoothstep(.21,.84,edge);
   value=(.149+rosette*.82+.3*detail)*exp(-1.136*ellipse*ellipse)*air;
   value+=.12*air*exp(-2.4*port*port);
   value*=smoothstep(-.94,1.,x.y)*(1.-smoothstep(6.81,10.38,x.y));
   rgb*=.86+.33*source;
  }else if(kind==5){
   float u=x.x-.69*x.y-10.53;
   float behind=exp(-.176*(u-.46)*(u-.46));
   float leak=smoothstep(-1.92,-.74,u)*(1.-smoothstep(.18,1.05,u));
   value=(.30*behind+.561*leak)*air*exp(-.041*(x.y-4.1)*(x.y-4.1));
   rgb=mix(rgb,vec3(.23,.42,.54),smoothstep(4.4,8.6,x.y)*.29);
  }else{
   float u=x.x+.34*x.y-29.87;
   float roof=texture(weave,vec2(.121*u+.0021*t, .028*x.y+.061)).r;
   float leaf=texture(weave,vec2(.244*u-.0043*t,.023*x.y+.198)).g;
   float aperture=smoothstep(.22,.781,.56*roof+.44*leaf);
   value=exp(-.069*u*u)*(.27+aperture*.8)*air;
   value*=smoothstep(-.77,2.,x.y)*(1.-smoothstep(5.5,9.8,x.y));
  }
  value*=smoothstep(.0,.173,y)*(1.-smoothstep(.76,1.,y))*(1.-smoothstep(.72,.975,abs(p.x)));
 }else if(kind==1){
  // Wind-drawn patches of cool air, away from the fighter's edge.
  vec2 c=vec2(x.x*.032+time*.008+seed,x.y*.29+.05*a.g);
  float f=texture(weave,c).r;
  float b=texture(weave,c*vec2(1.69,2.33)-vec2(time*.017,0.)+f*.155).r;
  float q=smoothstep(.24,.81,f*.52+b*.51);
  value=q*q*2.46*exp(-3.2*p.y*p.y)*(1.-smoothstep(.68,1.,abs(p.x)));
  value*=1.-smoothstep(.68,1.,abs(p.y));
 }else if(kind==2){
  float v=.956+.018*sin(t*2.7+seed)+.024*a.r;
  float r=length(p);
  float h=pow(max(0.,1.-r),4.);
  value=v*(h*.83+.31*softdot(p,6.)+1.77*softdot(p,89.)+2.73*softdot(p*vec2(1.,.56),711.));
  float ghost=(.95+.05*cos(t+seed))*softdot(p*vec2(1.,16.),4.7);
  value+=.035*ghost;
  value*=1.-smoothstep(.74,1.,r);
  rgb+=vec3(.13,.21,.18)*smoothstep(.89,1.,1.-r);
 }else if(kind==3){
  float r=length(p);
  float bloom=exp(-4.31*dot(p,p));
  value=bloom*(1.-smoothstep(.72,1.,r))*(.81+.23*a.r);
 }else{
  // Water leaking through fine cracks and falling through the air.
  vec2 q=vec2(p.x*1.51,p.y*.21-t*.94);
  vec3 drops=texture(weave,q).rgb;
  float flow=texture(weave,q*vec2(.43,.75)+a.r*.06).r;
  value=smoothstep(.43,.792,mix(drops.g,flow,.4))*smoothstep(.0,.19,y)*(1.-smoothstep(.69,1.,y));
  value*=exp(-5.*p.x*p.x);
 }
 if(kind==0||kind==1){
   vec3 view_line=w-CAMERA_POSITION_WORLD;
   float horizon=(-13.951-CAMERA_POSITION_WORLD.z)/min(view_line.z,-.001);
   vec2 projected=CAMERA_POSITION_WORLD.xy+view_line.xy*horizon;
   float r=length(projected-vec2(49.,5.526));
   value*=mix(.145,1.,smoothstep(2.72,4.71,r));
 }
 ALBEDO=rgb*value*power;
 ALPHA=1.;
}
