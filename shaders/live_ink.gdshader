shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform sampler2D beauty : source_color,filter_linear,repeat_disable;
uniform sampler2D relief : source_color,filter_nearest,repeat_disable;
uniform float facet=1.;
// G cycles only the character plate. Relief, FX, the level and the HUD
// share a single transform and encounter clock across all three finishes.
uniform float moonlight=.0;
uniform float sky=.5;
#include "res://shaders/departure.gdshaderinc"
uniform float release_progress=0.;
uniform float release_sign=1.;
uniform float unravel=.0;
uniform float hymn=.0;
uniform float reverse=.0;
float fleck(vec2 q){
 vec2 p=floor(q*63.);
 return fract(sin(dot(p,vec2(42.23,71.81)))*3451.112);
}
uniform float toward=0.;
uniform vec3 glint=vec3(0.);
// Resolve from the full live viewport. Sampling in perceptual space retains
// thin dark contours between two very bright neighbours when zoomed out.
vec4 cell(vec2 uv){
 vec4 v=textureLod(beauty,uv,0.);
 return vec4(sqrt(max(vec3(0.),v.rgb*v.a)),v.a);
}
vec4 plate(vec2 uv,vec2 dx,vec2 dy){
 vec2 rate=vec2(textureSize(beauty,0));
 float diameter=max(length(dx*rate),length(dy*rate));
 if(diameter<=1.08)return textureLod(beauty,uv,0.);
 vec4 sum=vec4(0.);
 if(diameter>2.5){
   for(int j=0;j<4;j++)for(int i=0;i<4;i++){
     vec2 o=(vec2(float(i),float(j))-1.5)*.239;
     sum+=cell(uv+dx*o.x+dy*o.y);
   }
   sum*=.0625;
 }else{
   sum=(cell(uv+dx*.239+dy*.239)+cell(uv-dx*.239-dy*.239)+cell(uv+dx*.239-dy*.239)+cell(uv-dx*.239+dy*.239))*.25;
 }
 return vec4(sum.rgb*sum.rgb/max(sum.a,.001),sum.a);
}
#include "res://shaders/shade_tree.gdshaderinc"
varying vec3 actor_world;
void vertex(){actor_world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 dx=dFdx(UV),dy=dFdy(UV);
 float size_uv=max(length(dx),length(dy));
 float n=clamp(1.06/max(.0000001,size_uv),214.,1460.);
 vec2 q=UV;
 vec2 step_x=vec2(1./n,0.),step_y=step_x.yx;
 vec4 ink=plate(q,dx,dy);
 vec4 adj=vec4(texture(beauty,q-step_x).a,texture(beauty,q+step_x).a,texture(beauty,q-step_y).a,texture(beauty,q+step_y).a);
 float a=max(max(adj.x,adj.y),max(adj.z,adj.w));
 if(max(a,ink.a)<.45)discard;
 bool line=ink.a<.465;
 float veil=0.;
 float corona=0.;
 if(release_progress>0.){
   float distance_to_front=lift_at(q,release_sign)-release_progress;
   if(distance_to_front<0.)discard;
   corona=(1.-smoothstep(.0,.088,distance_to_front))*smoothstep(.0,.052,release_progress);
 }
 if(unravel>.00001){
  float path=mix(1.-q.y,q.y,reverse);
  float fall=(path-.458)+.136*sin(q.x*18.+q.y*12.)+.065*cos(q.x*43.-q.y*12.);
  float limit=(unravel-.5)*1.7;
  float mask=fall+.15*(fleck(q)-.5)-limit;
  if(mask<.0)discard;
  veil=(1.-smoothstep(0.,.19,mask))*smoothstep(.02,.17,unravel);
 }
 vec3 col=ink.rgb/max(.42,ink.a);
 vec3 pigment=col;
 vec4 z=texture(relief,q);
 float dz=z.a<.5?0.:(z.r-.5)/.32;
 vec2 nxy=(z.gb-.5)*2.;
 vec3 normal=z.a>.5 ? normalize(vec3(nxy,sqrt(max(.001,1.-dot(nxy,nxy))))) : vec3(0.,0.,1.);
 if(line)normal=vec3(.0,.0,1.);
 vec4 clip=PROJECTION_MATRIX*vec4(VERTEX.xy,VERTEX.z+dz,1.);
 DEPTH=clamp(clip.z/clip.w,.0,1.);
 vec3 rim=mix(vec3(.127,.274,.446),vec3(.496,.23,.127),sky);
 if(!line){
   vec3 lamp=normalize(vec3(toward,.349,.682));
   vec3 key_col=mix(vec3(.354,.626,.967),vec3(1.,.572,.283),sky);
   float facing=clamp(dot(normal,lamp),.0,1.);
   float band=smoothstep(.449,.541,facing);
   vec3 bounce_dir=normalize(vec3(glint.x,.071,.517));
   vec3 spark_color=mix(vec3(.376,.813,1.),vec3(1.,.637,.328),glint.y);
   float bounce=dot(normal,bounce_dir);
   vec3 reflectance=vec3(.938)+.104*band*key_col;
   float edge_power=1.-smoothstep(.04,.44,normal.z);
   vec3 rim_light=vec3(.148,.463,.689)*(.39*edge_power+.07*moonlight);
   vec3 variation=col*reflectance+rim_light*(.391+.792*sky);
   variation+=glint.z*spark_color*(.033+.27*smoothstep(.329,.92,bounce))*(.41+.681*edge_power);
   vec3 water_key=vec3(.042,.089,.136)*smoothstep(.23,.917,-normal.y)*smoothstep(.336,.871,q.y);
   col=mix(col,variation+water_key,facet);
   {
     vec3 value=sqrt(max(vec3(.0),col));
     value=max(vec3(.0),(value-vec3(.68))*1.049+vec3(.653));
     col=value*value;
   }
   float light=max((1.-adj.y)*.81,(1.-adj.z));
   col=mix(col,rim,light*.194);
   col+=vec3(.013,.029,.053)*(1.-adj.x);
   col*=vec3(.957+.071*sky,.986,1.032-.052*sky);
   float right=texture(beauty,q+2.6*step_x-1.5*step_y).a;
   float left=texture(beauty,q-2.6*step_x-1.5*step_y).a;
   float cap=1.-texture(beauty,q-2.3*step_y).a;
   float edge=1.-mix(left,right,.5+.5*toward);
   float back=1.-mix(right,left,.5+.5*toward);
   vec3 key=mix(vec3(.105,.33,.55),vec3(.98,.44,.156),sky);
   col+=(key*(.104*edge+.086*cap)+vec3(.05,.147,.23)*.26*back)*.42;
   col+=mix(vec3(.117,.536,.883),vec3(.93,.376,.135),glint.y)*glint.z*(.021+.317*(1.-mix(left,right,.5+.5*glint.x)));
   float value=dot(pigment,vec3(.2126,.7152,.0722));
   float dark=1.-smoothstep(.04,.185,value);
   float grazing=clamp(.83*edge+.51*cap,.0,1.);
   // A stained-glass key, cooler occlusion and floor light on the stockings.
   float wash=clamp(.565+.46*sky+.22*moonlight,.0,1.);
   float lit=dot(normal,normalize(vec3(toward,.61,.295)));
   float soften=smoothstep(-.37,.89,lit);
   float upper=smoothstep(.16,.73,1.-q.y);
   vec3 ivory=mix(vec3(.765,.927,1.084),vec3(1.202,.946,.736),wash);
   vec3 fill=mix(vec3(.492,.579,.762),vec3(.673,.57,.598),wash);
   vec3 velvet=col*mix(fill,ivory,.188+.72*soften);
   velvet+=vec3(.067,.122,.172)*(.15+.85*dark)*(1.-upper)*max(.0,-normal.y);
   velvet+=mix(vec3(.26,.526,.724),vec3(.962,.487,.171),wash)*(.079*edge_power+.152*grazing)*(.42+.58*upper);
   vec3 base_ink=col;
   col=mix(velvet,col,.113)+.019*key*dark*soften;
   // Keep the colour of the stained glass and the original depth for
   // occlusion. The relief pass now contributes a restrained shadow plane.
   float u=.37*lit+.35*upper+.098*(1.-abs(normal.x));
   float aa=max(.016,.75*fwidth(u));
   float amount=.703+.299*smoothstep(.116-aa,.116+aa,u);
   float coverage=.852*(1.-.73*grazing)*(1.-glint.z*.5);
   float target=max(base_ink.r,max(base_ink.g,base_ink.b))*amount;
   float energy=max(col.r,max(col.g,col.b));
   col*=mix(1.,clamp(target/max(.017,energy),.633,1.354),clamp(coverage,.0,1.));
 }else{
   col=vec3(.014,.017,.027)+rim*(.059+.070*adj.w);
 }
 float silver=1.-min(adj.z,min(adj.y,adj.x));
 col=mix(col,col*vec3(.81,.86,1.12)+silver*vec3(.24,.421,.74),hymn);
 col=mix(col,vec3(.54,1.47,2.6),veil*.86)+vec3(.18,.46,.62)*veil;
 if(ash_yard){
   float light=field(actor_world);
   vec3 torch=taper_light(actor_world,normal);
   vec3 sun=sun_fire(actor_world.x);
   float rimlight=clamp(1.-smoothstep(.18,.84,normal.z)+.73*(1.-normal.z),0.,1.);
   vec3 toned=col*(vec3(.627,.687,.828)+sun*.345*light+torch*.367);
   toned+=sun*light*(.021+.267*rimlight)*(.74+.26*normal.y)+.061*torch;
   col=mix(toned,col,.061);
 }
 ALBEDO=mix(col,vec3(.66,1.19,1.65),corona*.84)+vec3(.31,.49,.72)*corona;
}
