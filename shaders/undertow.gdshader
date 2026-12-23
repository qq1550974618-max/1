shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
#include "res://shaders/shade_tree.gdshaderinc"
instance uniform float fabric=0.;
uniform bool oath_armour = false;
uniform mat4 mantle_socket = mat4(1.0);
uniform float visor_glow=0.;
uniform bool flight_plumage = false;
uniform float clock;
instance uniform float brace=0.;
instance uniform float locks=0.;
uniform float oath_eye=0.;
uniform float flash;
uniform float radiance;
uniform float vanish;
uniform float fracture;
uniform float salute=-1.;
uniform float last_light;
uniform vec3 last_center;
uniform float answer_time=-1.;
uniform bool answer_core=false;
uniform vec3 fx_focus_a;
uniform vec3 fx_focus_b;
uniform vec3 fx_pivot;
uniform float fx_near;
uniform float fx_cast;
uniform float fx_moon;
uniform vec3 strike_origin;
uniform float strike_weight;
uniform float swell;
uniform float blade_heat;
uniform float ignition = 1.0;
uniform float blade_edge;
varying vec3 wp;
varying vec3 wn;
varying vec3 obj;
float hash(vec2 p){return fract(sin(dot(p,vec2(46.75,81.13)))*8742.6218);}
#include "res://shaders/burnished.gdshaderinc"
void vertex(){
 obj=VERTEX;
 vec3 point=VERTEX;
 if(fabric>.0){
   // Bind the upper seam to the backplate, then ease into the free folds.
   float pin=1.-smoothstep(.024,.198,UV.y);
   vec3 rest=vec3(point.x*.958,.842+.96*point.y-.035*pow(abs(2.*UV.x-1.),2.),
                  -.095+.93*point.z-.06*smoothstep(.0,.057,UV.y));
   point=mix(point,(mantle_socket*vec4(rest,1.)).xyz,pin);
   NORMAL=normalize(mix(NORMAL,mat3(mantle_socket)*NORMAL,pin));
   float w=smoothstep(.085,2.38,-point.y)*(1.-pin);
   float sweep=clock*4.54+point.y*3.4+point.x*2.87;
   point.z+=w*(.107*sin(sweep)+.043*sin(1.74*sweep+.53*point.x));
   point.x+=w*(.137*sin(sweep*.721)+.034*sin(9.6*point.x-1.7*clock));
   point.y+=w*(.084*cos(sweep+.62)+.047*sin(clock*7.+2.16*point.y));
 }else if(locks>.0){
   float w=smoothstep(.02,1.,-point.z);
   point.y+=w*.092*sin(5.6*clock+point.z*5.7);
   point.x+=w*.109*cos(4.92*clock+point.z*4.96);
 }
 VERTEX=point;
 wp=(MODEL_MATRIX*vec4(point,1.)).xyz;
 wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
 vec3 n=normalize(wn);
 vec3 v=normalize(CAMERA_POSITION_WORLD-wp);
 if(dot(n,v)<0.)n=-n;
 vec3 key=normalize(vec3(-.72,.86,.534));
 vec3 backlight=normalize(vec3(.67,.86,-.385));
 float tag=COLOR.a;
 vec3 diffuse=pow(max(COLOR.rgb,vec3(.006)),vec3(2.052));
 float sun=dot(n,key)*.5+.5;
 float light=.14+.43*smoothstep(.29,.462,sun)+.45*smoothstep(.56,.744,sun);
 float contour=1.-clamp(abs(dot(n,v)),0.,1.);
 float fresnel=smoothstep(.341,.781,contour);
 float bounce=.193+.807*field(wp);
 float burn=clamp(radiance+vigil,.0,1.);
 float edge=pow(clamp(dot(n,backlight),.0,1.),2.)*(.306+.694*bounce);
 vec3 rust=vec3(1.031,.078,.041);
 vec3 light_warm=sun_fire(wp.x);
 vec3 pale=vec3(.698,.754,1.);
 vec3 fill=ash_ice(wp.x);
 vec3 shade=mix(vec3(.219,.201,.291),vec3(.848,.907,1.162),light);
 vec3 col=diffuse*shade;
 float lit=dot(n,normalize(key+v));
 float rnd0=texture(weather_map,vec2(obj.x*4.5+obj.z*3.691,obj.y*1.21)).r;
 float blade=float(abs(brace-.42)<.004);
 float steelSky=dot(n,normalize(vec3(-.21,.85,.67)));
 float rimW=pow(max(0.,dot(n,normalize(vec3(.4,.8,-.41)))),3.);
 bool blued=oath_armour && blade<.1 && tag>.009 && tag<.202;
 if(blued){
   col=burnished_steel(n,v,wp,obj,tag,bounce,burn,UV);
 }else if(tag>.10&&tag<.29){
   float gold=float(tag>.214);
   float hard=float(tag>.17);
   vec3 tint=mix(pale,vec3(1.,.669,.295),gold);
   float roll=.109+.693*smoothstep(.014,.838,steelSky)+.103*smoothstep(.396,.847,-n.y);
   float reflection=.066*smoothstep(.903,.981,lit)+.084*pow(max(0.,lit),55.);
   float metal=pow(max(.0,dot(n,normalize(vec3(.26,.82,.544)))),28.);
   float skyband=.021*smoothstep(.72,.934,steelSky)+.023*metal;
   float patina=.933+.115*rnd0;
   vec3 bounced=mix(vec3(.176,.165,.229),vec3(.924,.964,.97),.34*light+.758*roll);
   vec3 under=mix(bounced,vec3(.742,.699,.667),hard*.57);
   col=diffuse*under*(.612+.224*roll)*patina;
   float darkEdge=pow(max(0.,dot(n,normalize(vec3(.326,-.541,.728)))),5.);
   col*=1.-.517*darkEdge;
   float line=pow(max(0.,dot(n,normalize(vec3(-.54,.632,.58)))),94.);
   float reflectionSky=clamp(.78*n.y-.344*n.x+.189*n.z,0.,1.);
   float streak=smoothstep(.555,.577,reflectionSky)*(1.-smoothstep(.616,.69,reflectionSky));
   col+=pale*(streak*.026*patina+line*.109);
   col+=tint*(reflection*(.235+.32*hard)+skyband*.656+.038*hard*roll)*patina;
   col=mix(col,col*vec3(.677,.631,.572),gold);
   col+=fresnel*pale*.0127;
   col+=(light_warm*.43+vec3(.78,.443,.26))*edge*(.164+.247*hard);
   col+=vec3(.667,.724,.89)*rimW*(.127+.095*hard);
   col+=vec3(.822,.571,.496)*pow(1.-abs(dot(v,n)),4.)*smoothstep(.4,.86,n.y)*.31;
   if(tag>.143&&tag<.161){
     float arc=dot(n,normalize(vec3(-.27,.747,.619)));
     float seam=.007*(texture(weather_map,vec2(obj.x*5.13+obj.y*2.64,obj.z*3.72+obj.y*.72)).r-.51);
     float sheen=smoothstep(.791,.841,arc+seam)*(1.-smoothstep(.994,1.,arc));
     col+=vec3(.045,.049,.071)*sheen;
     col+=vec3(.34,.395,.44)*pow(max(0.,arc),198.)*(.513+.377*rnd0);
     col*=.52+.56*(1.-smoothstep(.027,.148,obj.y));
   }
   if(blade>.0 && obj.y>.68)col+=vec3(.586,.416,.531)*(.12+.253*abs(dot(n,v))+.187*swell);
 }else if(tag>.29&&tag<.37){
   if(tag>.349){
     col=vec3(1.05,.296,.043)*(.84+burn*1.66);
   }else if(tag>.334){
     col=vec3(.34,.004,.029)*(.588+.734*burn+.67*swell);
   }else{
     col=diffuse*(.711+burn*.736+.089*sin(clock*4.73+wp.y*2.4))+vec3(.118,.011,.008);
   }
 }else if(tag>.39&&tag<.48){
   float fold=0.;
   if(fabric>.0){
     fold=.34*sin(UV.x*10.217-UV.y*2.165+clock*.6)+.08*cos(UV.x*27.+UV.y*2.36);
     float hem=UV.y-.897+.043*cos(UV.x*18.84956);
     float thread=1.-smoothstep(.012,.015,abs(hem));
     diffuse=mix(diffuse,vec3(.438,.159,.036),thread*.82);
     diffuse*=1.-.28*smoothstep(.018,.026,hem);
     diffuse*=.64+.36*smoothstep(.0,.264,UV.y);
   }
   col=diffuse*max(.082,.141+.469*light+.087*rnd0+.65*fold)*mix(vec3(.61,.721,.863),vec3(1.,.807,.925),locks);
   col+=vec3(.138,.015,.014)*edge;
   col+=vec3(.136,.003,.008)*burn;
   col+=vec3(.053,.005,.012)*locks*smoothstep(.135,.816,sun);
   col+=vec3(.113,.014,.024)*fresnel*max(.0,n.y);
 }else if(tag<.10){
   col+=vec3(.01,.011,.016)*smoothstep(.803,.942,sin(94.*obj.x+128.*obj.y)*sin(-92.*obj.x+128.*obj.y));
 }else if(tag>.55){
   float spine=1.-smoothstep(.01,.067,abs(obj.x));
   col=diffuse*shade+vec3(1.,.012,.028)*spine*(.156+swell*.292+burn*.46);
   if(tag>.605)col=vec3(1.,.032,.052)*(.627+.871*burn+1.275*swell);
 }
 col+=taper_light(wp,n)*diffuse*.62;
 if(fabric>.0){col*=.83+.17*sin(7.*UV.x-3.*UV.y+clock*.429);}
 if(!blued){
 col+=fresnel*mix(pale,light_warm,.658)*(.039+.414*max(.0,dot(n,backlight)))*(.476+.522*bounce);
 float lip=smoothstep(.728,.963,contour);
 col+=lip*vec3(1.28,.594,.442)*smoothstep(-.13,.974,dot(n,backlight))*.627;
 col*=vec3(.835,.873,.821);
 if(tag>.1 && tag<.217 && blade<.1){
   float fine=texture(weather_map,vec2(obj.z*1.23+obj.y*.716,obj.y*.772+obj.x*.941)).g;
   float micro=hash(floor(vec2(obj.z*148.+obj.x*121.,obj.y*175.)));
   col*=.858+.204*fine+.106*micro;
   col+=vec3(.019,.023,.036)*smoothstep(.37,.784,n.y)*smoothstep(.368,.72,fine);
 }
 }else{
   col+=vec3(.009,.012,.02)*smoothstep(.72,.95,contour);
   col+=taper_light(wp,n)*.117;
 }
 col+=rust*burn*(.021+.097*edge);
 col*=.674+.324*smoothstep(-1.63,-.48,wp.y-fx_pivot.y);
 col=mix(col,vec3(.009,.008,.018),smoothstep(.846,.997,contour)*.528);
 // Only change exposure. Use the original colour ratios, including the
 // warmth of the scene, and group the small specular lobes into two tones.
 if (!blued) {
   vec3 offset=wp-fx_pivot;
   float high=smoothstep(-.67,.83,offset.y-.14*offset.x);
   float front=smoothstep(-.36,.24,offset.z);
   float large=.45+.18*high+.07*front-.07*offset.x;
   float value=.238*sun+.762*large;
   float penumbra=max(fwidth(value)*.82,.006);
   float band=smoothstep(.519-penumbra,.519+penumbra,value);
   float plane=smoothstep(.674-penumbra,.674+penumbra,value);
   float contour_ink=smoothstep(.809,.949,contour);
   float pigment=max(diffuse.r,max(diffuse.g,diffuse.b));
   float energy=max(col.r,max(col.g,col.b));
   float target=pigment*(.55+.284*band+.06*plane)+.011;
   if(tag<.06)target*=.845;
   if(tag>.10 && tag<.29){
     float trim=float(tag>.171);
     float metal=float(tag>.214);
     target=pigment*(.283+.245*band+.072*plane)+.006+.005*high;
     target=mix(target,pigment*(.391+.192*band+.065*plane),trim);
     target=mix(target,pigment*(.456+.213*band),metal);
     float sweep=dot(n,vec3(-.28,.846,.391));
     float line=smoothstep(.777,.81,sweep)*(1.-smoothstep(.877,.903,sweep));
     target+=line*(.009+.012*high);
     if(tag>.143 && tag<.161){
       float top=smoothstep(.62,.71,dot(n,normalize(vec3(-.29,.7,.616))));
       target+=high*(.013+.071*top);
     }else if(tag<.168)target*=.843;
   }else if(tag>.39 && tag<.48){
     float pleat=fabric>0.?smoothstep(.244,.288,.76*UV.x+.19*UV.y+.12*sun):.72;
     target=pigment*(.166+.119*band+.052*pleat+.144*locks)+.029*locks+.103*burn;
   }else if(tag>.55 || (tag>.29&&tag<.37)){
     target=mix(energy,pigment,.13);
   }
   target*=.88+.12*front;
   target+=.023*smoothstep(.738,.912,dot(n,backlight))*(.25+.75*high);
   target+=burn*(.016+.035*edge);
   if(flight_plumage)target*=1.22;
   target=mix(target,.009,.66*contour_ink);
   // Keep the knight's original lit pigment and metal/cape exposure. Only
   // compress local relief and add a restrained two-step value transition.
   if(oath_armour){
     float relief=clamp(target/max(.002,energy)-1.,-.42,.38);
     col*=1.+.19*relief;
   }else{
     col*=mix(1.,clamp(target/max(.002,energy),.117,3.21),.942);
   }
 }
 // Blackened brass and dyed wool stay quieter than the steel highlights.
 if(oath_armour && blade<.1){
   if(tag>.212 && tag<.29){
     col=col*vec3(.44,.43,.47)+vec3(.019,.016,.021);
     col+=vec3(.042,.029,.021)*smoothstep(.462,.81,steelSky)*(.38+.54*rnd0);
   }else if(tag>.39 && tag<.48){
     float nap=texture(weather_map,obj.xy*vec2(2.276,1.371)+obj.z*.71).g;
     float weft=texture(weather_map,obj.xz*vec2(5.216,1.8)+obj.y*1.34).r;
     float fiber=.814+.194*nap+.157*weft;
     col=(col*vec3(.59,.62,.693)+vec3(.011,.006,.009))*fiber;
   }else if(tag>.515 && tag<.55){
     col=vec3(.026,.012,.011)*(.46+.75*light+.22*rnd0);
   }
 }
 if(oath_armour && visor_glow>.0){
   if(abs(tag-.353)<.002)col+=vec3(3.31,.364,.038)*visor_glow;
   if(blued)col+=vec3(.365,.113,.045)*visor_glow*(.04+.74*rimW+.289*fresnel)*smoothstep(.16,.79,steelSky);
 }
 if(oath_eye>.0 && abs(tag-.353)<.002) col=mix(col,vec3(2.6,3.09,3.42),clamp(oath_eye,.0,1.))*max(1.,oath_eye);
 float d=min(distance(wp,fx_focus_a),distance(wp,fx_focus_b));
 float aim=(1.-smoothstep(.287,.611,d))*brace;
 if(answer_time>=.0){
   float band=1.-smoothstep(.06,.163,abs(d-.087-.563*fract(answer_time*2.)));
   float flare=(.64+.482*band+.109*sin(answer_time*10.042))*aim;
   col+=vec3(1.61,1.79,2.12)*flare+vec3(.39,.443,.582)*fresnel*aim;
 }
 col+=vec3(.032,.016,.009)*aim*fx_cast;
 col*=1.-.22*fx_near-.41*fx_moon;
 col+=vec3(.33,.227,.168)*flash*(.41+.59*fresnel)+vec3(.54,.87,1.04)*strike_weight*exp(-distance(strike_origin,wp)*2.25);
 if (abs(brace-.42)<.004 && obj.y>.72){
   float tooth=.654+.346*sin(obj.y*12.-clock*17.);
   float edge_light=smoothstep(.023,.181,abs(obj.x)+.031*tooth);
   float fillet=.14+.664*edge_light+.227*fresnel;
   col+=vec3(.834,.493,.581)*blade_edge*fillet;
   float tip=smoothstep(2.33,3.261,obj.y);
   float ember_front = 0.62 + ignition*3.07;
   float molten = 1.-smoothstep(ember_front-.28,ember_front+.08,obj.y);
   col+=blade_heat*molten*vec3(1.82,.141,.054)*(.262*fillet+tip*(.72+.284*tooth));
   col+=vec3(2.31,.963,.319)*blade_heat*(1.-smoothstep(.0,.131,abs(obj.y-ember_front)));
 }
 if(oath_armour && salute>0. && salute<1. && (blade>.0 || abs(tag-.353)<.002)){
   float catch_light=sin(salute*3.14159);
   float pass=exp(-abs(obj.y-.54-salute*2.72)*12.);
   col+=vec3(1.27,.462,.137)*catch_light*(blade>.0?pass*.30:.34);
 }
 float dist=distance(last_center,wp);
 float rnd=hash(floor(wp.xy*38.)+floor(wp.z*13.));
 float curl=sin(wp.x*19.66+cos(wp.y*21.)+wp.y*8.+.05*clock);
 float pattern=.155*rnd+.29*(.5+.5*curl)+.55*clamp((wp.y-fx_pivot.y+1.72)*.286,.0,1.);
 if(oath_armour && last_light>0.){
   // A torn diagonal front passes down from the plume to the sabatons.
   // The metal stays dark below the hot seam until that seam reaches it.
   float lifted=clamp((wp.y+.20)/3.92,.0,1.);
   float streak=texture(weather_map,wp.xy*vec2(.716,.391)+wp.z*.228).g;
   pattern=.672*lifted+.178*streak+.092*rnd+.056*(.5+.5*curl);
 }
 float threshold=(1.-pattern)-1.115*vanish;
 if(vanish>.0&&threshold<.0)discard;
 float embers=vanish>.0?1.-smoothstep(.0,.117,threshold):.0;
 col+=vec3(1.98,.586,.14)*(fracture*smoothstep(.941,.989,curl)*.74+embers);
 if(oath_armour && last_light>0.){
   float tip=pow(1.-smoothstep(.0,.039,threshold),2.)*float(vanish>0.);
   float glint=(.091+.238*fresnel+.638*exp(-dist*4.96))*last_light;
   col+=vec3(1.04,.326,.084)*glint+vec3(1.45,1.056,.427)*tip;
 }else{
   col=mix(col,vec3(1.623,.936,.459),clamp(last_light*(.46+.48*fresnel+exp(-3.*dist)),.0,1.));
 }
 ALBEDO=col;
}
