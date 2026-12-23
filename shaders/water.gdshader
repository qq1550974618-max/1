shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform sampler2D reflection:source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D noise_tex:filter_linear_mipmap,repeat_enable;
uniform sampler2D slab:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D silhouette:filter_linear, repeat_disable;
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
 float wh=rn*(deep?.045:.006)+(b-.5)*.008+wave*.021+hit*.009;

 vec2 coord=vec2(p.x*.125,(p.y+1.37)/2.41);
 vec3 stone=texture(slab,coord).rgb;
 float pools=smoothstep(.338,.676,a*.35+grain*.174+b*.31+ns(p*vec2(.242,1.11))*.18);
 float fresnel=pow(clamp(1.-abs(VIEW.y),.0,1.),2.);
 vec2 q=u+vec2(.33*wh,1.64*wh+(ridge-.5)*.01);
 q.y-=deep?clamp(3.03/(CAMERA_POSITION_WORLD.z-wp.z),.0,.32):0.;
 vec3 mirror=textureLod(reflection,q,deep?1.4:1.3-pools).rgb;
 vec3 col=stone;
 if(deep){
  col=mix(mirror*vec3(.47,.52,.63),lum*.034,smoothstep(4.,35.,-wp.z));
  col+=lum*(.02+.113*hit+.144*smoothstep(.64,.83,ridge+rn*.25));
 }else{
  float arcpos=p.x-.32*p.y+.913;
  vec2 local=vec2(arcpos*.294,(p.y+.47)*.514);
  float roses=length(local);
  float angle=atan(local.y,local.x);
  float ribs=smoothstep(.07,.29,abs(sin(6.*angle)))*smoothstep(.028,.089,abs(roses-.56));
  float circle=(1.-smoothstep(.83,1.24,roses))*(.28+.67*ribs);
  float shaft=p.x-.69*p.y-10.53;
  float breach=smoothstep(-1.64,-1.32,shaft)*(1.-smoothstep(.88,1.36,shaft));
  float bars=smoothstep(.065,.141,abs(fract(.19+.98*shaft)-.5));
  float lantern=p.x+.34*p.y-29.87;
  float shade_leaf=ns(vec2(1.13*lantern+.013*clock,.841*p.y));
  float leaf_grid=smoothstep(.21,.739,shade_leaf)*smoothstep(.046,.136,abs(fract(lantern*.563)-.5));
  float gold=exp(-lantern*lantern*.121)*leaf_grid;
  float daylight=light*(.81*circle+.773*breach*bars+gold);
  float bluelight=.27+.72*daylight+.21*pools;
  vec3 window=mix(vec3(.24,.33,.54),lum*1.5,.68);
  float gloss=.12+smoothstep(.19,.63,pools)*.51;
  vec3 hue=vec3(.0);
  for(int i=0;i<16;i++){
   vec4 l=lamps[i];
   float dx=p.x-l.x+rn*.146;
   float d=abs(dx);
   float arc=exp(-abs(p.y+1.34)*.524);
   vec3 base=mix(vec3(1.17,.431,.112),vec3(.23,.75,1.),l.w);
   float fl=l.z*(.87+.018*sin(clock*2.47+float(i)*12.));
   hue+=base*arc*(.41*exp(-d*1.24)+.87*exp(-d*8.36)*gloss*(.41+.68*b))*fl;
  }
  col=stone*(window*bluelight+.44*hue*glow)*(.39+1.27*b);
  col=mix(col,mirror*(.46+.85*stone),min(.88,gloss*(.48+.49*fresnel)*wet));
  col+=hue*glow*(.05+pools*.44+grain*.052)*(.24+ridge);
  float streak=smoothstep(.53,.881,ns(p*vec2(.59,2.12))+.21*rn);
  float hitLight=.28*exp(-.16*arcpos*arcpos)+.61*circle;
  float litStone=(.034+.71*stone.b+.012*grain)*(.51+.66*pools);
  col+=light*vec3(1.,.541,.249)*(.81*breach*bars+.881*gold)*litStone;
  col+=light*lum*circle*litStone*.61;
  col+=vec3(.74,.228,.11)*smoothstep(.38,.86,ridge)*.136*exp(-.14*(p.x-49.)*(p.x-49.));
  col+=lum*streak*hitLight*(.136+.7*wet)*smoothstep(.08,.6,stone.b+.013);
  float edge=1.-smoothstep(.991,1.04,p.y);
  float bevel=1.-smoothstep(.002,.021,abs(p.y-1.02));
  col*=.86+.14*edge;
  col+=vec3(.183,.179,.176)*bevel*(.53+.73*ridge);
  float bias=max(.0,1.-heights.x*.46);
  vec2 foot=p-actor;
  float lean=mix(.41,-.32,smoothstep(19.,26.,p.x));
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
 col+=vec3(.089,.119,.143)*sqrt(max(col,vec3(0.)))*(1.-smoothstep(.074,.391,col.b));
 col+=gems*.697;
 ALBEDO=max(col,vec3(.001));
}
