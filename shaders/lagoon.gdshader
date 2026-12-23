shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
#include "res://shaders/shade_tree.gdshaderinc"
#include "res://shaders/refraction.gdshaderinc"
uniform bool prior_court=false;
uniform sampler2D reflection:source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D noise_tex:filter_linear_mipmap,repeat_enable;
uniform sampler2D slab:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D silhouette:filter_linear, repeat_disable;
uniform float depth_grade=0.;
uniform sampler2D coursing: source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool deep=false;
uniform bool vanish=false;
uniform float clock;
uniform float wet=.9;
uniform float glow=1.;
uniform float light=1.;
uniform float patter=1.;
uniform vec4 lamps[16];
uniform vec4 tides[5];
uniform vec4 tints[5];
uniform vec3 surge=vec3(0.);
uniform vec3 feet[6];
uniform vec3 sole_a=vec3(0.);
uniform vec3 sole_b=vec3(0.);
float contact_patch(vec3 world,vec3 foot){
  vec2 diff=(world.xz-foot.xz)*vec2(5.85,8.7);
  return exp(-dot(diff,diff))*max(0.,1.-abs(foot.y-world.y)*6.75);
}
uniform vec2 actor=vec2(0.);
uniform vec2 enemy=vec2(0.);
uniform vec2 heights=vec2(0.);
uniform vec3 lum : source_color=vec3(.43,.77,.82);
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float grid(vec2 p){
 vec2 f=fract(p);vec2 dist=min(f,1.-f);return min(dist.x,dist.y);
}
float ns(vec2 u){return texture(noise_tex,u).r;}
float hash(vec2 p){return fract(52.982*fract(dot(p,vec2(.06711056,.00583715))));}
// Short capillary crests. Use an explicit footprint in each direction
// so the grazing angle cannot merge neighbouring highlights into bands.
float windcell(vec2 uv){
 vec2 f=fract(uv); vec2 id=floor(uv);
 f=f*f*(3.-2.*f);
 return mix(mix(hash(id),hash(id+vec2(1.,0.)),f.x),
            mix(hash(id+vec2(0.,1.)),hash(id+vec2(1.)),f.x),f.y);
}
void fragment(){
 if(vanish)discard;
 vec2 p=wp.xz;
 float a=ns(p*vec2(.068,.27)+.06);
 float b=ns(p*vec2(.69,.82));
 float grain=ns(p*2.08);
 float wave=0.;
 for(int i=0;i<6;i++){
  vec3 e=feet[i];float t=clock-e.z;
  float d=length(p-e.xy);
  wave+=smoothstep(0.,.085,t)*(1.-smoothstep(.12,.89,t))*exp(-abs(d-t*.88)*15.)*sin((d-t*.88)*54.);
 }
 vec2 cell=vec2(p*2.72);
 vec2 idx=floor(cell);
 float rnd=hash(idx);
 vec2 ctr=vec2(.3+.42*rnd,.3+.35*hash(idx+19.));
 float age=fract(clock*1.5+rnd*47.);
 float g=length(fract(cell)-ctr)-age*.31;
 float hit=patter*(1.-smoothstep(.005,.04,abs(g)))*(1.-age)*step(.63,rnd);
 vec2 u=vec2(SCREEN_UV.x,1.-SCREEN_UV.y);
 float rn=ns(p*vec2(.16,1.46)+clock*.039)+ns(p*vec2(.38,2.75)-clock*.043)-1.;
 float ridge=ns(p*vec2(.5,2.86)+vec2(clock*.034,.0));
 vec3 gems=vec3(.0);
 for(int j=0;j<5;j++){
   if(tides[j].w<=.001) continue;
   vec2 vec=p-tides[j].xy;
   float delta=length(vec)-tides[j].z+.066*(rn-.49);
   float k=tides[j].w;
   float peak=exp(-abs(delta)*11.612);
   float rings=exp(-abs(delta+.32)*5.36)*(.55+.45*cos(28.*delta+rn*3.21));
   float groove=exp(-abs(delta)*1.47);
   wave+=k*(peak*.65+.241*rings+groove*.177*sin(delta*19.17+rn*6.1));
   gems+=tints[j].rgb*(peak*.784+rings*.346+.197*groove)*(.575+rn*.893)*k;
 }
 if(deep){
    vec2 ripple=p*vec2(1.31,4.47);
    vec2 float_wind=vec2(.36,.727)*clock;
    float drift=windcell(ripple*vec2(.37,.126)-float_wind*.23);
    float little=windcell(ripple-vec2(.09,-.21)*clock+vec2(.31,1.78)*drift);
    float run=windcell(ripple*vec2(2.56,1.47)+float_wind+vec2(.41,1.61)*little);
    float cap=windcell(ripple*vec2(4.59,2.66)+float_wind*.68+drift);
    ridge=.288*little+.416*run+.296*cap;
    rn=.237*(drift-.5)+.77*(little-.5)+.343*(run-.5);
    b=mix(.49,cap,.766);
 }
 float wh=rn*(deep?.026:.006)+(b-.5)*.008+wave*.021+hit*.009;

 vec2 coord=vec2(p.x*.125,(p.y+1.37)/2.41);
 vec3 stone=texture(slab,coord).rgb;
 float pools=smoothstep(.338,.676,a*.35+grain*.174+b*.31+ns(p*vec2(.242,1.11))*.18);
 float fresnel=pow(clamp(1.-abs(VIEW.y),.0,1.),2.);
 vec2 q=u+vec2(.33*wh,1.64*wh+(ridge-.5)*.01);
 if(deep){
   q.x+=.008*(b-.483);
   q.y+=clamp(4.62/(CAMERA_POSITION_WORLD.z-wp.z+8.76),.0,.216)+.007*(b-.5);
 }
 vec3 mirror=textureLod(reflection,q,deep?1.4:1.3-pools).rgb;
 vec3 col=vec3(0.);
 vec3 lit=vec3(.0);
 float shadow=field(wp+vec3(.0,.04,.0));
 float track=estuary(wp.x);
 vec3 fill=ash_ice(wp.x);
 vec3 gold=sun_fire(wp.x);
 if(deep){
   vec3 low=vec3(.003,.014,.021)*(.7+.61*b);
   float band=pow(clamp(ridge*1.116+.22*rn,.0,1.),4.);
   col=mix(low,mirror*(.354+.372*band),.58+.205*fresnel);
   col+=fill*pow(max(.0,b*.38+ridge*.41+.29*grain),7.)*.036;
   float glint=smoothstep(.556,.874,ridge+.296*rn)*(.237+.839*b);
   float column=exp(-abs(wp.x-CAMERA_POSITION_WORLD.x-1.61-1.16*rn)*.463);
   col+=gold*(shadow*.019+column*(.176+.367*shadow)*hearth(wp.x))*glint;
   col=mix(col,col*.21,smoothstep(.3,4.96,wp.z));
  if(prior_court){
   col=mix(col,vapour_color(wp)*.76,smoothstep(2.,39.,-wp.z));
  }else{
   float hem=1.-smoothstep(-23.,-11.,wp.z);
  float pool_mist=hearth(wp.x)*smoothstep(4.4,15.8,-wp.z);
  vec3 bay=mix(vapour_color(wp)*.85,vec3(.209,.117,.098),pool_mist*.93);
  col=mix(col,bay,max(smoothstep(1.8,33.,-wp.z),hem*pool_mist)*.904);
  col+=vec3(.22,.117,.069)*pool_mist*glint*exp(-abs(wp.x-52.6+rn)*.42);
  }
 }else{
   vec2 blocks=vec2(p.x*.792,p.y*1.741+.082);
   blocks.x+=floor(blocks.y)*.493+b*.005;
   float lip=grid(blocks+.006*vec2(a,b));
   float line=1.-smoothstep(.002,.025,lip);
   float veining=sin(a*19.+b*7.+grain+11.42*coord.x);
   vec3 material=vec3(.057,.069,.092)+stone*.373;
   material*=.592+.319*grain+.158*hash(floor(blocks))+.296*b+.051*veining;
   material*=1.-.61*line;
   if(wp.x>7.184&&wp.x<20.825){
     float start_board=wp.x<13.5?6.996:14.386;
    float scale_board=wp.x<13.5?18./5.749:21./6.545;
    float board_id=(wp.x-start_board)*scale_board;
    float plank=fract(board_id+.009*(b-.5));
     float gap=1.-smoothstep(.006,.036,min(plank,1.-plank));
     float wood=ns(p*vec2(8.9,.613)+vec2(grain*.316,.0));
     float sap=ns(p*vec2(14.1,.997)+vec2(.531,.0));
     material=vec3(.227,.128,.077)*(.317+.612*wood+.463*sap+.297*hash(vec2(floor(p.x*3.117),1.)))*(1.-.718*gap);
     float whorl=ns(p*vec2(3.81,.77)+.028*wood);
    float band=hash(vec2(floor(board_id),3.422));
    float lip_wood=1.-smoothstep(.011,.038,abs(plank-.057-.01*grain));
    material*=vec3(1.124,1.026,.936)*(.592+.39*band+.38*whorl);
    material+=vec3(.053,.041,.023)*lip_wood*(.6+.4*grain);
    pools*=.728;
   }
   float luster=pow(ridge*1.113,6.)*.8+.27;
   lit=taper_light(wp,vec3(0.,1.,0.));
   col=material*(fill*.337+lit*1.362+gold*shadow*.929);
   col=mix(col,mirror*(.623+.374*b),.157+.445*pools*wet);
   // Thin, broken highlights projected from real lamp bases.
   float flick=ns(p*vec2(2.31,18.91)+rn*.146+vec2(.0,clock*.085));
   float small=ns(p*vec2(6.881,41.721)+rn*.201);
   float shimmer=smoothstep(.279,.789,.56*flick+.44*small);
   float stripe=.0;
   for(int j=0;j<12;j++){
     vec4 lamp=tapers[j];
     if(lamp.w<.001||abs(lamp.x-wp.x)>5.)continue;
     float d=lamp.x-wp.x+(CAMERA_POSITION_WORLD.x-lamp.x)*(wp.z-lamp.z)/(CAMERA_POSITION_WORLD.z-lamp.z);
     float outer=exp(-abs(d+rn*.171+.224*(small-.5))*(3.1+.69*lamp.y));
     stripe+=lamp.w*outer/(.81+.152*lamp.z*lamp.z);
   }
   col+=lit*(.014+.057*luster)*pools;
   // The ground and the clouds use the same projected azimuth.
   float center=CAMERA_POSITION_WORLD.x+(.236-CAMERA_POSITION_WORLD.x*.00364)*(CAMERA_POSITION_WORLD.z-wp.z);
   float scatter=exp(-abs(wp.x-center+rn*.58+(flick-.5)*1.23)*.951);
   col+=gold*scatter*(.12+.76*shimmer)*wet*hearth(wp.x)*(.091+.347*pools)*(.469+.778*shadow);
   col+=fill*track*wet*(.045+.125*shimmer)*(.52+pools)*(.5+.72*grain);
   // Broken bands of sky in the soaked timber and standing water.
   float wetness=wet*(.136+.824*pools);
   float sheen=wetness*smoothstep(.28,.753,flick*.57+small*.43)*(.47+.62*grain);
   col+=mirror*(.122+.286*shimmer)*wetness;
   col+=mix(gold,vec3(.48,.818,.94),track)*sheen*(.227+.296*shadow);
   col+=vec3(1.05,.54,.218)*stripe*wetness*(.174+.27*small);
   col+=vec3(1.,.448,.112)*stripe*(.083+.981*shimmer)*(.13+pools)*(.21+.71*wet);
   col+=gold*shadow*(.073+.362*shimmer)*(pools+.219)*(.586+.454*grain)*wet;
   col+=gold*(.008+.114*luster)*shadow*(.46+pools);
   col*=.79+.21*smoothstep(-1.38,-.812,p.y);
   if(depth_grade>.001) {
     // Rough inlaid stone and glossy puddles have different reflection lobes.
     float bridge=step(7.184,wp.x)*(1.-step(20.825,wp.x));
     vec2 tile=vec2(p.x*.112+.017,clamp((p.y+1.371)/2.423,.002,.998));
     vec3 cut=texture(coursing,tile).rgb;
     float pitted=smoothstep(.21,.58,grain);
     float wet_edge=smoothstep(.048,.89,pools+.113*rn);
     float lip_shadow=.58+.42*smoothstep(.0,.163,min(tile.y,1.-tile.y));
     vec3 bare=mix(cut*(.84+.22*pitted),material,bridge);
     float aperture=canopy(wp);
     float leaf_shade=clamp(shadow*(.41+.56*aperture),.0,1.05);
     float falloff=mix(.57,1.,smoothstep(-1.31,-.337,p.y));
     vec3 indirect=fill*(.47+.227*b)+gold*(.097+.157*aperture);
     vec3 road=bare*(indirect+lit*1.14+gold*(.11+.9*leaf_shade))*lip_shadow;
     float smear=min(1.,wet_edge+abs(wave)*.17);
     float mirrored=(.135+.459*smear*wet)*(1.-.34*bridge);
     vec3 sheen_base=textureLod(reflection,q+vec2(.002*rn,.0027*rn),2.84-2.01*smear).rgb;
     road=mix(road,sheen_base*(.64+.59*ridge),mirrored);
     // Short, irregular streaks under the real flames, under broken canopy light.
     float fleck=smoothstep(.315,.777,shimmer*.57+.43*flick);
     float splinter=clamp(fleck*fleck*1.41+.38*grain,.0,1.36);
     vec3 thread=gold*(.021+.079*aperture+.093*leaf_shade)*(.17+.87*smear);
     thread+=vec3(1.,.443,.137)*stripe*(.048+.39*splinter);
     thread+=fill*(.09+.16*splinter)*track*wet_edge;
     thread+=gold*scatter*hearth(wp.x)*(.082+.35*smear);
     vec3 passing=glen_prism(wp);
     road+=passing*(.265+.643*smear)*(.36+1.11*splinter)*(.29+.82*shadow);
     road+=thread*wet*falloff*(.37+.962*splinter)*(1.-.51*bridge);
     road+=lit*(.041+.116*luster)*smear;
     col=mix(col,road,.89*depth_grade);
   }
  if(!prior_court){
  // A wet path takes its value from patches of open sky and the
  // shadow of the canopy. It is not a uniformly lit horizontal stripe.
  float gap=canopy(wp);
  float at_gate=glade(wp.x,-17.,5.85,3.6);
  float underwheel=glade(wp.x,23.7,36.4,2.72);
  float end_of_day=hearth(wp.x);
  vec2 slant=vec2(p.x*.202+p.y*.17+(grain-.5)*.041,p.y*.29+.011*p.x);
  float canopy_cloud=ns(slant+vec2(clock*.009,.0));
  float leaflets=ns(4.43*slant+vec2(.028*sin(clock*.74),.141));
  float pattern=.503*canopy_cloud+.24*leaflets+.257*grain;
  float bough=smoothstep(.303,.682,pattern+.183*gap);
  float old_stone=1.-smoothstep(.12,.94,max(.0,-wp.z));
  float opening=glade(wp.x,-12.67,-10.53,.84)*.29+glade(wp.x,-6.97,-2.937,1.74)*.64+
      glade(wp.x,7.66,18.9,2.46)*.413+glade(wp.x,26.2,31.63,2.17)*.57+
      glade(wp.x,48.81,56.35,3.74)*.61;
  float gloom=smoothstep(.0,1.08,.126+opening+.281*shadow+.267*bough);
  float patio=clamp(.64*gloom+.277*bough+.083*old_stone,.0,1.);
  float lampwash=smoothstep(.004,.153,stripe);
  vec3 indirect_hue=mix(vec3(.712,.823,.99),vec3(.907,.858,.914),end_of_day);
  vec3 shade_ink=col*indirect_hue*.468+vec3(.012,.016,.024);
  vec3 glade_light=col*vec3(1.039,1.,.965);
  col=mix(shade_ink,glade_light,.031+.946*patio);
  float value=max(col.r,max(col.g,col.b));
  col*=1.-.35*smoothstep(.32,.816,value);
  float water_sheen=smoothstep(.403,.665,small*.36+.484*flick+rn*.26+.16*pools);
  vec3 caught=mix(vec3(.155,.248,.289),vec3(.525,.344,.144),max(end_of_day,.71*at_gate));
  col+=caught*wet*pools*water_sheen*(.21+.29*lampwash)*(.36+.55*gloom);
  col+=lampwash*vec3(.079,.034,.008)*(.13+.741*shimmer)*wet;
  col+=vec3(.0,.014,.021)*underwheel*(1.-patio);
  }
  float bias=max(.0,1.-heights.x*.46);
  vec2 foot=p-actor;
  float lean=.39;
  vec2 penumbra=vec2(foot.x+lean*foot.y,foot.y);
  float shade=texture(silhouette,vec2(.5+penumbra.x/3.2, (.875-(p.y-actor.y)*.58-heights.x*.31))).a;
  shade*=smoothstep(-.08,.04,foot.y)*bias;
  col*=1.-.52*shade;
  col*=1.-.76*exp(-dot(foot*vec2(2.54,4.4),foot*vec2(2.54,4.4)))*bias;
  col*=1.-.96*max(contact_patch(wp,sole_a),contact_patch(wp,sole_b));
  col*=1.-.48*exp(-length((p-enemy)*vec2(1.88,2.1)));
  float pool=exp(-length(vec2((p.x-surge.x)*.92,p.y*.89)))*surge.z;
  col+=mix(vec3(.163,.74,1.),vec3(1.,.39,.14),surge.y)*pool*(.27+.74*pools)*(.52+ridge);
  // A trough scatters the reflection instead of subtracting light to black.
  float fall=clamp(-wave,0.,1.)*wet;
  col*=1.-.23*fall;
  col+=lum*(hit*.275+.39*max(.0,wave)+.019*fall)*wet;
 }
 col+=vec3(.039,.065,.081)*sqrt(max(col,vec3(0.)))*(1.-smoothstep(.074,.391,col.b));
 col+=gems*.697;
 ALBEDO=max(col,vec3(.001));
}
