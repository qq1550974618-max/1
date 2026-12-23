shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform float time;
uniform vec3 fx_pivot;
uniform vec3 fx_focus_a;
uniform vec3 fx_focus_b;
uniform float fx_near=.0;
uniform float fx_cast=.0;
uniform float fx_moon=.0;
uniform float gather;
uniform float wound;
uniform float answer_time = -1.;
uniform bool answer_core = false;
instance uniform float answer_part = 0.;
uniform vec4 blow = vec4(0.,0.,10.,0.);
uniform float silenced = 0.;
uniform float dying;
uniform float last_light=0.;
uniform vec3 last_center=vec3(0.);
uniform float rage;
uniform float fracture;
uniform float transforming;
uniform float ward;
uniform float pulse;
uniform bool boss;
uniform vec3 enamel :source_color=vec3(.08,.25,.45);
uniform vec3 silk :source_color=vec3(.68,.14,.14);
uniform vec3 sheen :source_color=vec3(.94,.82,.43);
uniform sampler2D mote:repeat_enable,filter_linear_mipmap;
varying vec2 role;
varying vec3 loc;
varying vec3 world;
void vertex(){
 loc=VERTEX;
 role=UV2;
 float m=role.x;
 if(m>11.5&&m<13.5){
   float t=(1.-UV.y);
   VERTEX.xz*=1.+t*.053*sin(6.2831853*UV.x*6.+time*3.6+t);
   VERTEX.y+=t*t*(.044*cos(UV.x*37.699+time*3.1)+sin(UV.x*62.83+time)*.021);
 }
 if((m>7.5&&m<10.5)||m>14.5){
  float d=UV.x*UV.x;
  VERTEX.z+=d*(.079*sin(time*6.-UV.x*5.+role.y*2.13)+.091*gather);
  VERTEX.y+=d*.039*cos(time*6.3+role.y);
 }
 if(m>10.5&&m<11.5){
   float v=UV.x*UV.x;
   VERTEX.z+=v*.045*sin(3.23*time+4.74*VERTEX.x);
   VERTEX.y+=v*.037*cos(3.56*time+VERTEX.z*5.04);
 }
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float pen(float d,float width){return 1.-smoothstep(width,width+max(.003,fwidth(d)*.64),abs(d));}
vec3 moth(vec2 p,float sheet,float l){
 float u=p.x,v=p.y;
 vec2 c=vec2(.715,.391+sheet*.128);
 float rim=min(min(v,1.-v),min(u,1.-u));
 vec3 gold=mix(vec3(.21,.077,.021),vec3(.96,.579,.207),l);
 float el=length((p-c)*vec2(1.11,.79));
 float spot=length((p-vec2(.423,.68))*vec2(1.23,.82));
 float va=abs(fract((v+.127*sin(u*3.7+sheet*.74)-.21*u)*5.75)-.5);
 float vb=abs(fract((v+.313*cos(u*2.08)+.018*sin(v*30.))*2.88)-.5);
 float d=min(va,vb*1.3);
 float hue=smoothstep(.32,.93,u);
 vec3 a=mix(enamel,silk,hue*.74+sheet*.25);
 vec3 b=mix(a,vec3(.009,.008,.029),.33+.34*step(.54,u));
 vec3 col=mix(b,a,l*.76);
 col+=a*.21*smoothstep(.24,.344,d);
 col*=.59+.47*smoothstep(.2,.52,u);
 float veins=pen(d,.036);
 col=mix(col,vec3(.013,.011,.035),veins*.97);
 col+=gold*pen(d-.056,.012)*.24;
 if(el<.173){
    col=vec3(.006,.014,.029);
    col=mix(col,silk*1.4,smoothstep(.107,.165,el));
    col=mix(col,gold,pen(el-.157,.009));
    col+=sheen*.85*pen(el-.081,.012);
    col+=sheen*.96*(1.-smoothstep(.014,.064,el));
    col+=vec3(1.3,.74,.43)*(1.-smoothstep(.008,.033,length(p-c+vec2(.016,.018))));
 }
 if(spot<.102){
   col=mix(vec3(.012,.009,.028),a,step(.068,spot));
   col+=gold*pen(spot-.092,.009);
   col+=sheen*.67*pen(spot-.025,.019);
 }
 if(rim<.133){
   col=mix(vec3(.007,.008,.022),a,.19+.35*l);
   col+=gold*(pen(rim-.113,.006)*.79+.67*pen(rim-.023,.007));
   col+=sheen*.74*pen(rim-.065,.017)*smoothstep(.02,.38,sin(u*49.+v*5.));
 }
 col+=gold*.32*smoothstep(.879,.99,u);
 col+=silk*(.17+.34*pen(d,.024))*gather;
 return col;
}
void fragment(){
 vec3 n=normalize(NORMAL);
 if(n.z<0.)n=-n;
 float lam=dot(n,normalize(vec3(-.48,.82,.44)));
 float l=.14+.25*smoothstep(-.48,-.34,lam)+.39*smoothstep(.023,.121,lam)+.22*smoothstep(.49,.61,lam);
 float spec=dot(n,normalize(vec3(-.3,.56,.67)));
 float edge=abs(dot(n,normalize(VIEW)));
 vec3 ink=vec3(.006,.006,.017);
 vec3 deep=vec3(.013,.012,.041);
 vec3 gold=mix(vec3(.112,.047,.029),vec3(.611,.299,.081),l);
 gold+=vec3(.233,.168,.097)*smoothstep(.72,.862,spec)+vec3(.18,.137,.083)*smoothstep(.897,.988,spec);
 float t=UV.x,h=UV.y;
 float m=role.x;
 float s=role.y;
 if(boss){
   float band=smoothstep(.19,.57,abs(n.x+n.y*.12));
   gold*=vec3(.924,.855,.862)*(.849+.131*band);
   gold+=vec3(.163,.129,.078)*pow(max(.0,spec),35.);
 }
 vec3 col=deep;
 if(m<.5){
   col=mix(ink,enamel*.34,l*l);
   col+=vec3(.113,.141,.184)*.58*step(.89,spec);
 }else if(m<1.5)col=gold;
 else if(m<2.5){
   col=mix(vec3(.227,.176,.218),vec3(.96,.855,.63),l);
   col+=vec3(.12,.17,.25)*smoothstep(.71,.93,lam);
   if(boss){
     float x=abs(loc.x);
     float v=loc.y;
     col=mix(col,vec3(1.063,.965,.882),.352+.211*max(.0,n.y));
     col+=vec3(.115,.09,.143)*smoothstep(.791,.96,edge);
     if(loc.z>.135&&v<.01){
       float flick=pen(x-.15-.477*v-.043*sin(v*23.),.0025)*smoothstep(.031,.081,-v);
       col=mix(col,vec3(.45,.128,.13),.61*flick);
     }
   }
 }else if(m<3.5){
   col=mix(vec3(.31,.013,.027),vec3(1.8,.025,.082),l)*(.91+gather*.9+pulse*.2);
   col+=vec3(.98,.39,.21)*step(.91,spec);
 }else if(m<4.5){
   col=silk*(.31+l*.91);
   col+=silk*max(.0,spec)*.34;
 }else if(m<5.5){
   vec3 gl=mix(sheen,vec3(1.6,.092,.059),rage);
   col=gl*(1.31+.56*pulse+gather*1.6)+vec3(.82,.43,.19)*step(.68,spec);
   if(boss){
      float facet=abs(sin(atan(n.x,n.y)*5.+.7));
      vec3 scarlet=mix(vec3(.243,.002,.029),vec3(1.34,.042,.113),smoothstep(.076,.813,edge));
      col=scarlet*(.7+facet*.36+.23*pulse+1.41*gather);
      col+=vec3(.954,.456,.364)*smoothstep(.831,.922,spec);
      col+=vec3(.48,.138,.093)*pow(max(.0,-n.y),4.);
   }
 }else if(m<6.5)col=ink;
 else if(m<7.5)col=vec3(2.3,1.4,.674)*(.91+1.1*gather);
 else if(m<9.5)col=moth(UV,m>8.5?1.:.0,l);
 else if(m<10.5){
   float e=abs(h-.5)*2.;
   vec3 tone=s<.4?enamel:(s<.7?silk:vec3(.52,.486,.61));
   if(boss){
     // A dark quill carries fine curved barbs. Small, broken catches
     // at the tips replace the long parallel yellow strokes.
     float silk_light=pow(max(.0,dot(n,normalize(vec3(.411,.514,.69)))),6.);
     float ridge=pow(max(.0,1.-e),2.16);
     float barbs=fract(t*23.+e*(1.64+t*1.26)+.15*sin(9.*t));
     float tooth=1.-smoothstep(.014,.154,barbs);
     float soft=1.-smoothstep(.012,.036,fwidth(t));
     float tip=smoothstep(.04,.851,t);
     float exposed=smoothstep(.46,.81,e);
     col=mix(ink,tone,(.34+.67*tip)*(.51+.61*l));
     col*=.72+.26*smoothstep(.44,.58,h);
     col+=vec3(.039,.049,.114)*silk_light*tip;
     col+=tone*(.22*ridge+.13*exposed);
     col*=1.-.234*tooth*soft;
     float quill=pen(h-.5,.014*(1.-t)+.004)*(1.-smoothstep(.61,.973,t));
     col=mix(col,tone*.48+vec3(.073,.055,.099),.62*quill);
     col=mix(col,ink,smoothstep(.849,.986,e));
     float catching=pen(e-.819,.029)*smoothstep(.34,.81,t);
     vec3 rim=mix(vec3(.168,.176,.28),vec3(.494,.277,.161),step(.4,s));
     col+=rim*catching*(.31+.38*l);
     if(s>.401&&s<.683){
       col+=gold*.42*pen(abs(t-.797)+.142*e-.06,.011);
       col+=sheen*.68*pen(t-.795,.017)*pen(e,.148);
     }
     if(s>.7)col+=gold*.29*pen(h-.5,.012)*tip;
     col+=tone*pow(t,3.)*(.491*gather+.46*rage);
   }else{
     col=mix(ink,tone,smoothstep(-.06,1.,t)*(.38+.62*l));
     col*=.78+.31*step(h,.54);
     float strands=fract(t*17.+e*2.22+.35*sin(h*5.31));
     col*=.78+.22*smoothstep(.02,.39,strands);
     if(e>.9||t>.95)col=ink;
     if(e>.758&&e<.82)col=mix(col,gold,.41);
     if(e<.049+.023*(1.-t))col=mix(col,gold,.64);
     col+=gold*pen(abs(t-.79)+e*.071,.016)*.74;
     col+=.81*sheen*pen(abs(t-.658)+e*.121,.016);
     col+=tone*pow(t,3.)*(.74*gather+.44*rage);
   }
 }else if(m<11.5){
   // Velvet over-panels, with a single wine-coloured damask motif.
   float e=abs(h*2.-1.);
   float low=smoothstep(.2,.881,t);
   float sheen1=pow(clamp(1.-abs(h-.308),.0,1.),8.);
   vec3 graphite=mix(vec3(.028,.023,.067),vec3(.061,.072,.149),l);
   col=mix(ink,graphite,.39+.45*low+.161*sheen1);
   col*=.5+.481*(1.-e*e);
   col+=vec3(.026,.024,.076)*sheen1*low;
   float tulip=pen(e*(.34+t*.19)-.092-.151*sin(15.6*t),.012)*smoothstep(.311,.711,t);
   col+=vec3(.096,.017,.054)*tulip*.631;
   col=mix(col,ink,smoothstep(.82,.93,e));
   float trim=pen(e-.796,.025)*smoothstep(.517,.916,t);
   col+=gold*trim*.417;
   float fleur=pen(abs(t-.772)+e*.263-.086,.008);
   col+=gold*fleur*.46;
   col+=sheen*.48*pen(t-.769,.02)*pen(e,.122);
   col+=vec3(.118,.018,.039)*rage*low;
 }else if(m<13.5){
   float fold=.5+.5*cos(t*62.832+sin(h*4.2)*.9);
   col=mix(deep,m<12.5?enamel:silk,l*(.31+fold*.62));
   col*=.57+.34*smoothstep(.07,.16,h);
   float s1=abs(fract(t*10.+.015)-.5);
   float w=.113+.14*(.5-s1);
   if(boss){
      float mesh=sin(53.4*t+5.3*sin(h*10.))*sin(41.1*h);
      col*=.926+.074*mesh;
   }
   col+=gold*pen(h-w,.009)*.681;
   col+=gold*pen(h-.033,.008);
   if(h<.24)col+=gold*.6*pen(abs(h-.149)+.31*s1-.077,.008);
   col+=sheen*.72*pen(h-.138,.026)*pen(s1,.041);
   col+=silk*rage*.34*(1.-h);
 }else{
   col=silk*(.51+1.18*l);
   col+=gold*.41*pen(h-.19,.026);
   col+=gold*.51*pen(h-.81,.026);
 }
 if(boss && rage>.001){
   if(m>14.5){
     float down=abs(h*2.-1.);
     float pearl=.16+.746*smoothstep(.05,.963,t)*(.34+.74*l);
     vec3 sail=mix(vec3(.009,.004,.027),vec3(.293,.016,.068),smoothstep(.066,.612,t)*(.764-.477*down));
     sail=mix(sail,vec3(.516,.612,.817)*pearl,smoothstep(.538,.925,t+.186*sin(7.6*s+down*.92)));
     sail*=.71+.29*pen(.49-l,.34)+.163*cos(h*23.+t*21.+s*43.);
     float seam=pen(t-.733+.067*cos(h*TAU+s*7.),.011);
     float lozenge=pen(abs(t-.672)+.187*down-.071,.016);
     col=sail+.183*seam*gold+.142*lozenge*vec3(1.,.811,.633);
     col+=vec3(.71,.931,1.31)*pen(down-.793,.034)*smoothstep(.283,.773,t)*.48;
     col=mix(col,ink,smoothstep(.891,.99,down));
     if(m>15.5)col=mix(vec3(.28,.069,.118),vec3(1.93,1.794,1.42),smoothstep(.162,.963,t))*(.49+.57*l);
   } else {
     float lapel=smoothstep(.28,.94,h);
     vec3 shade=col;
     if(m<.5)shade+=vec3(.011,.009,.022)*l;
     if(m>.5&&m<1.5)shade=mix(col,vec3(1.144,1.092,1.16)*l,.72);
     if(m>3.5&&m<5.5)shade=col*vec3(1.17,.887,.968)+vec3(.138,.037,.069)*pulse;
     if(m>9.5)shade=col*vec3(.916,.552,1.096)+vec3(.011,.016,.037)*lapel*l;
     col=mix(col,shade,rage);
   }
 }
 if(m<2.5||m>9.5){
   col=mix(vec3(.006,.004,.018),col,smoothstep(.04,.135,edge));
   col+=vec3(.076,.12,.14)*pow(1.-edge,3.)*max(.0,-n.x);
 }
 float e=texture(mote,loc.xy*.72+vec2(s,.38)).g;
 col*=.939+e*.118;
 // Keep the colours laid in by the original mask and wing shader.
 // Compress relief in one scalar channel, before wound and counter lights.
 float altitude=.167*(world.y-fx_pivot.y)-.036*(world.x-fx_pivot.x);
 float value=.56+altitude+.156*lam+.044*(world.z-fx_pivot.z);
 float aa=max(.007,.86*fwidth(value));
 float lit=.44+.31*smoothstep(.485-aa,.485+aa,value)+.136*smoothstep(.758-aa,.758+aa,value);
 float level=max(col.r,max(col.g,col.b));
 float target=level;
 if(m<.5)target=.016+.018*lit;
 else if(m<1.5)target=(.13+.461*lit+.087*rage);
 else if(m<2.5)target=.384+.634*lit;
 else if(m>3.5&&m<4.5)target=dot(silk,vec3(.54,.24,.22))*(.71+lit);
 else if(m>7.5&&m<9.5)target=level*(1.08+.286*(lit-l));
 else if(m>9.5&&m<10.5){
   vec3 chip=s<.4?enamel:(s<.7?silk:vec3(.52,.486,.61));
   target=mix(level,max(chip.r,max(chip.g,chip.b))*(.371+.621*lit),.54);
 }else if(m>11.5&&m<13.5)target=mix(level,max(.022,level/(.523+.77*l))*(.66+.448*lit),.76);
 if(m<2.5||m>9.5)target*=.48+.52*smoothstep(.067,.184,edge);
 col*=mix(1.,clamp(target/max(.002,level),.12,2.86),.87-.35*rage);

 col+=vec3(.002,.001,.003)*rage;
 col+=ward*vec3(.014,.241,.421)*pow(1.-edge,3.);
 if(fracture>.002 || transforming>.002){
   vec2 point=world.xy*2.94+vec2(world.z*.37,.0);
   float crack=abs(sin(2.31*point.x+sin(3.*point.y+.49*point.x)+e*1.09));
   float veins=1.-smoothstep(.008,.081,crack);
   col+=vec3(1.51,.272,.13)*fracture*veins*(.79+.55*e);
   col+=vec3(.443,.259,.176)*transforming*(.074+.33*pow(1.-edge,2.));
 }
 col+=vec3(.286,.118,.053)*wound*wound*(.34+1.-edge);
 col=mix(col,vec3(1.28,.92,.66),wound*wound*.092);
 if(dying>.001 && last_light<=.00001){
    float ash=texture(mote,loc.xy*.83+vec2(s*.6,loc.z*1.29)).r*.79+loc.y*.135+.17-dying*1.23;
    if(ash<.0)discard;
    col+=vec3(2.72,.538,.107)*pen(ash,.042);
 }
// Local pigments for both ranks of the choir. Preserve key and rim
// separation before compressing the brightest reflected values.
 vec3 rel=world-fx_pivot;
 float unit_scale=boss?1.:1.46;
 float panel=smoothstep(.62,1.61,unit_scale*length(rel.xz*vec2(1.,.49)));
 float side_lit=pow(clamp(1.-edge,.0,1.),2.);
 float metal=1.-step(.5,abs(m-1.));
 float porcelain=1.-step(.5,abs(m-2.));
 float jewel=(1.-step(.5,abs(m-5.)))+(1.-step(.5,abs(m-3.)));
 float motif=max(jewel,porcelain);
 float luminance=dot(col,vec3(.263,.631,.106));
 float red=smoothstep(.031,.398,col.r-max(col.g,col.b));
 // The multipliers apply to reflected light, never to transparency.
 vec3 tint=mix(vec3(.878,.926,1.143),vec3(1.14,1.,.846),metal);
 float grey=clamp((boss?.19:.25)+.145*panel+.15*red+.157*metal-.094*motif,.105,.63);
 vec3 paint=mix(max(col,vec3(.001)),tint*luminance,grey);
 float lightest=max(paint.r,max(paint.g,paint.b));
 float response=max(.0,lightest-.16);
 paint*=.165/max(.165,response*(.164+.093*metal+.048*panel)+.165);
 float lift=smoothstep(.008,.078,luminance);
 paint+=vec3(.016,.015,.024)*side_lit*(.69+.31*lift);
 float nearest=min(distance(world,fx_focus_a),distance(world,fx_focus_b));
 float spark=(1.-smoothstep(.069,.612,nearest*unit_scale))*fx_cast;
 float wing_drop=panel*(.128+.23*fx_near+.251*fx_cast);
 paint*=max(.49,1.-wing_drop)*(1.-fx_near*.093);
 paint*=mix(.833,.953,porcelain)*(1.-.091*metal);
 paint+=vec3(.29,.106,.045)*spark*(.71+.29*side_lit);
 paint+=clamp(jewel,.0,1.)*vec3(.116,.034,.023)*(.519+.748*fx_cast);
 // When held in the eclipse, retain the face and contour in the centre
 // of the translucent dial. Resist turning the wings into a black cutout.
 paint*=1.-fx_moon*(.593+.116*panel-.121*motif-.114*side_lit);
 float story=max(dying,smoothstep(.0,.8,max(fracture,transforming)));
 paint=mix(paint,col,.564*story);
 paint+=vec3(.151,.104,.077)*wound*wound;
 // A single field over the complete figure. Its centre follows the actual
 // gem and the same shrinking edge crosses overlapping feathers and metal.
 if(boss && last_light>.00001){
    vec3 offset=world-last_center;
    vec2 plane=offset.xy+offset.z*vec2(.61,-.47);
    float wide=texture(mote,plane*.76+vec2(.094,-.041)*time).r;
    float fine=texture(mote,plane*3.52+vec2(.171,.083)*time).r;
    float grain=.73*wide+.27*fine;
    float radius=length(offset*vec3(.326,.406,.287));
    float inside=clamp(1.-radius*.834+.095*offset.y+(grain-.51)*.419,.012,.943);
    float cut=inside-dying;
    if(dying>.001 && cut<.0)discard;
    float heat=1.-smoothstep(last_light*1.44-.318,last_light*1.44+.127,radius+.081*(.51-grain));
    float lip=(1.-smoothstep(.0,.082,cut))*smoothstep(.0,.049,dying);
    float silk_light=clamp(.081+.186*grain+.316*side_lit+.164*motif+.241*lift,.27,1.);
    vec3 pearl=mix(vec3(.62,.718,.94),vec3(1.,.87,.632),.43*metal+.48*grain+.081*motif);
    paint=mix(paint,pearl*silk_light,min(.72,heat*.585+.115*last_light));
    paint+=vec3(1.03,.961,.822)*(.067*heat+.162*side_lit*last_light+lip*1.184);
    paint+=vec3(.93,.969,1.)*(.102*grain+.54*jewel)*last_light;
 }
 // The warning travels on the sculpted metal. Only the named surfaces
 // participate, so openings between fingers and the face stay unobstructed.
 if (answer_time >= 0. && answer_part > .5) {
    bool dive = answer_part < 2.5;
    if (dive == answer_core) {
       float at=answer_time;
       float pulse0=1.-smoothstep(.041,.244,at);
       float pulse1=smoothstep(.58,.824,at)*(1.-.47*smoothstep(.906,1.,at));
       float flash=max(pulse0,pulse1);
       float progress=at < .48 ? smoothstep(.0,.36,at) : smoothstep(.54,.946,at);
       float travel=0.;
       float accent=1.;
       float wire=max(metal,jewel);
       if(answer_part>5.5) {
          // The crest is visible in profile even when the palms overlap.
          // Trace only the four inner vanes and leave the flight feathers alone.
          if (m>9.5 && m<10.5 && s>.74) {
             float across=abs(h-.5)*2.;
             float bevel=pen(across-.81,.032);
             float spine=pen(across,.061);
             float lane=t+.23*(s-.76)/.112-.11*across;
             float wave=1.-smoothstep(.029,.204,abs(lane-(1.46-1.84*progress)));
             float flick=1.-smoothstep(.004,.071,abs(lane-(1.46-1.84*progress)));
             float marks=max(spine*.82,bevel)*(1.-smoothstep(.93,.994,t));
             float weight=smoothstep(.06,.34,t)*(1.-.46*smoothstep(.825,.994,t));
             float lines=marks*(.44+.83*flash+.37*wave)+(.77*wave+.38*flick)*(.88-.46*across);
             paint=mix(paint,paint*vec3(.64,.76,.92)+vec3(.072,.119,.211)*(.21+flash)*weight,.72);
             paint+=weight*lines*vec3(.81,.942,1.)*(1.-fx_moon);
          }
       } else {
          if (dive) {
             // Flash the tall cut facets and trace the two existing gilded ribs.
             travel=.5-loc.y*1.83+abs(loc.x)*.54;
             if(answer_part<1.5) {
                accent=(1.-smoothstep(.18,.39,abs(loc.y)))*smoothstep(.01,.18,loc.z);
                accent*=max(.97*wire,.21*(1.-smoothstep(.16,.36,abs(loc.x))));
             } else {
                wire=max(wire,step(6.5,m));
                accent=m>4.5 && m<5.5?.67:1.;
             }
          } else {
             // A single stroke runs from shoulder filigree through the
             // gauntlet to the split talons. The feather vanes stay dark.
             float x=abs(loc.x);
             if (answer_part<3.5) {
                travel=.27*x/.413;
                accent=.75*metal+.21;
             } else if(answer_part<4.5) {
                travel=.27+.48*x/.401-.17*loc.y;
                accent=m>7.5 ? (.18+.74*pen(h-.5,.047)+.28*side_lit)*smoothstep(-.52,-.06,loc.y) : 1.-.52*jewel;
             } else {
                travel=.75+.25*x/.224;
                wire=max(wire,step(1.5,m));
                accent=.21+.79*wire;
             }
          }
          float delta=abs(travel-(-.25+1.54*progress));
          float sweep=1.-smoothstep(.031,.159,delta);
          float line=1.-smoothstep(.008,.044,delta);
          float contour=1.-smoothstep(.067,.459,edge);
          float chip=smoothstep(.40,.91,spec+.23*n.x);
          float facets=.028+.23*l+.32*chip+.57*contour;
          float incise=wire*(.17+.31*flash)+.13*side_lit;
          float white=(.33+.62*flash)*facets+incise+(.37+.24*flash)*sweep+.55*line;
          white*=.43+.57*smoothstep(.029,.126,edge);
          vec3 silver=mix(vec3(.31,.588,.864),vec3(.99,.993,1.),smoothstep(.02,.72,white));
          vec3 highlight=paint*.172+silver*white;
          paint=mix(paint,highlight,min(1.,accent)*(1.-fx_moon));
       }
    }
 }
 paint*=1.-silenced*vec3(.174,.099,.038);
 if (blow.z<.20) {
    float d=distance(world.xy,blow.xy);
    float band=1.-smoothstep(.027,.215,abs(d-4.4*blow.z));
    float focus=exp(-2.72*d*d)+.32*band;
    paint+=vec3(1.,.88,.71)*focus*min(blow.w,1.31)*exp(-blow.z*19.);
 }
 ALBEDO=max(vec3(.002,.003,.009),paint);
}
