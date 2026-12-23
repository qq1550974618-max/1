shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform float t;
uniform float sweep;
uniform float spin;
uniform float flare;
uniform float stride;
uniform float move;
uniform float hit;
uniform int kind;
uniform vec3 knee_a;
uniform vec3 knee_b;
uniform float gather_knees=0.;
uniform mat3 waist=mat3(1.);
uniform float adjust_y=0.;
uniform vec4 ground_fit = vec4(0.);
// Both hip-to-knee vectors are in skirt space. Project fabric onto the
// outside of a tapered thigh, including the lateral travel during a turn.
// The spread is wider than the collision volume so nearby folds follow.
vec3 fit_panel(vec3 p,vec3 knee,float hip,float shell){
 vec3 rel=p-vec3(hip,0.,0.);
 vec3 axis=knee-vec3(hip,0.,0.);
 float run=length(axis.xz);
 vec2 dir=axis.xz/max(.1,run);
 float ahead=dot(rel.xz,dir);
 float across=abs(rel.x*dir.y-rel.z*dir.x);
 float down=max(12.,-axis.y);
 float along=clamp(dot(rel,axis)/max(dot(axis,axis),1.),0.,1.);
 float gain=smoothstep(12.,48.,run)*smoothstep(-6.,26.,ahead);
 gain*=1.-smoothstep(35.,136.,across);
 gain*=1.-smoothstep(19.,61.,p.y);
 vec3 tangent=normalize(vec3(dir.x*down,run+.01,dir.y*down));
 float gap=shell-8.*along-dot(tangent,rel);
 float push=.5*(gap+sqrt(gap*gap+88.))*gain;
 return p+tangent*push;
}
void vertex(){
 float h=1.-UV.y;
 float a=UV.x*6.2831853;
 float b=sin(3.*a+t*3.7)*1.9+cos(a*2.-t*3.2)*1.78;
 float front=cos(a);
 float dip=sin(2.*a+stride)*move;
 float up=flare*34.+13.*move*max(front,0.)+dip*10.;
 float m=h*h;
 float s=(spin*.23+.018*sin(t*3.+a))*m;
 vec2 xz=VERTEX.xz*(1.+m*(flare*.22+move*.096));
 VERTEX.xz=mat2(vec2(cos(s),sin(s)),vec2(-sin(s),cos(s)))*xz;
 VERTEX.z+=m*(-sweep*40.+move*11.);
 VERTEX.y+=m*sweep*max(0.,-front)*(.75+.25*sin(3.*a+2.*stride-.74))*24.;
 VERTEX.x+=spin*m*9.;
 VERTEX.y+=m*(b+up);
 float y0=kind==1?28.:33.;
 float shell=kind==0?52.:43.;
 // Keep both skirt layers wrapped over the moving femurs. Measure the
 // overlap in the common pelvis space so the lace follows the wool edge.
 if (gather_knees>.0001){
   float panel=smoothstep(-.96,.86,front);
   float reach=clamp((knee_a.z+knee_b.z)*.5,0.,128.);
   float drape=clamp((64.-(VERTEX.y+y0))/159.,0.,1.18);
   float carry=reach*gather_knees*(.31+.20*panel);
   VERTEX.z+=carry*drape*drape+gather_knees*m*17.;
   VERTEX.y+=carry*m*(.27*max(0.,front)-.083);
   NORMAL=normalize(vec3(NORMAL.x,NORMAL.y+.0073*carry*drape*NORMAL.z,NORMAL.z));
 }
 VERTEX.y+=y0;
 vec3 cinch=vec3(.0,39.,.0);
 VERTEX=mix(VERTEX,waist*(VERTEX-cinch)+cinch+vec3(.0,adjust_y,.0),smoothstep(-34.,62.,VERTEX.y));
 // Drape before collision so the supported hem clears the upper knee.
 if (ground_fit.w > 0.) {
   // Raise the skirt with the thighs before compressing the folds on the
   // floor. At deep hip flexion the knees can rise above the hip pivots.
   vec3 mid = 0.5*(knee_a+knee_b);
   float theta = atan(max(0.001, length(mid.xz)), max(0.001,-mid.y));
   float bend = max(0.,theta-.34) * smoothstep(15.,102.,mid.z);
   vec2 axis = mid.xz/max(.001,length(mid.xz));
   float curve_angle = bend * smoothstep(-26.,115.,-VERTEX.y);
   vec2 span = vec2(-VERTEX.y, dot(VERTEX.xz,axis));
   vec2 turn = mat2(vec2(cos(curve_angle),sin(curve_angle)),vec2(-sin(curve_angle),cos(curve_angle)))*span;
   VERTEX.y = -turn.x;
   VERTEX.xz += axis*(turn.y-span.y);
   float fall = 1. - smoothstep(110.,290.,ground_fit.w);
   float fold = max(0., dot(ground_fit.xyz, VERTEX));
   VERTEX -= ground_fit.xyz * (0.19 * fold + m * (15. + 3. * sin(a*4.))) * fall;
   shell += 9. * fall;
 }
 vec3 pa=fit_panel(VERTEX,knee_a,-33.,shell);
 vec3 pb=fit_panel(VERTEX,knee_b,33.,shell);
 VERTEX=mix(pa,pb,smoothstep(-9.,9.,distance(pb,VERTEX)-distance(pa,VERTEX)));
 // Press only the portion of the skirt touching the stage into soft folds.
 if (ground_fit.w > 0.) {
   float d = max(0., 10. - dot(ground_fit,vec4(VERTEX,1.)));
   VERTEX += ground_fit.xyz * (d*d/(d+6.));
 }
 VERTEX.y-=y0;
}
void fragment(){
 float a=UV.x*6.2831853;
 float y=UV.y;
 float light=dot(NORMAL,normalize(vec3(-.47,.8,.49)));
 float ph=12.*(a+.096);
 float q=fract(ph/6.2831853);
 float margin=min(q,1.-q);
 float lit=clamp(.59+.22*light+.123*sin(ph+.9)+.14*(q-.5),.0,1.);
 vec3 col;
 if(kind==0){
   float facets=smoothstep(.17,.225,q)-smoothstep(.824,.91,q);
   lit*=.631+.368*facets;
   col=mix(vec3(.015,.012,.026),vec3(.087,.081,.111),lit);
   col*=1.-.33*(1.-smoothstep(.01,.084,margin));
   col*=1.-.39*smoothstep(.76,1.,y);
   col+=vec3(.006,.005,.009)*smoothstep(.18,.32,q)*(1.-smoothstep(.366,.471,q));
   vec3 trim=mix(vec3(.598,.42,.21),vec3(1.,.907,.663),.48+.52*lit);
   float aa=max(.002,.50*fwidth(y));
   col=mix(col,trim,1.-smoothstep(.013-aa,.013+aa,abs(y-.087)));
   if(y<.012)col=vec3(.014,.009,.022);
 }else{
   float pair=sin(36.*a+.32*cos(12.*a));
   float f=clamp(.52+.184*light+.231*pair+.057*cos(72.*a)-.44*smoothstep(.168,.5,y),.0,1.);
   f=mix(f,smoothstep(.242,.3,f),.13);
   col=mix(vec3(.295,.216,.331),vec3(1.19,1.079,1.162),f);
   col*=1.-.19*smoothstep(.14,.196,y);
   col*=1.-.62*(1.-smoothstep(.0,.028,y));
 }
 float folded=.26*light+.327*sin(ph+.75)+.16*(q-.5);
 float border=max(.025,.65*fwidth(folded));
 float cloth_light=smoothstep(-border,border,folded);
 float outer=kind==0?.039+.055*cloth_light:.431+.384*cloth_light;
 outer*=kind==0?1.-.339*smoothstep(.76,1.,y):1.-.39*smoothstep(.17,.43,y);
 float cover=kind==0?smoothstep(.017,.022,abs(y-.087))*smoothstep(.016,.072,margin):smoothstep(.011,.037,y);
 col*=mix(1.,clamp(outer/max(.01,col.b),.36,1.91),.946*cover);
 if(!FRONT_FACING)col*=.63;
 col=mix(col,vec3(.021,.013,.03),.57*(1.-smoothstep(.01,.087,abs(dot(VIEW,NORMAL)))));
 ALBEDO=mix(col,vec3(1.4,.98,.95),hit);
 // Orthographic relief. R = depth along camera axis, GB = view normal XY.
 if(CAMERA_VISIBLE_LAYERS==12u) {
    vec3 rel_n=normalize(NORMAL);
    if(rel_n.z<.0)rel_n=-rel_n;
    ALBEDO=vec3(clamp(.5+(VERTEX.z+4.)*.32,.01,.99),rel_n.xy*.5+.5);
 }
}
