shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,fog_disabled;
uniform float clock;
uniform vec3 origin;
uniform float rain;
uniform vec4 gust=vec4(0.);
uniform int mode=0;
varying float vis;
varying float spin;
varying float dazzle;
varying float opacity0;
varying float soft_far;
varying vec3 pigment;
mat2 turn(float a){float c=cos(a),s=sin(a);return mat2(vec2(c,s),vec2(-s,c));}
void vertex(){
 vec3 d=MODEL_MATRIX[3].xyz;
 vec3 point=d;
 float u=INSTANCE_CUSTOM.r;
 float v=INSTANCE_CUSTOM.g;
 float k=INSTANCE_CUSTOM.b;
 float j=INSTANCE_CUSTOM.a;
 float s=clock*(.647+.645*u);
 float t=s+v*46.;
 float fall=mode==0?7.21:mode==1?.143:.469;
 float vx=mode==0?2.19:mode==1?.491:.783;
 point.x=mod(d.x-origin.x-s*vx+14.,28.)-14.+origin.x;
 point.y=mod(d.y-s*fall+1.,10.5)-1.;
 vis=1.; spin=.0;
 if(mode==0){
   vis=rain;
   point.x+=.047*sin(t*3.65+point.y*.76);
 }else{
   point.y+=.213*sin(1.417*t+1.63*k)+.053*sin(2.13*t);
   point.z+=.567*sin(.87*t+u*31.);
   point.x+=.628*cos(t*1.146+2.86*v)+.092*sin(3.641*t);
   vec2 delta=point.xy-gust.xy;
   float wake=exp(-dot(delta,delta)*.418-abs(point.z)*.47)*gust.z;
   point.x+=wake*(.98*gust.w-.35*delta.y);
   point.y+=wake*(.531+.394*delta.x*gust.w);
   point.z+=wake*(.91*k-.429);
   if(mode>=2){
     float pitch=t*(1.32+3.41*j)+.78*sin(2.93*t)+2.14*wake;
     float yaw=t*(.73+.914*u)+sin(1.34*t+4.33*k)+wake;
     float roll=.94*sin(2.1*t)+.551*cos(t*3.553+v)+1.7*wake*gust.w;
     float lip=UV.x*UV.x;
     float flap=sin(5.49*t-3.87*UV.x);
     VERTEX.y*=.83+.35*k;
     VERTEX.y+=lip*(v-.5)*.141;
     VERTEX.z+=lip*(.086*flap+.167*(j-.5));
     NORMAL.x-=lip*(.166*flap+.318*(j-.5));
     mat2 a=turn(pitch),b=turn(yaw),c=turn(roll);
     VERTEX.yz=a*VERTEX.yz;
     VERTEX.xz=b*VERTEX.xz;
     VERTEX.xy=c*VERTEX.xy;
     NORMAL.yz=a*NORMAL.yz;
     NORMAL.xz=b*NORMAL.xz;
     NORMAL.xy=c*NORMAL.xy;
     spin=.5+.5*sin(pitch);
   }else{
     vis=.64+.316*sin(t*3.59+u*71.)+.103*sin(6.01*t);
   }
 }
 pigment=COLOR.rgb;
 opacity0=COLOR.a;
 dazzle=.67+.33*cos(1.13*t+d.z);
 float depth=origin.z-point.z;
 soft_far=smoothstep(1.,5.91,-point.z);
 float clear=smoothstep(1.21,4.67,depth);
 vis*=clear*smoothstep(-.98,-.1,point.y)*(1.-smoothstep(8.72,9.44,point.y));
 VERTEX+=inverse(mat3(MODEL_MATRIX))*(point-d);
}
void fragment(){
 vec2 q=2.*UV-1.;
 float power=1.;
 vec3 c=pigment;
 if(mode==0){
   float g=exp(-q.x*q.x*4.98)*(1.-smoothstep(.68,1.,abs(q.x)));
   float drop=smoothstep(.013,.19,UV.y)*(1.-smoothstep(.7,.99,UV.y));
   power=g*drop*(.393+.73*UV.y);
   c+=vec3(.14,.22,.26)*smoothstep(.69,.84,UV.y);
 }else if(mode==1){
   float r=dot(q,q);
   power=(exp(-r*21.)+.383*exp(-4.8*r))*(1.-smoothstep(.55,.94,r));
   c*=1.39+1.04*dazzle;
 }else{
   vec3 n=normalize(NORMAL);
   if(!FRONT_FACING)n=-n;
   float lam=.5+.5*dot(n,normalize(vec3(.31,.883,.386)));
   float flank=smoothstep(.27,.93,abs(q.y));
   float curl=smoothstep(.084,.981,UV.x);
   // A pinched base, a translucent turned lip, and a muted underside.
   float rib=mode==3?exp(-q.y*q.y*53.):.0;
   float lobe=.5+.5*sin(3.07*q.y+.7*curl);
   c*=vec3(.54+.33*spin+.57*lam)*(.71+.23*curl+.092*lobe);
   c*=FRONT_FACING?vec3(1.):vec3(.892,.831,.928);
   c+=vec3(.103,.067,.021)*rib*smoothstep(.0,.31,UV.x)*(1.-smoothstep(.69,1.,UV.x));
   c=mix(c,vec3(.91,.15,.164),.173*flank*curl);
   c+=vec3(.36,.127,.059)*flank*(.16+.51*lam)*dazzle;
   c+=vec3(.148,.09,.075)*smoothstep(.83,.977,lam)*curl;
   c=mix(c,vec3(.083,.163,.224),.49*soft_far);
   float fringe=1.-.29*smoothstep(.73,1.,abs(q.y));
   power=(.531+.454*smoothstep(.042,.81,abs(dot(n,normalize(VIEW)))))*fringe;
 }
 ALBEDO=c;
 ALPHA=clamp(opacity0*vis*power*(1.-soft_far*.29),0.,1.);
}
