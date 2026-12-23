shader_type canvas_item;
render_mode unshaded;
uniform sampler2D view :hint_screen_texture,filter_linear_mipmap;
uniform float clock;
uniform vec4 shatter=vec4(0.);
uniform vec4 ripple=vec4(0.);
uniform float vignette=.429;
uniform float soft=1.;
uniform float grain=.02;
uniform float strength=1.;
uniform float flash=0.;
uniform float charge=0.;
uniform float scarlet=0.;
uniform vec2 center=vec2(.5);
uniform float burst=0.;
uniform float invert=0.;
uniform float pixel=0.;
uniform float accent=0.;
uniform sampler2D portrait:filter_linear,repeat_disable;
uniform mat3 pose_uv=mat3(1.);
uniform float cover=0.;
float actor(vec2 uv){
 if(cover<.002)return 0.;
 vec3 h=pose_uv*vec3(uv,1.);
 if(h.z<=.0)return 0.;
 vec2 st=h.xy/h.z;
 if(min(st.x,st.y)<0. || max(st.x,st.y)>1.)return 0.;
 return textureLod(portrait,st,0.).a*cover;
}
uniform vec2 hero_o;
uniform vec2 hero_u;
uniform vec2 hero_v;
float hash(vec2 co){return fract(52.982*fract(dot(co,vec2(.06711056,.00583715))));}
// Only a confirmed parry reaches this pass. Use the live projected hand
// so the ripples stay attached through the hit stop and camera recoil.
uniform float crossfade=0.;
uniform float entry_weight=.0;
uniform vec4 soar_motion=vec4(0.);
uniform vec4 parry=vec4(.5,.5,1.,-1.);
vec3 broken_edge(vec2 p,vec2 axis,float bend,float reach,float weight,vec3 ink){
 float run=dot(axis,p);
 float along=run/reach;
 float taper=1.-smoothstep(.08,1.,abs(along));
 float offset=dot(p,vec2(-axis.y,axis.x))-bend*run*run;
 float dist=abs(offset);
 float width=.00034+weight*taper*taper;
 float spine=1.-smoothstep(width,width+.0018,dist);
 float gold=exp(-dist/(.004+4.7*width));
 float wake=exp(-dist/(.017+7.*width));
 return (spine*(ink*.26+vec3(.88))+ink*(gold*.66+wake*.165))*taper;
}
vec3 parry_impact(vec3 rgb,vec2 p,float t,float person){
 float radius=length(p);
 float progress=1.-exp(-10.6*t);
 float hold=1.-smoothstep(.062,.426,t);
 float attack=1.-smoothstep(.035,.24,t);
 float cleave=smoothstep(.074,.208,t)*(1.-smoothstep(.219,.486,t));
 float cut=1.-smoothstep(.005,.101,t);
 // One very short exposure lift, anchored to the actual contact. Keep
 // the stage, player and enemy readable during the freeze and rebound.
 float spot=1.-smoothstep(.03,.47,radius);
 float pulse=1.-smoothstep(.009,.094,t);
 rgb+=max(vec3(.0),vec3(1.,.979,.911)-rgb)*pulse*(.145+.147*spot)*(1.-.39*person);
 vec2 q=p*vec2(parry.z,1.);
 vec3 ice=vec3(.17,.72,1.);
 vec3 gold=vec3(1.,.57,.174);
 // An upward pressure arc followed by a smaller, counter-rotating return.
 vec2 arc=q*vec2(.85,1.12);
 float r=length(arc);
 float a=atan(arc.y,arc.x+.000001);
 float crest=.042+.41*progress;
 float width=.004+.009*progress;
 float rim=abs(r-crest);
 float segment=pow(abs(sin(a+.73+.81*progress)),6.)*(.71+.29*sin(3.*a-.36));
 float ridge=pow(abs(cos(2.*a-.49+progress*.86)),8.);
 float ring=exp(-rim/width)*.68+exp(-rim/.00175)*.54;
 float trail=exp(-abs(r-crest+.03*progress)/.0027);
 rgb+=(mix(ice,gold,smoothstep(-.39,.34,sin(a+.58-.31*progress)))*(ring*(segment+.29*ridge)+trail*ridge*.34))*hold;
 rgb+=broken_edge(q,normalize(vec2(.60,-.8)),.46,.23+.39*progress,.0058,ice)*(.17*hold+.66*attack);
 rgb+=broken_edge(q,normalize(vec2(.93,.367)),-.31,.15+.46*progress,.0037,gold)*(.16*hold+.43*cleave);
 rgb+=(ice+.28)*exp(-radius*19.)*(cut*.69+.52*attack);
 return rgb;
}
void fragment(){
 vec2 uv=SCREEN_UV;
 vec2 coord=floor(uv*vec2(1136.,639.));
 uv=mix(uv,(coord+.5)/vec2(1136.,639.),pixel);
 // Refraction is confined to the wavefront. Crack edges split each
 // adjacent shard independently, then carry them out of the focal area.
 vec2 warpCoord=vec2(0.);
 float edgeWisp=.0;
 if(ripple.w>.002){
   vec2 dp=(uv-ripple.xy)*vec2(1.778,1.);
   float rad=length(dp);
   float reach=rad-ripple.z;
   float lip=exp(-pow(abs(reach)*66.,2.));
   float crest=lip*sin(133.*reach);
   warpCoord+=dp/max(.001,rad)*crest*ripple.w*.0111;
   edgeWisp=lip*.049*ripple.w;
 }
 vec3 prismatic=vec3(.0);
 float broken=.0;
 if(shatter.w>.231&&shatter.w<1.258&&shatter.z>.002){
   vec2 dp=(uv-shatter.xy)*vec2(1.778,1.)/shatter.z;
   float r=length(dp);
   float t=shatter.w;
   float at=smoothstep(.659,.701,t);
   float unfold=smoothstep(.698,1.17,t);
   float s=smoothstep(.241,.372,t)*(1.-smoothstep(.717,1.156,t));
   float limit=(1.-smoothstep(.74,1.367+unfold*.32,r));
   vec2 move=vec2(.0);
   float edge=0.;
   float light=0.;
   float outer=0.;
   for(int j=0;j<7;j++){
     float f=float(j);
     float ang=f*2.412+.425+f*.054;
     vec2 normal=vec2(cos(ang),sin(ang));
     vec2 tangent=vec2(normal.y,-normal.x);
     float slide=dot(dp,tangent);
     float pos=dot(dp,normal)+.273*sin(61.211*f+.291)+.097*f*.21;
     pos+=.027*sin(3.217*slide+4.721*f)+.0061*abs(sin(27.1*slide+5.303*f));
     float cutting=smoothstep(.246+f*.056,.311+.056*f,t);
     cutting*=1.-smoothstep(cutting*2.72-1.45,cutting*2.72-.93,slide);
     float amount=cutting*s;
     float wave=pos+sign(pos)*(.004+unfold*.067);
     float ridge=1.-smoothstep(.001,.009+fwidth(pos),abs(wave));
     float band=exp(-abs(pos)*92.);
     float smudge=exp(-abs(pos)*13.);
     float shards=step(.527,fract(slide*4.7+f*.38))*.517;
     move+=(normal*sign(pos)+tangent*.31)*amount*(.006+.046*at+.11*unfold);
     edge+=ridge*amount;
     outer+=band*(.71+.66*shards)*amount;
     light+=smudge*amount;
   }
   warpCoord+=move*shatter.z*limit*vec2(.562,1.);
   float flare=exp(-pow(abs(t-.698)*31.,2.));
   float halo=exp(-r*r*2.41);
   prismatic=(vec3(.851,.900,.961)*edge+vec3(.297,.313,.341)*outer+vec3(.071,.079,.091)*light)*limit;
   prismatic+=vec3(.528,.553,.589)*flare*halo*.631;
   broken=s*limit;
 }
 bool countering=parry.w>=.0 && parry.w<.50;
 vec2 recoil=(uv-parry.xy)*vec2(1.77778,1.);
 if(countering){
   float d0=length(recoil*vec2(.85,1.12));
   float edge=d0-(.042+.41*(1.-exp(-10.6*parry.w)));
   float wave=exp(-abs(edge)*61.)*(1.-smoothstep(.12,.47,parry.w));
   warpCoord+=recoil/max(d0,.001)*vec2(.5625,1.)*wave*.011;
 }
 uv=clamp(uv+warpCoord,vec2(.001),vec2(.999));
 vec2 diff=uv-center;float d=length(diff*vec2(1.75,1.));
 vec2 q=uv-.5;
 float e=smoothstep(.41,.64,length(q*vec2(1.05,.96)));
 float focus=smoothstep(.79,1.,uv.y)*2.28+1.19*e+(1.-smoothstep(.0,.28,uv.y))*.58;
 float person=actor(uv);
 float background=1.-smoothstep(.03,.68,person);
 vec3 col=textureLod(view,uv,soft*focus*background).rgb;
 if(burst>.01){
   vec3 blur=vec3(0.);
   for(int i=0;i<6;i++){
    blur+=textureLod(view,uv-diff*.0053*float(i)*burst,0.).rgb;
   }
   col=mix(col,blur/6.,burst*.55*smoothstep(.02,.24,d)*mix(.072,1.,background));
 }
 float lum=dot(col,vec3(.27,.66,.07));
 col=mix(vec3(lum),col,1.04);
 col=mix(col,col*col*(3.-2.*col),.182*strength);
 col*=1.-charge*(.041+.195*smoothstep(.03,.64,length(q)))*vec3(.98,.84,.46);
 col*=1.-vignette*min(1.,dot(q,q)*1.66);
 col+=vec3(.6,.015,.025)*scarlet*dot(q,q)*2.25;
 col+=grain*(hash(floor(uv*vec2(1920.,1080.))+floor(clock*30.)*vec2(6.,9.))-.5);
 col+=flash*vec3(.95,.87,.66)*exp(-d*5.12);
 if(invert>.004){
   vec2 h=diff*vec2(1.7778,1.);
   float z=exp(-d*7.7);
   vec2 split=diff*.021*invert*(1.-smoothstep(.21,.64,d));
   float r=textureLod(view,uv+split,0.).r;
   float b=textureLod(view,uv-split,0.).b;
   col+=vec3(r-col.r,0.,b-col.b)*.56*background;
   col*=1.-.165*invert*(1.-z);
   col+=vec3(1.,.594,.22)*invert*exp(-abs(h.y-.059*h.x)*103.)*z*.82;
   col+=vec3(.34,.54,1.)*invert*exp(-abs(h.x+1.13*h.y)*169.)*z*.42;
 }
 // A brief two-tone contact drawing obtained from the same impact frame.
 if(accent>.001){
   vec2 ray=(uv-vec2(.499,.503))*vec2(1.778,1.);
   float angle=atan(ray.y,ray.x);
   float ink=length(ray);
   float ridge=hash(vec2(floor(angle*153.),.127));
   float flare=pow(max(.0,sin(angle*53.+ridge*23.)),17.);
   float index=smoothstep(.197,.914,ink)*(.267+.83*flare)*ridge;
   float stroke=exp(-abs(ray.y+.124*ray.x+.048)*224.);
   float edge=smoothstep(.397,.832,lum)+.093*step(.91,lum*2.);
   vec3 cut=mix(vec3(.013,.024,.089),vec3(.916,.961,1.),edge);
   cut+=vec3(.622,.123,.258)*index+vec3(1.,.639,.577)*stroke;
   // Project the on-screen beauty pass into the held impact frame, so the
   // actual pose remains legible even when a cut crosses the lens.
   vec2 q1=uv-hero_o;
   float det=hero_u.x*hero_v.y-hero_u.y*hero_v.x;
   if(abs(det)>.00001){
     vec3 pose=pose_uv*vec3(uv,1.);
     vec2 maskuv=pose.xy/max(.000001,pose.z);
     if(min(maskuv.x,maskuv.y)>.0&&max(maskuv.x,maskuv.y)<1.){
       vec4 sprite=texture(portrait,maskuv);
       vec2 texel=vec2(.009,0.);
       float r1=texture(portrait,maskuv-texel).a;
       float r2=texture(portrait,maskuv+texel).a;
       float t1=texture(portrait,maskuv-texel.yx).a;
       float t2=texture(portrait,maskuv+texel.yx).a;
       float outline=max(max(r1,r2),max(t1,t2));
       float rim=1.-min(min(r1,r2),min(t1,t2));
       float top=smoothstep(.746,.995,sprite.b);
       vec3 silhouette=vec3(.006,.004,.029)+vec3(.084,.035,.208)*top;
       silhouette+=vec3(.986,.179,.236)*rim*.541;
       cut=mix(cut,vec3(1.,.897,.739),outline);
       cut=mix(cut,silhouette,smoothstep(.05,.64,sprite.a));
     }
   }
   col=mix(col,cut,.984*accent);
 }
 col=mix(col,col*vec3(.471,.497,.533),clamp(broken*.79,.0,1.));
 col+=prismatic+vec3(.49,.776,.976)*edgeWisp;
 if(countering){
   col=parry_impact(col,recoil,parry.w,person);
   // Restore the exposed face and leading shoulder from the same held pose.
   // The contact patch stays white, with no rectangular overlay.
   if(person>.01){
     vec3 projected=pose_uv*vec3(uv,1.);
     vec2 st=projected.xy/max(.00001,projected.z);
     vec3 pose=textureLod(portrait,st,.0).rgb;
     float protect=smoothstep(.013,.063,length(recoil))*(1.-smoothstep(.11,.455,parry.w));
     float silhouette=smoothstep(.14,.97,person);
     col=mix(col,pose*vec3(.89,.94,1.)+vec3(.005,.025,.046),.87*protect*silhouette);
   }
 }
 // Directional shutter confined to the moving silhouette. Sample into
 // the direction of motion so the wake lies behind the leading edge.
 if(dot(soar_motion.zw,soar_motion.zw)>.0000002){
   vec2 vel=soar_motion.zw;
   vec2 rel=(uv-soar_motion.xy+.36*vel)*vec2(1.77778,1.);
   if(dot(rel,rel)<.042){
     vec3 sweep=vec3(0.);
     float sum=0.;
     float ramp=smoothstep(.002,.019,length(vel*vec2(1.77778,1.)));
     for(int j=1;j<=10;j++){
       float q=float(j)*.10;
       vec2 source=uv+vel*q;
       float mask=actor(source);
       float w=mask*(1.-.81*q);
       sweep+=textureLod(view,source,.0).rgb*w;
       sum+=w;
     }
     float exposure=clamp(.119*sum,0.,.65)*ramp;
     col=mix(col,sweep/max(.001,sum),exposure*mix(1.,.36,person));
   }
 }
 if(entry_weight>.0){
   vec2 arrival_edge=(uv-vec2(.50,.462))*vec2(1.24,.97);
   float arrival_vignette=smoothstep(.158,.745,length(arrival_edge));
   vec3 arrival_cool=vec3(.79,.836,.92);
   vec3 arrival_copper=vec3(1.1,.946,.796);
   vec3 arrival_metal=col*mix(arrival_cool,arrival_copper,smoothstep(.101,.63,dot(col,vec3(.25,.63,.12))));
   col=mix(col,arrival_metal*(1.-arrival_vignette*.56),entry_weight);
 }
 if(crossfade>.0){
   float shade=smoothstep(.0,1.,crossfade+.42*(uv.x-.5)*sin(3.14159*crossfade));
   col=mix(col,vec3(.008,.013,.024),shade);
 }
 COLOR=vec4(col,1.);
}
