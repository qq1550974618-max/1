// Tempered dark steel. Keep value changes on the cut planes, with an
// occluded seat for each attached plate and a hand-polished returned edge.
instance uniform float plate_part=0.;
vec3 burnished_steel(vec3 n,vec3 eye,vec3 p,vec3 local,float tag,float daylight,float fire,vec2 uv){
 float rim=1.-clamp(dot(n,eye),0.,1.);
 float covered=float(tag<.085);
 float mail=float(tag<.031);
 float crest=float(tag>.115 && tag<.128);
 float flange=float(tag>.17 && tag<.197);
 float nick=float(tag>.193 && tag<.197);
 float skirt=float(tag>.127 && tag<.139);
 float seat=1.;
 float rolled=0.;
 // A lower rim turns slightly upwards into the light. The return is
 // blackened, including when the plate faces the setting sun.
 if(plate_part==1. || plate_part==6. || plate_part==7. || plate_part==8.){
   seat=.52+.48*smoothstep(.04,.53,uv.y);
   rolled=smoothstep(.70,.89,uv.y)*(1.-smoothstep(.91,.99,uv.y));
   seat*=1.-.69*smoothstep(.93,1.,uv.y);
 }else if(plate_part==2.){
   seat=.73+.27*smoothstep(.016,.19,local.y);
 }else if(plate_part==3.){
   seat=.58+.42*smoothstep(.19,.452,local.y);
   seat*=1.-.39*smoothstep(.68,.86,local.y)*(1.-smoothstep(.85,.917,local.y));
 }else if(plate_part==4.){
   seat=.51+.49*smoothstep(.129,.313,local.y);
 }else if(plate_part==5.){
   seat=.56+.44*smoothstep(-.227,.103,local.y);
 }
 vec2 plane=vec2(.84*local.x+.73*local.z,.93*local.y+.17*local.z-.28*local.x);
 vec3 roll=texture(weather_map,plane*vec2(.78,1.9)).rgb;
 vec3 temper=texture(weather_map,plane*vec2(2.36,7.51)+roll.gr*.16).rgb;
 float brush=texture(weather_map,plane*vec2(5.2,26.1)+.19*roll.rb).r;
 float streak=.47*roll.g+.33*temper.r+.20*brush;
 float tooth=(streak-.50);
 float chisel=texture(weather_map,vec2(plane.x*3.8,plane.y*6.47)+roll.bb*.19).r;
 float dirt=smoothstep(.093,.36,abs(chisel-.51));
 tooth+=.17*(chisel-.5);
 float key=dot(n,normalize(vec3(-.52,.74,.48)));
 float face=smoothstep(-.36,.71,key+.11*tooth);
 float plane2=smoothstep(.32,.374,key+.143*tooth);
 face=mix(face,plane2,.64);
 float exposed=.76+.24*smoothstep(-1.04,.89,p.y-fx_pivot.y);
 vec3 charcoal=vec3(.0051,.0049,.0076);
 vec3 pale=vec3(.027,.026,.031);
 vec3 iron=mix(charcoal,pale,face);
 iron+=vec3(.006,.004,.002)*smoothstep(-.15,.83,n.x);
 iron*=1.+tooth*.92+.28*(brush-.5)-.28*dirt;
 iron*=1.+.13*crest-.26*skirt;
 // Broken strip of cool sky reflected at the upper bevel and warm
 // grazing light on the opposite rim. No circular gloss lobe.
 vec3 r=reflect(-eye,n);
 float incidence=.68*r.y-.39*r.x+.071*r.z+.055*tooth;
 float aa=min(.13,fwidth(incidence)*.68);
 float band=smoothstep(.334-aa,.466+aa,incidence)*(1.-smoothstep(.482-aa,.665+aa,incidence));
 float roof=smoothstep(.0,.841,incidence);
 float recess=smoothstep(-.21,.58,.56*n.y-.65*n.x+.17*n.z);
 float steel=(.007*roof+.019*band*(.49+.51*recess))*(.64+.41*temper.g+.28*brush);
 vec3 reflected=vec3(.742,.807,.924)*steel;
 float daylight_edge=smoothstep(.33,.87,n.x*.65+n.y*.53-.321*n.z);
 float warm_rim=pow(rim,2.)*(.21+.79*smoothstep(-.17,.46,n.y+.53*n.x));
 float east=smoothstep(.441,.765,r.x*.43+r.y*.73-.17*r.z+.11*tooth);
 float edge=clamp(flange*.87+.15*rolled+.071*crest,.0,1.);
 if(plate_part==7. || plate_part==1. || plate_part==3. || plate_part==8.){
   // Narrow burnished return. Keep it sub-pixel stable at playing distance.
   float lip=abs(uv.y-.886);
   float px=clamp(.49*fwidth(uv.y),.006,.11);
   float bevel=(1.-smoothstep(.012,.012+px,lip))*min(1.,.026/px);
   float s=smoothstep(.781,.84,uv.y)*(1.-smoothstep(.838,.864,uv.y));
   if(abs(tag-.152)<.004 || tag<.1)bevel=0.;
   edge=max(edge*.42,bevel);
   seat*=1.-.35*s;
 }
 float polish=clamp(.684+2.74*tooth+.55*(brush-.5),.21,1.11);
 vec3 gold=mix(vec3(1.,.652,.393),vec3(1.,.391,.166),.59*fire);
 reflected+=gold*(.023*east+.072*daylight_edge+.26*warm_rim)*(.58+.42*daylight)*(.95+.473*tooth);
 reflected+=vec3(.134,.137,.161)*rim*rim*max(.0,-n.x);
 reflected+=vec3(.05,.023,.012)*fire*(.22+warm_rim+.41*east);
 vec3 light=mix(vec3(.72,.778,.829),vec3(1.,.786,.621),.18+.66*daylight_edge);
 vec3 rubbed=light*polish*(.058+.185*face+.033*roof+.105*warm_rim);
 rubbed+=light*step(.7,streak)*.059;
 iron+=rubbed*edge+nick*vec3(.075,.062,.055)*polish;
 iron+=vec3(.009,.0057,.0037)*dirt*(1.-brush);
 float alloy_patch=smoothstep(.41,.56,temper.g)-smoothstep(.56,.68,temper.g);
 vec3 tint=vec3(.0055,.0052,.0051);
 iron+=tint*alloy_patch*recess*.76;
 iron+=reflected*(.93+.28*edge)*.78;
 float oxide=1.-covered*.6;
 iron*=mix(oxide,.108,mail);
 if(tag>.197)iron*=.54;
 // A tiny occlusion line under overlapping scales, with metal peeking
 // through along cut edges where the dark finish has worn away.
 if(plate_part==7.)seat*=.82+.18*face;
 return iron*seat*exposed;
}
