shader_type spatial;
render_mode unshaded, cull_back, fog_disabled;
uniform sampler2D reference:source_color,filter_linear_mipmap,repeat_disable;
uniform float eyelid=0.;
uniform float smile=0.;
uniform float resolve=0.;
uniform float breath=0.;
uniform float look_up=0.;
uniform float hurt=0.;
uniform float glance=0.;
uniform float tint=1.;
varying vec3 local;
varying vec3 observer;
void vertex(){
 local=VERTEX;
 observer=normalize(vec3(MODELVIEW_MATRIX[0].z,MODELVIEW_MATRIX[1].z,MODELVIEW_MATRIX[2].z));
}
void fragment(){
 vec3 n=normalize(NORMAL);
 vec2 paper=vec2(local.x,-local.y-34.1)/.957;
 // Eye corners live in the same object-space chart as the painted face.
 // Eyelid, gaze and expression are local. View angle only hides the far eye.
 float a=abs(observer.x);
 float u=abs(paper.x);
 float x=u, y=paper.y+2.9;
 float light=mix(smoothstep(-.68,.34,n.z+.55*n.y-.2*n.x),.981,smoothstep(25.,58.,local.z)*.92);
 vec3 skin=mix(vec3(.882,.496,.453),vec3(1.,.798,.723),.211+.789*light);
 float blush=exp(-dot(vec2((x-43.)*.061,(y-19.)*.089),vec2((x-43.)*.061,(y-19.)*.089)));
 skin=mix(skin,vec3(1.,.454,.407),blush*.55);
 float hair_shadow=(1.-smoothstep(-32.,-10.,y))*smoothstep(2.,49.,local.z);
 skin*=mix(vec3(1.),vec3(.94,.72,.76),hair_shadow*.95);
 float temple=smoothstep(27.,54.,u)*(1.-smoothstep(-23.,8.,y));
 skin*=mix(vec3(1.),vec3(.89,.669,.717),.55*temple);
 float aj=smoothstep(4.,17.,u);
 float bore=(1.-smoothstep(.55,.82,-sign(local.x)*observer.x))*aj;

 float wing=5.45*smoothstep(2.,14.,y);
 float aa=smoothstep(6.,16.,x)*(1.-smoothstep(50.2-wing,53.6-wing,x))*(1.-smoothstep(16.,23.,y))*
    smoothstep(-25.+max(0.,26.-x)*.68,-19.+max(0.,26.-x)*.72,y);
 // Crop the eyebrow crease of the source painting at the inner canthus.
 float inner=mix(-6.,-16.,smoothstep(13.,27.,x));
 aa*=smoothstep(inner-1.,inner+1.7,y);
 float eyeMask=smoothstep(16.,27.,local.z)*aa*(1.-smoothstep(.58,.78,-sign(local.x)*observer.x)) * smoothstep(4.,12.,u);
 float centre=(1.-smoothstep(1.,7.,u))*(1.-smoothstep(.28,.72,a));
 float faceMask=centre*smoothstep(7.,14.,y)*(1.-smoothstep(22.,29.,y));
 float blink=clamp(eyelid,.0,1.);
 vec2 delta=vec2(-glance*2.75,0.)*(1.-smoothstep(8.,17.,length(vec2(x-31.,y+.6))));
 delta.y+=2.9;
 float eyeShift=look_up*1.93*(1.-smoothstep(8.,15.,length(vec2(x-31.,y+.9))));
 delta.y+=eyeShift;
 // Roll the iris under the upper lash. Keep the lower corner fixed.
 delta.y+=min(blink,.72)*(y-4.)*1.58;
 vec2 sampleUV=UV+mat2(vec2(.9887,-.15),vec2(.15,.9887))*delta/vec2(1536.,1024.);
 vec3 paint=texture(reference,sampleUV).rgb;
 float fade=1.-smoothstep(.32,.76,blink);
 float open=mix(1.,1.-smoothstep(14.,20.,abs(y-5.)),blink);
 vec2 pixel=vec2(1./1536.,1./1024.);
 vec3 blurred=.25*(texture(reference,sampleUV+vec2(pixel.x,0.)).rgb+texture(reference,sampleUV-vec2(pixel.x,0.)).rgb+texture(reference,sampleUV+vec2(0.,pixel.y)).rgb+texture(reference,sampleUV-vec2(0.,pixel.y)).rgb);
 paint=clamp(paint+.34*(paint-blurred),vec3(.007),vec3(1.));
 float lx=x-31.;
 float crease=4.61-.0155*lx*lx-.045*lx;
 float folded=1.-smoothstep(1.28,2.19,abs(y-crease));
 vec3 col=mix(skin,paint,max(faceMask*smoothstep(8.,48.,local.z),eyeMask*fade*open));
 // Keep the painted pupil and specular spot. Add an upper rim and
 // a reflected crescent in the lower iris, in the same local coordinates.
 vec2 iris=vec2(lx-sign(local.x)*glance*2.75,y+eyeShift);
 vec2 irisUV=iris/vec2(10.74,12.56);
 float dI=length(irisUV);
 float irisCover=eyeMask*fade*open*(1.-smoothstep(.81,1.01,dI))*(1.-smoothstep(.0,.36,blink));
 float blue=smoothstep(.006,.088,col.b-col.r);
 float curve=exp(-pow(abs(dI-.788)*9.7,2.))*smoothstep(.18,.63,irisUV.y);
 float gleam=exp(-dot((irisUV-vec2(.365,.34))*vec2(11.,7.),(irisUV-vec2(.365,.34))*vec2(11.,7.)));
 float spoke=sin(29.*atan(irisUV.y,irisUV.x+.000001)+dI*3.2)*.5+.5;
 col*=vec3(1.)-vec3(.32,.24,.117)*irisCover*blue*(1.-smoothstep(-.64,.31,irisUV.y));
 col+=vec3(.144,.272,.311)*irisCover*blue*(curve*(.62+.57*spoke)+gleam*.53);
 vec2 star=irisUV-vec2(-.42*sign(local.x),-.42);
 float point=(1.-smoothstep(.078,.153,length(star)))*irisCover;
 col=mix(col,vec3(.983,.999,1.),point*.89);
 float shut=smoothstep(.32,.785,blink)*bore*smoothstep(9.,19.,local.z);
 float lidBand=1.-smoothstep(12.,18.,abs(lx-1.));
 col=mix(col,vec3(.863,.43,.411),shut*lidBand*.29*exp(-.032*(y-crease+4.)*(y-crease+4.)));
 col=mix(col,vec3(.045,.012,.023),shut*folded*lidBand);
 float tail=smoothstep(11.,14.,lx)*(1.-smoothstep(16.,20.,lx));
 col=mix(col,vec3(.061,.021,.03),shut*tail*(1.-smoothstep(.35,1.49,abs(y-crease-.36*(lx-12.)))));
 // One tapered lash, projected by the eyelid surface.
 float ex=(x-31.)/1.445;
 float lin=-13.74+.027*ex*ex-.022*ex;
 float outer=smoothstep(8.,19.,ex);
 float arch=mix(lin,-8.39-.147*(ex-12.),outer);
 float thick=mix(1.62,2.77,smoothstep(-9.,10.,ex))*(1.-smoothstep(11.8,21.95,ex));
 float corner=smoothstep(8.2,12.5,ex)*(1.-smoothstep(12.,20.7,ex));
 float rootDepth=1.56*corner;
 float aaLash=clamp(.47*fwidth(y-arch),.53,1.46);
 float distEdge=abs(y-arch-rootDepth*.5)-thick-rootDepth*.5;
 float wing2=(1.-smoothstep(-aaLash,aaLash,distEdge))*smoothstep(-10.,-6.,ex)*(1.-smoothstep(20.9,22.7,ex));
 float lashGate=(1.-smoothstep(.58,.78,-sign(local.x)*observer.x))*smoothstep(7.,13.,local.z)*smoothstep(9.,18.,u);
 col=mix(col,vec3(.038,.009,.018),wing2*fade*lashGate*.97*smoothstep(10.,18.,x));
 float split_tip=smoothstep(8.6,10.7,ex)*(1.-smoothstep(12.8,16.2,ex));
 float extra_lash=1.-smoothstep(.32,1.1,abs(y-arch+.72*(ex-7.5)));
 col=mix(col,vec3(.051,.015,.019),.93*split_tip*extra_lash*lashGate*fade);
 float lower_light=exp(-.643*(y-12.27)*(y-12.27))*smoothstep(.17,.87,dI)*(1.-smoothstep(8.,18.,abs(lx)));
 col=mix(col,vec3(.977,.553,.507),.217*lower_light*fade*eyeMask);
 float brow=abs(y+30.+resolve*.36*(x-32.)+breath*1.56-.010*(x-29.)*(x-29.)-.142*(x-29.));
 col=mix(col,vec3(.285,.128,.167),.79*smoothstep(16.,25.,x)*(1.-smoothstep(44.,53.,x))*(1.-smoothstep(.62,1.34,brow))*step(21.,local.z)*bore);
 float sideface=smoothstep(.49,.986,a);
 float dx=paper.x-sign(observer.x)*10.8*sideface;
 float lip=paper.y-36.11-sideface*.42+.032*smile*dx*dx-.028*sideface*dx*sign(observer.x);
 float cheek=exp(-pow(abs(local.z-46.)*.049,2.)-pow(abs(local.y+51.)*.095,2.));
 col=mix(col,vec3(.98,.436,.389),.523*cheek*sideface);
 float underjaw=smoothstep(67.,91.,-local.y)*(1.-smoothstep(42.,76.,local.z));
 col*=mix(vec3(1.),vec3(.929,.788,.814),underjaw*.636);
 float mask=(1.-smoothstep(.0,.18,max(eyeMask,faceMask)))*smoothstep(.711,.841,col.r);
 float plane=.5*n.x+.49*n.y+.56*n.z;
 float step_width=max(.019,.76*fwidth(plane));
 float lit=smoothstep(-.04-step_width,-.04+step_width,plane);
 col*=mix(1.,(.855+.126*lit)/max(.71,col.r),mask*.79);
 float opening=mix(3.5-.65*sideface-smile,1.19,resolve)+breath*1.91;
 lip-=resolve*.013*dx*dx;
 float dist=length(vec2(dx/(4.14+smile*2.72+sideface*.52+resolve*1.41),lip/(opening-sideface*.28)));
 vec3 mouth=mix(vec3(.41,.068,.086),vec3(1.,.496,.44),smoothstep(-2.,1.33,lip));
 mouth=mix(mouth,vec3(.36,.058,.101),.446*smoothstep(.61,.94,dist));
 col=mix(col,mouth,(1.-smoothstep(.81,1.18,dist))*smoothstep(51.,63.,local.z));
  float rim=1.-smoothstep(.009,.058,abs(dot(n,VIEW)));
 col=mix(col,vec3(.53,.234,.221),rim*.18);
 ALBEDO=mix(col*tint,vec3(1.36,1.22,1.02),hurt);
 // Orthographic relief. R = depth along camera axis, GB = view normal XY.
 if(CAMERA_VISIBLE_LAYERS==12u) {
    vec3 rel_n=normalize(NORMAL);
    if(rel_n.z<.0)rel_n=-rel_n;
    ALBEDO=vec3(clamp(.5+(VERTEX.z+4.)*.32,.01,.99),rel_n.xy*.5+.5);
 }
}
