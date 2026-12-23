shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;
uniform sampler2D painting:source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D noise_tex:filter_linear_mipmap,repeat_enable;
uniform int kind=0;
uniform float clock=0.;
uniform float drift=.0;
uniform vec3 grade=vec3(1.);
uniform vec3 gust_pos;
uniform vec3 hero;
uniform float light=1.;
uniform float blur=0.;
uniform float mist=.0;
uniform float alpha_scale=1.;
uniform bool flip=false;
uniform vec2 crop=vec2(0.,1.);
uniform float tilt=0.;
uniform float repeat_width=1.;
varying vec3 wp;
varying float phase;
void vertex(){
 VERTEX.y+=VERTEX.x*tilt;
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 phase=wp.x*.59+wp.z*.38;
 float influence=exp(-abs(wp.x-gust_pos.x)*.53)*gust_pos.z;
 float bend=(drift+influence*.057)*pow(1.-UV.y,1.7);
 if (kind==1||kind==3) {
  VERTEX.xy+=vec2(.91,.34)*bend*(.41*sin(clock*1.63+phase)+.21*cos(clock*2.51+wp.x*1.93)+.84*sin(clock*.7+phase*.52));
 }
}
float no(vec2 p){return texture(noise_tex,p).r;}
float win(float u,float a,float b){return smoothstep(a-.007,a+.007,u)*(1.-smoothstep(b-.011,b+.011,u));}
float fall(vec2 p,float x,float radius,float top,float bottom,float shift){
 float t=clamp((p.y-top)/(bottom-top),.0,1.);
 float k=1.-smoothstep(.64,1.,abs(p.x-x-shift*(t*(2.-t)))/(radius*(.61+t*.58)));
 return k*win(p.y,top,bottom);
}
void fragment(){
 vec2 p=UV;
 if(flip)p.x=1.-p.x;
 p.x=mix(crop.x,crop.y,p.x);
 float sun=sin(clock*.92+wp.x*1.07+.77*wp.y);
 float foam=.0;
 if(kind==0){
  float cloth=smoothstep(.281,.728,p.y)*win(p.x,.664,.797);
  p.x+=.012*sin(19.*p.y-clock*2.66)*cloth;
  p.y+=.004*cos(27.*p.y-clock*1.96)*cloth;
  foam=fall(p,.903,.028,.662,.92,.0);
 }
 if(kind==2){
  foam=fall(p,.613,.017,.349,.626,.027)+fall(p,.257,.021,.638,.816,-.007)+fall(p,.354,.024,.608,.81,-.014)+fall(p,.48,.013,.73,.815,-.009)+fall(p,.546,.016,.53,.733,.009)+fall(p,.599,.011,.533,.632,.006)+fall(p,.669,.029,.626,.807,.004)+fall(p,.709,.011,.566,.719,.012)+fall(p,.733,.014,.636,.808,.014);
  p.y+=.0045*sin(clock*5.94+wp.x*3.2+wp.y*17.7)*foam;
  p.x+=.0012*sin(clock*7.13+wp.x*4.5+wp.y*9.8)*foam;
  p.y+=.0018*sin(691.*p.y+clock*4.75+8.7*wp.x)*win(p.y,.798,.847);
 }
 if(kind==4)p.x=1.-abs(1.-mod(p.x*repeat_width,2.));
 vec4 o=texture(painting,p,blur);
 if(o.a<.008)discard;
 vec3 col=o.rgb;
 if(kind==4){
  float f=sin(23.*p.x+3.7*wp.y)*sin(wp.y*31.);
  col*=mix(vec3(.474,.68,.71),vec3(.113,.23,.31),smoothstep(.0,.57,p.y));
  col+=vec3(.024,.051,.056)*(.54+.39*f)*smoothstep(.38,.98,p.y);
  col*=1.-.62*smoothstep(.12,.93,p.y);
 }else{
  float n=no(wp.xy*vec2(.056,.092)+.007*clock);
  float flicker=no(wp.xy*.229+.031*vec2(cos(phase+clock*1.32),sin(wp.y*.26+clock*1.54)));
  float shadow=smoothstep(.254,.619,n*.58+.42*flicker+.053*sun);
  col*=mix(vec3(.193,.339,.479),vec3(1.366,1.176,.90),shadow);
  if(kind==1||kind==3){
   float height=smoothstep(.06,4.33,wp.y);
   col*=mix(vec3(.114,.212,.365),vec3(1.),height);
   col=mix(col,vec3(.005,.025,.053),.28*(1.-height));
  }
  if(kind==0||kind==2)col*=mix(vec3(.302,.51,.685),vec3(1.),smoothstep(1.,5.86,wp.y));
  col+=vec3(.006,.013,.027)*(1.-shadow);
  if(kind==1 || kind==3){
   col+=vec3(.08,.096,.019)*(.51+.49*sun)*smoothstep(.485,.74,flicker)*shadow;
  }
  if (foam>.001){
   float r=no(p*vec2(18.1,5.46)-vec2(0.,clock*1.81));
   col=mix(col,vec3(.164,.61,.721),.19*foam);
   col+=vec3(.67,1.04,1.13)*foam*(.51+.49*sin(wp.x*43.41))*smoothstep(.341,.738,r)*.85;
  }
 }
 col=mix(col*light,vec3(.32,.609,.767),mist);
 float reveal=1.;
 if(wp.z>.2&&kind!=4){
  float near=length((wp.xy-hero.xy-vec2(.0,1.06))*vec2(.85,.56));
  reveal=.038+.962*smoothstep(1.56,4.02,near);
  if(kind==1)reveal*=1.-smoothstep(.435,.57,p.y);
  reveal*=.99*smoothstep(.26,3.3,CAMERA_POSITION_WORLD.z-wp.z);
 }
 ALBEDO=col*grade;
 ALPHA=clamp(o.a*alpha_scale*reveal,.0,1.);
}
