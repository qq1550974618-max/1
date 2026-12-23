shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform vec3 light_tone:source_color;
uniform vec3 shadow_tone:source_color;
uniform float flash=0.;
uniform float depth=0.;
uniform float shadecloth=0.;
uniform float edge=.21;
uniform float pearl=0.;
uniform float lines=0.;
varying vec3 body;
instance uniform float cuff_depth : instance_index(0) = 0.;
void vertex(){
 body=VERTEX;
 vec4 eye=MODELVIEW_MATRIX*vec4(VERTEX,1.);
 eye.z+=cuff_depth*(1.-smoothstep(7.,52.,VERTEX.y));
 POSITION=PROJECTION_MATRIX*eye;
}
void fragment(){
 vec3 n=normalize(NORMAL);
 float side=abs(dot(n,VIEW));
 float dotlit=dot(n,normalize(vec3(-.28,.73,.57)));
 float w=smoothstep(-.67,.59,dotlit);
 float l=.64*w+.19*smoothstep(-.22,-.107,dotlit)+.17*smoothstep(.21,.32,dotlit);
 float v=.112+.872*l;
 vec3 col=mix(shadow_tone,light_tone,v);
 float spec=dot(n,normalize(vec3(-.264,.395,.881)));
 float a=UV.x*6.2831853;
 if(lines>4.5){
   float t=body.y;
   float wrap=smoothstep(-.64,.513,dotlit);
   float rim=pow(clamp(1.-side,.0,1.),2.);
   col=mix(vec3(.556,.479,.621),vec3(1.,.952,1.018),.31+.47*wrap+.218*side);
   col*=1.-.091*rim;
   if(t<0.){
     col*=1.-.118*(1.-smoothstep(-205.,-164.,t));
     col+=vec3(.053,.049,.038)*smoothstep(.19,.75,side)*(1.-smoothstep(.05,.64,abs(n.x+.29)));
     if(lines<5.5)col*=1.-.095*smoothstep(-71.,-59.,t);
     else {
       col*=1.-.132*(1.-smoothstep(.0,.266,UV.y));
       col*=1.-.17*smoothstep(.706,.869,UV.y);
       col+=.025*cos(92.*a);
     }
   }
 }else if(lines>3.5){
   float fit=abs(n.y-.48*n.x-.526);
   col+=vec3(.12,.106,.139)*(1.-smoothstep(.014,.116,fit))*smoothstep(.43,.82,side);
   col+=vec3(.19,.171,.159)*smoothstep(.83,.965,n.y);
 }else if(lines>2.5){
   float w1=cos(6.*a+2.52*UV.y+.7*sin(4.*UV.y));
   float d=smoothstep(.32,.91,w1)*pow(max(.0,1.-UV.y),1.5);
   col*=1.-.186*d;
   col+=.044*(1.-smoothstep(.014,.19,abs(w1-.36)))*d;
 }else if(lines>1.5){
   float panel=abs(body.x);
   float d=abs(fract((panel-.93)/11.25)-.5);
   float divider=1.-smoothstep(.015,.021,abs(panel-5.71)/50.);
   float visibility=1.-smoothstep(.34,.8,abs(n.x));
   col*=1.-.19*(1.-smoothstep(.021,.085,d))*visibility-.18*divider;
   col*=1.-.107*(1.-smoothstep(75.,96.,body.y));
 }
 col+=vec3(1.,.898,.826)*pearl*smoothstep(.932,.992,spec);
 float aa=max(.012,.76*fwidth(dotlit));
 float lit=.184+.673*smoothstep(.03-aa,.03+aa,dotlit)+.063*smoothstep(.68-aa,.68+aa,dotlit);
 float top=max(light_tone.r,max(light_tone.g,light_tone.b));
 float floor_tone=max(shadow_tone.r,max(shadow_tone.g,shadow_tone.b));
 float target=mix(floor_tone,top,lit);
 if(lines>4.5)target=.684+.288*smoothstep(-.107-aa,-.107+aa,dotlit);
 float bright=max(col.r,max(col.g,col.b));
 float k=lines>1.5 && lines<2.5?.56:.898;
 if(lines>3.5 && lines<4.5)k=.48;
 col*=mix(1.,clamp(target/max(bright,.007),.54,1.59),k);
 col=mix(col,vec3(.037,.021,.051),.731*(1.-smoothstep(.006,edge,side)));
 col+=vec3(.11,.152,.18)*smoothstep(.73,.965,n.x)*.21*step(.17,side);
 col*=mix(vec3(1.),vec3(.661,.61,.756),depth);
 col*=1.-.21*shadecloth*smoothstep(.65,.98,UV.y);
 ALBEDO=mix(col,vec3(1.62,1.08,.95),flash);
 // Orthographic relief. R = depth along camera axis, GB = view normal XY.
 if(CAMERA_VISIBLE_LAYERS==12u) {
    vec3 rel_n=normalize(NORMAL);
    if(rel_n.z<.0)rel_n=-rel_n;
    ALBEDO=vec3(clamp(.5+(VERTEX.z+4.)*.32,.01,.99),rel_n.xy*.5+.5);
 }
}
