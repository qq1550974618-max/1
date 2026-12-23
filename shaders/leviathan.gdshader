shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_always, fog_disabled;
uniform float bank;
uniform float ground;
uniform float tick;
uniform float opacity;
varying vec3 point;
varying vec3 position_in_view;
float gate(float t,float a,float b,float c,float d){
 return smoothstep(a,b,t)*(1.-smoothstep(c,d,t));
}
void vertex(){
 float s=VERTEX.x;
 float clock=tick*.097;
 float u=UV.x;
 float lift=VERTEX.y;
 if(UV2.x>.5&&UV2.x<1.5){
  float sweep=(.581+.472*sin(clock*.633-.7*UV2.y))*(1.-.33*gate(tick,209.,233.,259.,279.));
  lift-=sweep*u;
 }
 if(UV2.x>1.5&&UV2.x<2.5){lift+=.204*sin(clock-3.*u)*u;}
 float bend=gate(tick,186.,228.,285.,306.);
 float dive=smoothstep(258.,295.,tick);
 float radius=.356+.23*bend-.196*dive;
 float phi=s*radius;
 float dx=-sin(phi)/radius*3.26;
 float dy=-(1.-cos(phi))/radius*3.26;
 dy+=.177*s*s*sin(clock-s*6.8)+(.512*s*s+.036)*sin(clock-s*5.2)+.798*gate(tick,246.,284.,295.,324.)*s*s;
 float h=bank+.21*s*sin(s*5.-.044*tick);
 float A=cos(h)*lift-sin(h)*VERTEX.z;
 float B=sin(h)*lift+cos(h)*VERTEX.z;
 VERTEX=vec3(dx-sin(phi)*A,dy+cos(phi)*A,.387*s*sin(s*5.421-clock*.48)+B);
 point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 position_in_view=(MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz;
}
float dots(vec2 p){
 p=fract(p*vec2(.1031,.1030));
 p+=dot(p,p.yx+33.33);
 return fract((p.x+p.y)*p.x);
}
float line(float d,float w){
 float width=max(.0001,fwidth(d)*.83);
 return 1.-smoothstep(max(.0,w-width),w+width,abs(d));
}
void fragment(){
 if(point.y<ground+.003)discard;
 vec3 normal=normalize(cross(dFdx(position_in_view),dFdy(position_in_view)));
 float fresnel=pow(1.-min(1.,abs(dot(normal,VIEW))),2.32);
 float s=UV.x;
 float ang=UV.y;
 float a=acos(clamp(cos(ang),-.99999,.99999));
 float t=tick*.031;
 vec3 light=vec3(.29,1.06,1.42);
 vec3 crest=vec3(.71,1.23,1.51);
 vec3 gilded=vec3(1.31,.836,.32);
 vec3 body=vec3(.015,.061,.24);
 float opacity_at=gate(tick,121.,151.,298.,322.)*opacity;
 float sparkle=0.;
 if(UV2.x<.5){
  float flank=smoothstep(.28,1.86,a);
  float breath=sin(s*11.-t*1.23+.67*sin(a*3.+t-.1));
  float mouth=1.749+.215*(s-.007)/.279+.221*sin((s-.007)*3.14159/.279);
  float ventral=mix(mouth,2.09+.15*cos(7.*s),smoothstep(.207,.363,s));
  float belly=smoothstep(ventral-.014,ventral+.036,a);
  float scale=1.-smoothstep(.71,.985,s);
  float back=1.-smoothstep(0.,1.66,a);
  body=mix(vec3(.013,.085,.333),vec3(.005,.017,.114),flank)*(.92+.18*breath);
  body+=back*vec3(.014,.191,.372);
  body+=vec3(.007,.041,.082)*(.5+.5*cos(4.*a-6.*s-t));
  body=mix(body,mix(vec3(.048,.37,.593),vec3(.456,.969,1.14),smoothstep(1.65,3.07,a)),belly);
  // Flexible rorqual throat pleats converge below the jaw.
  float pleats=(a-.214*s+sin(8.*s)*.051)*36.;
  float f=gate(s,.083,.148,.455,.673)*belly;
  body*=1.-.27*f*pow(.5+.5*cos(pleats),4.);
  body+=.262*f*mix(light,gilded,.46)*pow(.5+.5*sin(pleats),6.);
  float mouthMask=1.-smoothstep(.21,.276,s);
  body=mix(body,vec3(.009,.032,.091),mouthMask*.91*line(a-mouth,.034));
  body+=mouthMask*line(a-mouth-.087,.013)*.407*crest;
  // Veins of refracted sky over the shoulder follow the skin UVs.
  for(int i=0;i<4;i++){
   float c=float(i);
   float v=clamp((s-.029-c*.082)/(.774-c*.059),0.,1.);
   float groove=.727+c*.156+.125*sin(6.*v+c)-.681*v;
   float ridge=line(a-groove,.009+.011*(1.-v))*sin(3.14159*v);
   body+=(i==1?gilded*.954:light*1.066)*ridge;
  }
  float wake=pow(max(.0,.5+.5*sin(s*21.-1.75*t+sin(a*7.+t)*.781+3.6*a)),9.);
  body+=light*(.135*wake+.054*breath+.079)*scale*(1.-belly);
  vec2 id=vec2(s*44.,a*8.);
  float random=dots(floor(id));
  vec2 point_uv=fract(id)-vec2(.34+.29*sin(random*32.),.47+.32*cos(random*52.));
  sparkle=(1.-smoothstep(.026,.123,length(point_uv)))*step(.68,random)*scale*(1.-belly)*(.61+.39*sin(6.*t+random*44.));
  // Recessed eye, gold limbal ring, bright iris and one small catchlight.
  vec2 e=vec2((s-.178)*5.14,(a-1.686)*.683);
  e.y-=e.x*.106;
  float dist=length(e*vec2(.77,1.22));
  body+=.53*gilded*exp(-dist*14.);
  body=mix(body,vec3(.003,.027,.061),1.-smoothstep(.056,.089,dist));
  body+=gilded*1.83*line(dist-.057,.016);
  body+=vec3(1.73,.974,.29)*(1.-smoothstep(.009,.037,dist));
  body+=crest*(1.-smoothstep(.012,.026,length(e-vec2(-.021,-.012))));
 }else{
  float wing=1.-abs(ang);
  float fade=smoothstep(.14,.964,s);
  body=mix(vec3(.006,.092,.257),vec3(.082,.596,.837),wing);
  body*=.73+.34*fade;
  body+=light*(line(ang+.933,.026)+.27*line(ang+.37+.193*s,.043));
  body+=gilded*line(ang-.836,.023)*.827;
  body+=vec3(.149,.223,.288)*pow(max(.0,.5+.5*cos(ang*17.+4.*s)),9.)*wing;
  if(UV2.x>2.5){body=mix(body,vec3(.021,.247,.454),.64);}
 }
 float glancing=smoothstep(.0,.571,point.y-ground);
 body+=crest*(.584*fresnel+1.06*sparkle+.21*(1.-glancing));
 ALBEDO=body;
 ALPHA=clamp(opacity_at*(.966+.092*fresnel+.07*sparkle)*(.68+.32*glancing),.0,1.);
}
