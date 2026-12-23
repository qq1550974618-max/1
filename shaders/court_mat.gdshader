shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
#include "res://shaders/shade_tree.gdshaderinc"
#include "res://shaders/refraction.gdshaderinc"
#include "res://shaders/courtyard_air.gdshaderinc"
// 0 carved granite, 1 iron, 2 gilt, 3 glowing windows, 4 slate roofs,
// 5 bark, 6 leaves, 7 candle glass, 8 lichen, 9 cloth, 10 dormant leaves.
uniform bool prior_court=false;
uniform sampler2D coping: source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform int substance=0;
uniform vec4 swirl;
varying vec3 point;
varying vec3 norm;
varying vec4 tint;
varying float seed;
void vertex(){
 vec3 v=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float k=dusk_time+v.z*.74+v.x*.3;
 if(substance==6 || substance==8){
  if(prior_court){
   float length_factor=UV.y;
   float wind=(.34+.64*length_factor)*(sin(k*1.4)+.48*sin(k*2.193+v.y*1.117));
   vec3 drift=vec3(.089,.028,.046)*wind+.022*vec3(.5,1.,.4)*sin(3.47*k+v.x*3.+v.y*4.)*length_factor;
   float flight=sin(.93*dusk_time+v.x*.434+v.z*.28+v.y*.079);
   vec3 sway=vec3(.034,.011,.014)*flight+vec3(.012,.007,.006)*wind*length_factor;
   v+=mix(drift,sway,depth_grade);
  }else{
   // A broad lateral gust travels through each branch. Keep roots and the
  // ground line still, including during parallax. Fine tips catch up last.
  float tip=smoothstep(.04,1.,UV.y);
  float branch=dusk_time*.84+.358*v.x+.129*v.z;
  float bend=.032*sin(branch)+.017*sin(.59*branch+.31*v.y+.69);
  float flick=.014*sin(1.42*branch+v.x*.53+1.26*v.y);
  float near_camera=smoothstep(3.1,7.,v.z);
  v.x+=mix(1.,.67,near_camera)*(bend*(.29+.64*tip)+flick*tip);
  }
 }else if(substance==13||substance==14){
   float high=UV.x>.91?1.:UV.y*UV.y;
   float sway=.087*sin(v.x*.755+v.z*.447+k*1.324)+.038*sin(k*2.76+v.z*.411);
  if(prior_court){
   v+=vec3(1.,-.29,.23)*high*(.067+sway*.627);
  }else{
   v.x+=high*(.047+sway*.48);
  }
 }else if(substance==9){
   float narrow=1.-step(.7,COLOR.a);
   float ripple=sin(k*1.144+UV.y*6.15+UV.x*.73)*UV.y;
   vec3 cloth=vec3(.191,.034,.162)*ripple+.027*sin(v.y*9.+v.x*6.+k*2.17)*UV.y;
   v+=mix(cloth,vec3(.096,.021,.079)*ripple+vec3(.053,.0,.016)*sin(k*.74)*UV.y,narrow);
 }
 if((substance==6||substance==8||substance==9||substance==13||substance==14)&&swirl.z>.004){
   float strength=clamp(swirl.z,0.,1.8)*exp(-length((v-swirl.xyz*vec3(1.,1.,0.))*vec3(.34,.53,.19)));
   float flex=(substance==9?.85:.36)*UV.y;
  if(prior_court){
   v+=vec3(swirl.w,-.33,.19)*flex*strength;
  }else{
   v+=vec3(swirl.w,substance==9?-.22:.0,.0)*flex*strength;
  }
 }
 // During a camera push, lens-plane vegetation slips away from the fight.
 if(v.z>4.83){
   // The leaf fans use a 6.84 m lower limit. Curve slim foreground
   // offshoots up into those fans instead of leaving bare crossed sticks.
   if(substance==5 && v.y>3.7){
     float edge=6.84+.19*sin(v.x);
     float raise=max(0.,edge-v.y);
     v.y+=raise*.884*smoothstep(6.1,8.3,v.z)*depth_grade;
   }
   float push=1.-smoothstep(13.6,20.27,CAMERA_POSITION_WORLD.z);
   v.y+=push*(v.y>4.3?2.612:-2.418);
 }
 point=v;
 seed=MODEL_MATRIX[3].x*.77+MODEL_MATRIX[3].y*.484;
 tint=COLOR;
 norm=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(v,1.);
}
float marble(vec2 v){return texture(weather_map,v).g;}
void fragment(){
 vec3 p=point;
 vec3 n=normalize(norm);
 vec3 eye=normalize(CAMERA_POSITION_WORLD-p);
 if(dot(n,eye)<0.)n=-n;
 vec2 st=vec2(p.x-.413*p.z,p.y+.311*p.z);
 float r=marble(st*.115+12.);
 float grains=texture(weather_map,st*.673).r;
 float tooth=texture(weather_map,st*2.13).b;
 float flecks=marble(st*4.93);
 float f=mix(r,grains,.69);
 float height=smoothstep(-.48,2.31,p.y);
 float camx=CAMERA_POSITION_WORLD.x;
 vec3 coal=pow(max(tint.rgb,vec3(.018)),vec3(2.14));
 float ao=.47+.51*height;
 float sun=1.;
 vec3 diff=normalize(SOL);
 if(p.z>-26.)sun=field(p);
 float spec=.0;
 float back=pow(1.-max(0.,dot(eye,n)),2.);
 float face=max(.0,dot(n,diff));
 float hemi=.35+.46*n.y+.29*max(.0,n.z);
 vec3 ambient=ash_ice(camx)*(.217+.432*max(.0,hemi));
 vec3 lamp=vec3(.0);
 if(p.z>-10.&&p.y<10.)lamp=taper_light(p,n);
 vec3 amber=sun_fire(camx);
 float weather=.64+.35*f+.155*tooth+.139*flecks;
 vec3 local=vec3(.0);
 if(substance==0||substance==4){
   // Broken joints, limestone water marks and edge bruising.
   float course=(p.y+.009*(tooth-.5)+.008*(grains-.5))*(substance==0?2.61:5.21);
   float row=floor(course);
   vec2 s=vec2((p.x-p.z+.013*grains)*(substance==0?.96:2.34)+row*.46+.17*sin(row*3.),course);
   vec2 edge=abs(fract(s)-.5);
   float seam=max(edge.x,edge.y);
   float grout=smoothstep(.476,.507,seam);
   float frost=smoothstep(.432,.484,seam)*(.37+.81*flecks);
   float salt=smoothstep(.42,.72,.42*tooth+.36*r+.22*grains);
   float rock=fract(sin(dot(floor(s),vec2(59.56,1.29)))*335.77);
   float block=1.+.186*(rock-.5)+.146*frost-.55*grout;
   float moss=smoothstep(.613,.709,.57*r+.38*grains+.18*tooth-.03*tint.r-.13*height);
   coal=mix(coal,vec3(.048,.072,.031),.581*moss);
   coal*=block*(.527+.467*grains+.253*flecks+.372*salt);
   weather*=.821+.252*r+.106*tooth;
   spec=.026+.13*salt*salt;
   if(substance==4)coal*=.822;
 }else if(substance==1||substance==2){
   spec=substance==1?.28:.84;
   weather*=.76+.37*tooth+.212*grains;
   local+=coal*back*.24;
 }else if(substance==3||substance==7){
   float flicker=.92+.06*sin(5.19*dusk_time+seed)+.061*sin(8.21*dusk_time+seed*17.);
   local=coal*(substance==3?.431:2.16)*flicker*(.674+.416*grains);
   if(substance==7)local+=vec3(.29,.09,.014)*(.57+flicker*.35);
   ao=1.;
	}else if(substance==5){
		// The same washes run across neighbouring limbs. U only turns the
		// grain, it never lights an entire cylindrical cross section.
		float broad=marble(vec2(st.x*.168+.036*grains,st.y*.108));
		float stem=st.x*.81+.108*sin(p.y*.945+st.x*.7)+.188*broad;
		float brush=texture(weather_map,vec2(stem*.67+grains*.009,st.y*.143)).r;
		float tooth_bark=marble(vec2(stem*2.31+brush*.096,st.y*.313));
		float cleft=smoothstep(.53,.71,tooth_bark+.023*sin(UV.x*25.13+UV.y))*(1.-smoothstep(.37,.71,brush));
		float feather=smoothstep(.372,.76,.28*r+.51*brush+.21*grains);
		float shelf=smoothstep(.4,.7,.72*broad+.28*f);
		float pool=smoothstep(.09,.96,sun);
		float rim_lit=smoothstep(.22,.82,dot(n,diff));
		float deep=smoothstep(4.1,12.5,-p.z);
		coal=mix(coal,vec3(.061,.042,.044),.62);
		coal*=mix(vec3(.67,.75,.89),vec3(1.08,.994,.92),shelf)*(.747+.26*feather+.146*brush-.193*cleft);
		ambient=ash_ice(camx)*(.377+.146*broad+.119*feather);
		sun=.034+.66*pool;
		face=.049+.214*shelf+.084*rim_lit*(1.-deep);
		weather=.84+.16*brush+.078*f;
		vec3 bark_wash=mix(vec3(.006,.008,.013),vec3(.028,.023,.021),feather);
		local+=bark_wash*(.14+.46*pool)*(.611+.577*shelf);
		local+=vec3(.033,.031,.016)*smoothstep(.57,.83,grains*.54+broad*.46)*smoothstep(.28,.82,n.y)*(.44+.36*sun);
		lamp*=.57;
		back*=.1;
		float notch=marble(vec2(sin(UV.x*6.283+UV.y*.46)*2.74+.27*brush,UV.y*.073));
		float roots=smoothstep(.245,.653,notch*.628+tooth_bark*.372);
		float compass=smoothstep(-.34,.84,n.x*.43+n.y*.57+brush*.34);
		float scars=smoothstep(.57,.736,grains*.37+notch*.31+tooth_bark*.32);
		vec3 aged=mix(vec3(.003,.006,.011),vec3(.021,.012,.009),roots);
		local+=aged*(.43+.83*pool)*(.272+compass)*(.3+.85*roots+.78*scars)*(1.-deep*.646);
		spec=.0;
	}else if(substance==6||substance==8||substance==10){
		// Think in clumps first. A few exposed leaves get broken edges.
		float deep=smoothstep(4.,12.7,-p.z);
		float tufts=marble(st*vec2(.118,.19)+vec2(grains*.019,r*.034));
		float paint=.61*tufts+.24*grains+.15*r;
		float wash=smoothstep(.28,.744,paint);
		float flank=smoothstep(.29,.84,sun*.44+paint*.56);
		float edge_leaf=smoothstep(.51,.78,.46*grains+.31*tooth+.23*tufts);
		float leaf=1.-smoothstep(.009,.091,abs(UV.x-.5+.043*sin(UV.y*4.44)));
		float rib=leaf*smoothstep(.04,.36,UV.y)*(1.-smoothstep(.5,.945,UV.y));
		float thick=1.-smoothstep(.06,.37,-dot(n,diff));
		weather=.713+.237*wash+.122*grains+.084*edge_leaf;
		back*=.12;
		lamp*=.51;
		if(substance==6){
			float fall=smoothstep(.026,.20,coal.r-coal.g);
			vec3 wine=mix(vec3(.064,.066,.039),vec3(.182,.035,.019),fall);
			vec3 mids=mix(wine,coal,.62+.15*edge_leaf);
			// Break up the uniform orange of a backlit crown with wine and ochre.
			coal=mix(mids,vec3(.314,.083,.022),fall*flank*edge_leaf*.32);
			coal=coal*vec3(.907,.956,1.028)+vec3(.007,.0049,.0057);
			ambient=ash_ice(camx)*(.269+.214*wash);
			face=.051+.162*wash+.099*edge_leaf+.036*thick;
			sun=(.196+.64*flank)*(.973-.22*deep);
			local=coal*amber*sun*(.193+.042*rib+.217*edge_leaf+.116*flank);
			local+=vec3(.011,.005,.003)*fall*(.25+flank);
		}else{
			// Smaller ivy along the walk holds a cooler reflected half tone.
			coal=mix(coal,vec3(.046,.052,.026),.131);
			ambient=ash_ice(camx)*(.297+.167*wash);
			face=.108+.19*flank+.092*thick;
			local=coal*amber*sun*(.198+.051*rib+.132*edge_leaf);
			sun=.044+.674*sun;
		}
 }else if(substance==11){
   // Fractured slate, dark wet edges and lichen above the splash line.
   float warp=.181*grains+.072*tooth;
   vec2 xy=vec2(p.x-p.z*.781,p.y+.167*p.x+.082*p.z);
   float cuts=marble(vec2(.218,1.147)*xy+warp);
   float score=texture(weather_map,vec2(.814,5.11)*xy+vec2(warp,.123*cuts)).b;
   float fault=marble(vec2(1.172,.221)*xy+vec2(.219*cuts,.117*warp));
   float band=sin(19.407*xy.y+cuts*6.393+2.976*fault+.397*score);
   float strip=smoothstep(.694,.992,band)*.121;
   float seam=smoothstep(.874,.964,band)*smoothstep(.374,.606,fault);
   float darkline=smoothstep(.664,.765,score)*.248;
   float oxidation=smoothstep(.466,.826,cuts*.39+r*.467+.407*grains-.04);
   coal=mix(coal,coal*vec3(1.17,.866,.72),oxidation);
   float moss=smoothstep(.523,.677,r*.32+.439*cuts+.239*tooth+(max(.0,n.y)-.14)*.214);
   coal=mix(coal,vec3(.084,.128,.043)*(.313+1.273*grains+.23*tooth),moss*.889);
   float slick=1.-smoothstep(-1.748,.731+.45*grains,p.y);
   weather*=(.428+.551*score+.336*grains+.355*fault+strip-.46*seam-darkline)*(.68+.542*flecks);
   coal*=.771+.241*cuts-.384*slick;
   spec=(.101+.428*slick)*(.22+tooth*.889)*(1.-.913*moss);
   local+=vec3(.009,.021,.025)*slick*grains;
 }else if(substance==12){
   float tree=smoothstep(.366,.712,(.156*grains+.672*r+.27*tooth+.267*n.y));
   coal=mix(coal*.692,coal*vec3(.453,.691,.548),tree);
   weather*=.471+.427*tooth+.481*grains;
   sun*=.579+.41*r;
	}else if(substance==13||substance==14){
		// Pigment mass at the base, a handful of lit seed heads above.
		float tip=smoothstep(.02,.965,UV.y);
		float head=smoothstep(.915,.955,UV.x);
		float group=marble(vec2(p.x*.122,p.y*.214)+vec2(grains*.018,.11));
		float fan=smoothstep(.36,.746,group*.68+.24*grains+.08*r);
		float grass_patch=smoothstep(.23,.75,.466*group+.43*sun+.104*tooth);
		coal=mix(coal,vec3(.177,.112,.054),head*(.25+.192*grass_patch));
  if(prior_court){
		coal*=.453+.61*tip;
		sun=.079+.52*grass_patch;
  }else{
		coal*=.39+.39*tip;
		sun=.071+.32*grass_patch;
  }
		face=.163+.211*fan+.074*tip;
		ambient=ash_ice(camx)*(.342+.095*group);
		weather=.787+.192*fan+.08*tooth;
  if(prior_court){
		lamp=min(lamp,vec3(.74,.451,.261))*(.517+.071*grass_patch);
		local+=coal*amber*(.141+.233*grass_patch)*(.059+.213*tip+.094*fan);
  }else{
		lamp=min(lamp,vec3(.49,.26,.14))*(.36+.071*grass_patch);
		local+=coal*amber*(.141+.233*grass_patch)*(.036+.115*tip+.082*fan);
  }
		local+=vec3(.0081,.0102,.012)*(.517+.57*tip);
		back*=.15;
		spec=.001;
	}else if(substance==15){
		vec3 hub=p-mill_center;
		float radius=length(hub.xy);
		float ring=1.-smoothstep(.93,1.54,abs(hub.z));
		ring*=1.-smoothstep(3.22,3.65,radius);
		float lip=glade(p.x,30.39,41.15,1.14)*smoothstep(4.82,5.81,p.y);
		// Grain follows each wheel spoke or the long axis of the trough.
		float phase=dusk_time*.25;
		vec2 local_xy=mat2(vec2(cos(phase),sin(phase)),vec2(-sin(phase),cos(phase)))*hub.xy;
		float angle=atan(local_xy.y,local_xy.x+.0001);
		float track=radius+.029*texture(weather_map,local_xy*.51).g;
		vec2 polar=mix(vec2(track*.314,7.46*sin(11.*angle)),vec2(angle*.77,track*4.31),smoothstep(2.56,2.79,radius));
		vec2 plank=mix(vec2(st.x*3.75,st.y*.167),vec2(st.x*.191,st.y*3.44),max(lip,smoothstep(.57,.87,abs(n.y))));
		plank=mix(plank,polar,ring);
		float grain=marble(plank+vec2(.012*grains,.021*r));
		float dry=texture(weather_map,plank*vec2(1.15,2.23)+grain*.045).r;
		float worn=smoothstep(.257,.617,.65*grain+.35*dry);
		float wet=ring*(.22+.58*smoothstep(1.98,3.03,radius))+.56*lip;
		coal*=mix(vec3(.739,.776,.887),vec3(1.432,1.297,1.151),worn);
		ambient=mix(ambient,ash_ice(camx)*(.363+.149*worn),.44+.35*ring);
		face=mix(face,.247+.193*worn,.512+.23*ring);
		float reflected=smoothstep(.549,.854,dry+.16*tooth);
		float edge_wet=.047+.256*pow(abs(dot(n,diff)),3.);
		local+=mix(vec3(.068,.065,.067),vec3(.127,.109,.082),grain)*wet*edge_wet*(.04+.92*reflected)*(.38+.62*sun);
		local+=vec3(.014,.013,.015)*worn*(.38+.436*ring);
		spec=mix(.045,.071,wet);
		back*=.42;
 }else if(substance==9){
   float crease=sin(UV.x*26.+.186*sin(p.y*6.));
		float edge_fold=abs(UV.x-.5);
		float hem=1.-smoothstep(.009,.036,abs(UV.y-.92));
		float seam=1.-smoothstep(.0,.023,abs(edge_fold-.405));
		float piping=1.-smoothstep(.008,.019,abs(edge_fold-.325));
		float taper=smoothstep(.0,.136,UV.y)*(1.-smoothstep(.79,.936,UV.y));
		coal*=.917+.148*crease+.138*tooth;
		vec3 gold_thread=vec3(.431,.204,.076);
		coal=mix(coal,gold_thread,.44*max(seam,hem)+.18*piping*taper);
		if(!prior_court && p.x>36. && COLOR.a>.74){
			float weft=sin(6.8*UV.x+UV.y*3.4)*.011;
			float braid=abs(UV.y-.682-weft-.223*edge_fold);
			float stitch=1.-smoothstep(.003,.011,abs(braid-.015));
			float tab=abs(length((UV-vec2(.50,.40))*vec2(.55,1.))-.122);
			float embroidery=1.-smoothstep(.001,.008,tab);
			coal=mix(coal,gold_thread,(stitch*taper+.65*embroidery)*(.084+.202*tooth));
		}
		coal*=.79+.194*UV.y;
		face=.126+.361*face;
		lamp*=.75;
		back*=.25;
		local+=vec3(.018,.007,.005)*(.573+.46*crease)*smoothstep(.22,.63,UV.y);
 }
 vec3 h=normalize(diff+eye);
 float s=clamp(dot(n,h),.0,1.);
 float sheen=pow(s,15.+tooth*22.)*(.421+.58*tooth);
 vec3 edge=spec*(.063*ash_ice(camx)*back+amber*(.286*back+.739*sheen)*sun);
 vec3 c=coal*weather*(ambient+amber*(.057+face*1.628)*sun+lamp)*ao+edge+local;
 c+=lamp*(.008+.015*back);
 c+=vec3(.009,.017,.026)*(.367+back)*(.41+.79*sun)*height*min(1.,abs(n.y)+.32);
 float fog=mist_mix(p);
 vec3 fog_tone=vapour_color(p);
 // Light coming from the western opening through the distant court.
 float light_hole=exp(-abs(p.x-54.+p.z*.12)*.073)*hearth(camx);
 fog_tone+=vec3(.136,.067,.042)*light_hole;
 if(p.z< -9.)c*=.734;
   if(substance==12){
     fog*=.892;
     fog_tone+=vec3(.139,.113,.097)*smoothstep(34.,96.,-p.z);
   }
 if(substance==3)fog*=.824;
   if(substance==7 && p.y<3.5 && p.z>-3.)c*=1.44;
   if(substance==5) c*=.748;
 c=mix(c,fog_tone,fog);
 if(p.z>1.37)c*=mix(.574,.093,smoothstep(1.38,8.,p.z));
 if(p.z>0.&&p.y<-.15)c*=mix(.17,.85,smoothstep(-1.69,-.21,p.y));
 if(substance==13||substance==14){
  if(prior_court){
   c=mix(c,c/(vec3(1.)+1.34*c),.82*depth_grade);
  }else{
   // Keep the mass dark even directly in front of a flame. Read the upper
  // tufts together, without the old pinprick rim on each blade.
  float tuft=marble(p.xy*vec2(.17,.14)+.074*grains);
  vec3 flor=mix(vec3(.009,.013,.017),vec3(.048,.033,.023),tuft);
  float vetch=max(c.r,max(c.g,c.b));
  c=mix(c/(1.+vetch*4.25),flor,.20+.08*tuft);
  c*=.79+.18*smoothstep(.04,.87,UV.y);
  }
 }
 if(depth_grade>.0&&substance<=5&&p.z<.33&&p.z>-9.6&&p.y<4.6){
   c+=glen_prism(p)*(.034+.221*coal)*(.21+.63*sun);
 }
 c=courtyard_air(c,p,camx,substance==7?1.:(substance==3?.46:.0));
 // The upper stone courses follow the actual platform incline. Keep the
 // broken retaining rocks and exposed edges below the dressed stone intact.
 if(depth_grade>.001 && substance==11 && p.z>.54){
   float datum=.62*clamp((p.x-3.6)/3.6,.0,1.)*(1.-clamp((p.x-20.8)/4.6,.0,1.));
   float down=datum-p.y;
   float face_on=smoothstep(.017,.113,down)*(1.-smoothstep(.594,1.49,down+.21*grains));
   float spread=abs(n.z);
   vec2 course=vec2(p.x/7.67+p.z*.016,(down-.017)*.527);
   vec3 dress=texture(coping,course).rgb;
   float trim=smoothstep(.0,.1,down)*(1.-smoothstep(.226,.386,down));
   float wetspot=marble(vec2(.471*st.x,st.y*.118));
   vec3 edge_lit=dress*(ash_ice(camx)*(.43+.37*spread)+amber*(.11+.49*sun)*(.15+.85*trim)+.62*lamp);
   edge_lit*=.43+.55*wetspot+.32*grains;
   vec3 wash=vec3(.026,.055,.077)*(.14+.78*wetspot)*(1.-smoothstep(.14,1.44,down));
   edge_lit+=wash*spread;
   c=mix(c,edge_lit*(.481+.401*trim),(.788+.166*trim)*face_on*depth_grade);
 }
 if(!prior_court && (substance==6 || substance==8)){
  float hanger=smoothstep(.24,1.7,p.z);
  float shrub=(1.-smoothstep(.64,2.21,p.y))*(1.-smoothstep(2.9,5.4,-p.z));
  float redwood=smoothstep(.041,.231,c.r-c.g);
  vec3 wash_leaf=mix(c,vec3(dot(c,vec3(.23,.66,.11)))*vec3(.95,1.,1.09),.09+.08*redwood);
  c=mix(c,wash_leaf/(1.+max(wash_leaf.r,wash_leaf.g)*(.53+.57*shrub)),.89);
  c*=1.-.135*shrub;
  c+=vec3(.007,.009,.014)*hanger*(1.-smoothstep(.24,4.1,p.y));
 }
 ALBEDO=max(vec3(.00059),c);
}
