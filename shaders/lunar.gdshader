shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled,blend_mix,depth_draw_never;
uniform sampler2D field:repeat_enable,filter_linear_mipmap;
uniform float eclipse=0.;
uniform float clock_veil=0.;
uniform float time;
uniform float rite=0.;
uniform float reverse=0.;
uniform float strength=1.;
uniform bool hand=false;
uniform vec3 chime=vec3(.0);
float cut(float d){return 1.-smoothstep(.0003,.0036,d);}
float handmask(vec2 p,float a,float len){
 vec2 n=vec2(cos(a),-sin(a));
 float k=dot(p,n),s=dot(p,n.yx*vec2(-1.,1.)),x=abs(s);
 float rod=cut(max(x-.007,abs(k-len*.293)-len*.462));
 float counter=length(vec2(k+.156*len,x));
 float collet=cut(abs(counter-.034)-.0045);
 float eye=cut(counter-.014);
 float spine=cut(max(abs(k-len*.362)-.217*len,abs(x-.0155-.005*sin(17.*k))-.002));
 float arrow=abs(k-.794*len)+x*2.14-.178*len;
 float lancet=cut(abs(arrow)*.5-.004);
 float fleuron=length(vec2(k-len*.575,x-.028));
 float bud=cut(abs(fleuron-.026)-.0034);
 float spike=cut(max(abs(k-.845*len)-len*.151,x-.31*abs(k-len)));
 float jewel=cut(length(vec2(k-.801*len,x))-.025);
 float inner=cut(abs(k-.625*len)+x*1.2-.031);
 float tip=cut(abs(x*.36+abs(k-.71*len)*.3-.028)-.002);
 return max(max(collet,max(eye,rod)),max(max(max(lancet,spike*.698),jewel),max(max(bud,spine),max(inner,tip*.743))));
}
void fragment(){
 vec2 p=(UV-.5)*2.;
 float r=length(p);
 float a=atan(p.y,p.x);
 vec2 uv=vec2(sin(a),cos(a));
 vec3 cloud=texture(field,p*.42+time*.006).rgb;
 vec3 n=texture(field,uv*.28+p*.052+cloud.r*.11-.014*time).rgb;
 if(hand){
   float first=handmask(p,1.82+.045*time+eclipse*.88-reverse*13.82+chime.y*6.28318,.792);
   float other=handmask(p,.96-.014*time+reverse*5.21-chime.y*3.14159,.643);
   float hub=cut(r-.064);
   float fine=cut(abs(r-.063)-.0025)+cut(abs(r-.047)-.0034);
   float rivet=cut(abs(r-.033)-.006)*smoothstep(.46,.81,cos(a*8.+time*.58));
   float ruby=cut(r-.021);
   float filigree=max(max(fine*.86,rivet),max(first,other)*(1.-hub));
   float grain=.86+.24*n.r+.08*sin(a*7.+cos(r*123.)+time*.38);
   vec3 brass=mix(vec3(.366,.138,.041),vec3(.974,.639,.263),smoothstep(-.5,.69,cos(p.x*36.+p.y*27.+time*.28)+n.g));
   vec3 metal=mix(vec3(.043,.019,.025),brass*grain,filigree);
   metal=mix(metal,vec3(1.39,.173,.074),ruby);
   metal+=vec3(.896,.214,.089)*filigree*(.97*chime.x+.88*chime.z);
   ALBEDO=metal*(.98+eclipse*.214)*(1.-.67*clock_veil);
   ALPHA=max(hub,max(fine,max(first,other)))*.93;
 }else{
  float sphere=.352;
  float edge=r-sphere;
  float hot=1.-smoothstep(.0,.014,abs(edge));
  float flare=exp(-max(edge,0.)*18.)*(.33+1.01*n.g);
  float dots=smoothstep(.38,.86,n.r+n.g*.27);
  float burst=pow(max(0.,1.-abs(sin(a*18.+n.r*4.))),13.)*.19;
  vec3 warm=mix(vec3(.83,.578,.345),vec3(1.,.214,.037),eclipse);
  vec3 c=vec3(.394,.267,.295)*cloud.r;
  c+=warm*(.226+flare+pow(dots,3.)*.72+burst+.12*cloud.r)*strength;
  c+=vec3(2.05,1.62,1.16)*hot;
  float aurora=smoothstep(.394,.758,texture(field,uv*1.72+vec2(.011*time,.083*r)).g);
  float peninsula=exp(-abs(edge)*24.)*aurora;
  c+=vec3(1.,.337,.071)*peninsula;
  vec3 inner=mix(vec3(.056,.023,.048),vec3(.014,.008,.023),eclipse);
  float marble=texture(field,vec2(p.x*.88-time*.002,p.y*1.94+n.r*.085)).g;
  float freckles=texture(field,p*4.1+vec2(0.,time*.004)).r;
  float granules=.37*cloud.r+.27*freckles+.36*marble;
  inner=mix(inner,vec3(.31,.085,.041),pow(smoothstep(.083,.365,r),3.1)*granules);
  inner+=warm*(.137+.337*granules)*pow(smoothstep(.304,.35,r),4.);
  inner+=warm*.153*smoothstep(.617,.816,granules);
  inner+=.016*cloud.g+warm*(.023+.071*marble)*smoothstep(.009,.34,p.y);
  c=mix(inner,c,smoothstep(-.002,.004,edge));
  float alpha=(1.-smoothstep(.35,.965,r))*(.45+.6*n.r);
  vec3 blood=vec3(c.r*.836+c.g*.213,c.g*.259+c.r*.013,c.b*.56+c.r*.062);
  blood+=vec3(.287,.021,.045)*exp(-abs(r-.369)*16.);
  float shimmer=exp(-abs(r-.368-.073*chime.z)*25.);
  vec3 red=vec3(c.r*1.507,c.g*.485,c.b*.523)+vec3(.618,.099,.039)*shimmer;
  c=mix(c,red,.614*chime.x);
  c+=vec3(1.162,.37,.058)*chime.z*(.631*shimmer+.33*hot);
  ALBEDO=mix(c,blood,rite)*mix(vec3(1.),vec3(.136,.217,.386),clock_veil);
  ALPHA=mix(1.,clamp(alpha,0.,1.),smoothstep(.381,.521,r));
 }
}
