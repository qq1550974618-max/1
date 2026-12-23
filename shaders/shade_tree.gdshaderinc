// World space, metres. All receivers project into the same light view.
uniform bool ash_yard=false;
uniform sampler2D sun_depth : source_color,filter_nearest,repeat_disable;
uniform sampler2D weather_map : filter_linear_mipmap,repeat_enable;
uniform mat4 light_view;
uniform vec4 tapers[12];
uniform vec4 shard_light;
uniform vec4 ember_tip=vec4(0.);
uniform vec3 ember_guard=vec3(0.);
uniform vec3 mill_center;
uniform float dusk_time;
uniform float rain_mist=1.;
uniform float vigil=.0;
uniform vec3 glaze=vec3(1.);
uniform float autumn=1.;
const vec3 SOL=vec3(.39,.68,-1.);
vec3 sun_co(vec3 p) {
 vec3 q=(light_view*vec4(p,1.)).xyz;
 return vec3(.5+q.x/120.,.5-q.y/60.,-q.z);
}
float ash_block(vec2 uv, float test) {
 vec3 t=textureLod(sun_depth,uv,0.).rgb;
 float meters=t.x*128.+t.y;
 return mix(1.,.035+.118*t.b,step(.2,meters)*(1.-smoothstep(test-.173,test+.02,meters)));
}
float ash_cast(vec3 p) {
 vec3 sc=sun_co(p);
 vec2 d=vec2(.000139,.000278);
 float a=ash_block(sc.xy+vec2(-d.x,d.y),sc.z-.238);
 a+=ash_block(sc.xy+vec2(d.x,-d.y),sc.z-.236);
 a+=ash_block(sc.xy+vec2(-d.x,-d.y),sc.z-.238);
 a+=ash_block(sc.xy+d,sc.z-.236);
 return a*.25;
}
float thin_cloud(vec3 p) {
 vec2 shadow_spot=(p.xz-p.y*SOL.xz/SOL.y);
 float f=textureLod(weather_map,shadow_spot*.014+vec2(-.0063,.0019)*dusk_time,1.).r;
 float c=textureLod(weather_map,shadow_spot*.103+vec2(.021*sin(dusk_time*.757+shadow_spot.y*.721),.0086*dusk_time),.0).g;
 return .35+.65*smoothstep(.26,.685,.75*f+.25*c);
}
// Overlapping openings in the maple canopy. Coordinates live on the plane
// perpendicular to the light, so a sun break lines up in air and on wet stone.
float glade(float x,float l,float h,float softness){
 return smoothstep(l-softness,l+softness,x)*(1.-smoothstep(h-softness,h+softness,x));
}
float canopy(vec3 p) {
 vec2 uv=p.xz-p.y*SOL.xz/SOL.y;
 vec2 air=uv*vec2(.104,.039)+vec2(.0052,-.0033)*dusk_time;
 float leaf=textureLod(weather_map,air,1.).g;
 float s=uv.x+(leaf-.47)*.77;
 // At the deer a high narrow break above the plinth. On the bridge light
 // arrives horizontally through spray. In the west the sky opens up.
 float east=glade(s,-8.11,-5.31,1.23)+.37*glade(s,-5.04,-4.49,.39);
 float bend=glade(s,1.63,4.62,1.92)*smoothstep(-2.,7.,uv.y);
 float gorge=glade(s,8.29,17.73,3.72)*(.45+.42*smoothstep(-10.,2.,uv.y));
 float mill=glade(s,26.92,31.47,2.35)+.3*glade(s,32.2,34.4,.84);
 float exit_light=glade(s,42.03,54.14,4.3);
 return max(.0, east+.69*bend+gorge+.87*mill+.92*exit_light)*(.84+leaf*.28);
}
// Intersect the sun ray with the tilted mill. Eleven rotating spokes,
// two iron rims and an axle interrupt shafts downstream of the wheel.
float overshot(vec3 p) {
 if(p.z<=mill_center.z||p.x<20.||p.x>34.||p.y>5.51)return 1.;
 vec3 r=p-mill_center;
 vec3 forward=vec3(-.18493,.0,.98275);
 float d=-dot(r,forward)/dot(SOL,forward);
 if(d<=0.)return 1.;
 vec3 pt=r+SOL*d;
 vec2 v=vec2(dot(pt,vec3(.98275,.0,.18493)),pt.y);
 float radius=length(v);
 float pen=.06+.046*d;
 float beam=abs(sin(5.5*(atan(v.x,v.y+.0001)-.25*dusk_time)))*radius/5.5;
 float bars=1.-smoothstep(.04,.09+pen,beam);
 float edge=1.-smoothstep(.12,.24+pen,abs(radius-3.));
 return 1.-.69*max(edge,bars*(1.-smoothstep(3.,3.26,radius)))/(1.+pen*2.);
}
float field(vec3 p) {
 return ash_cast(p)*thin_cloud(p)*overshot(p)*(.767+.386*canopy(p));
}
float estuary(float x){
 return smoothstep(2.,11.,x)*(1.-smoothstep(23.,31.,x));
}
float hearth(float x){return smoothstep(28.,45.,x);}
vec3 sun_fire(float x){
 vec3 h=mix(vec3(1.317,.761,.392),vec3(.521,.882,1.071),estuary(x)*.934);
 return mix(h,vec3(1.47,.521,.233),hearth(x)*.63+vigil*.29)*glaze;
}
vec3 ash_ice(float x){
 return mix(vec3(.407,.499,.689),vec3(.265,.652,.865),estuary(x));
}
float falloff(vec3 v){
 float d=dot(v,v);
 return pow(max(0.,1.-d*.049),2.)/(.297+.73*d);
}
vec3 taper_light(vec3 p, vec3 n){
 vec3 l=vec3(0.);
 for(int i=0;i<12;i++){
   vec4 t=tapers[i];
   if(t.w<=.0||abs(p.x-t.x)>4.6)continue;
   vec3 off=t.xyz-p;
   l+=vec3(1.,.379,.099)*falloff(off)*t.w*(.29+.71*max(.0,dot(normalize(off),n)));
 }
 vec3 s=shard_light.xyz-p;
 l+=vec3(.467,1.18,1.81)*falloff(s)*shard_light.w;
 // A heated moving edge casts a short, warm reflection on its receivers.
 if(ember_tip.w>.001&&abs(p.x-ember_tip.x)<6.2){
   vec3 span=ember_tip.xyz-ember_guard;
   float k=clamp(dot(p-ember_guard,span)/max(.001,dot(span,span)),.0,1.);
   vec3 edge=ember_guard+k*span-p;
   float angle=.38+.62*max(.0,dot(n,edge)*inversesqrt(.015+dot(edge,edge)));
   l+=vec3(.59,.126,.037)*falloff(edge)*angle*ember_tip.w*(.53+.46*k);
 }
 return l;
}
float mist_mix(vec3 p){
 float range=max(.0,-p.z+1.5);
 float fog=1.-exp(-range*(.017+estuary(p.x)*.014)*rain_mist);
 return clamp(fog,0.,.987);
}
vec3 vapour_color(vec3 p) {
 float k=hearth(p.x);
 float h=smoothstep(-3.,17.,p.y);
 vec3 fog=mix(vec3(.029,.053,.091),vec3(.127,.16,.184),h);
 fog=mix(fog,vec3(.056,.166,.184),estuary(p.x)*.83);
 fog=mix(fog,mix(vec3(.107,.06,.071),vec3(.366,.123,.071),h),k*.86);
 fog+=vec3(.134,.053,.018)*(.3+vigil)*k;
 return fog*glaze;
}
