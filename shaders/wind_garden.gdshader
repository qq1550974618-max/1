shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled,depth_draw_never;
#include "res://shaders/shade_tree.gdshaderinc"
#include "res://shaders/courtyard_air.gdshaderinc"
uniform bool prior_court=false;
uniform sampler2D book:source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D stone_base:source_color,filter_linear_mipmap,repeat_disable;
uniform int band;
uniform int plate_id=0;
varying vec3 wp;
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec2 u=UV;
 vec2 xy=wp.xy;
 float t=dusk_time;
 float gust=sin(t*1.107+xy.x*.493)+.41*sin(t*2.21+xy.y*2.1-xy.x*.197);
 float noise_a=texture(weather_map,xy*.058+vec2(-t*.0051,.0)).r;
 float noise_b=texture(weather_map,xy*.013+vec2(t*.0048,.0)).g;
 float soft=.0;
 if(band==0)soft=.48;
 if(band==1)soft=.63;
 if(band==2)soft=.51;
 if(band==4&&plate_id==0)u.x+=.00016*gust*(1.-smoothstep(.3,.68,u.y));
 if(band==5)u.x+=.00014*gust*smoothstep(.18,.47,u.y);
 if(band==6){
   // Reframe the two separate bands of nearer leaves within the overscan.
   float lower=smoothstep(.477,.594,u.y);
   u.y+=mix(.138,-.045,lower);
  if(prior_court){
   u+=vec2(.000528,.00094)*gust;
  }else{
   u.x+=.000227*gust;
  }
   soft=2.39+1.21*(1.-smoothstep(11.,20.4,CAMERA_POSITION_WORLD.z));
 }
 // Separate the silhouettes of the far paintings, the roofs, and the
 // playable ledge by frequency. The deer, water and runway remain in focus.
 float focus=band==0?.91:band==1?1.82:band==2?1.62:.0;
  if(prior_court){
 if(band==3)focus=plate_id==2?1.32:(plate_id==3?.78:1.21);
 if(band==4)focus=plate_id==4?.99:.155;
  }else{
 if(band==3)focus=plate_id==2?1.21:(plate_id==3?.74:(plate_id==5?.65:.94));
 if(band==4)focus=plate_id==4?.72:(plate_id==6?.04:.27);
  }
 if(band==6)focus=.82;
 soft+=focus*depth_grade;
 vec4 layer=texture(book,u,soft);
 if(plate_id==4){
  // Preserve the bronze, weathering and hooves exactly up to the cornice.
  vec4 plinth=texture(stone_base,u,soft);
  float corner=max(1.-smoothstep(.411,.423,u.x),smoothstep(.83,.844,u.x));
  float lip=mix(.636,.611,corner);
  layer=mix(layer,plinth,smoothstep(lip-.001,lip+.001,u.y));
 }
 if(layer.a<.009)discard;
 float a=layer.a;
 vec3 c=layer.rgb;
 float eye=CAMERA_POSITION_WORLD.x;
 float water=estuary(eye);
 float autumn_sun=hearth(eye);
 vec3 rain=mix(vec3(.102,.126,.154),vec3(.093,.294,.325),water);
 rain=mix(rain,vec3(.256,.116,.118),autumn_sun);
 vec3 light=sun_fire(eye);
 float height=1.-smoothstep(1.6,14.,wp.y);
 vec2 dir=(wp.xy-CAMERA_POSITION_WORLD.xy)/(CAMERA_POSITION_WORLD.z-wp.z);
 float d=length(dir-vec2(.236-eye*.00364,.085));
 float haze=exp(-6.15*d)*autumn_sun;
 if(band<3){
   float fade=band==0?.217:(band==1?.155:.101);
   c=mix(c,rain,clamp((fade+height*.116)*rain_mist,.0,.63));
   c*=vec3(.824,.893,1.)*(1.-.069*float(band))*(.814+.38*noise_b);
   c+=light*haze*(band==0?.47:band==1?.168:.053);
   c+=vec3(.49,.68,.73)*water*.16*height;
   if(plate_id==1){
     // Warm the leeward rim of the battlements only where the sun can reach them.
     vec2 dt=1./vec2(textureSize(book,0));
     float rim=1.-texture(book,u+vec2(-2.17,-1.25)*dt).a;
     float warm=smoothstep(.13,.75,layer.r-layer.b);
     c*=vec3(.787,.823,.919);
     c+=vec3(.77,.284,.06)*rim*smoothstep(4.,7.1,wp.y)*(.173+haze*.852);
     c+=vec3(.312,.141,.027)*warm*(.813+.17*noise_b);
     c*=1.-.215*autumn_sun*(1.-smoothstep(1.,7.4,wp.y));
     c+=light*vec3(.033,.047,.06)*haze;
     c=mix(c,rain,(1.-smoothstep(-3.,4.7,wp.y))*.184*rain_mist);
   }
   if(band==2){
     c=mix(c,vec3(.018,.027,.045)*glaze,.38*height+.243);
     c*=vec3(.73,.91,1.);
   }
 }else if(band<=4){
   float sun=field(wp);
   float hearthshine=.84*sun*noise_a+.06+.137*noise_b;
   c*=mix(vec3(.639,.713,.875),vec3(1.489,1.292,1.127),hearthshine);
   c=mix(c,rain,(band==3?.12:.024)*rain_mist*(.84+.43*height));
   c+=haze*light*(band==3?.063:.025);
   // Light only the warm panes, never the surrounding masonry.
   if(plate_id==2||plate_id==3){
     float amber=smoothstep(.065,.38,layer.r-layer.b)*smoothstep(.084,.45,layer.r);
     float shutter=.857+.113*sin(.53*dusk_time+floor(wp.x*1.76))+.069*noise_a;
     c+=vec3(.24,.103,.025)*amber*shutter*(1.-depth_grade*float(plate_id==3)*.89);
     float wash=glade(wp.x,6.3,22.,4.51)*(1.-smoothstep(-.5,6.3,wp.y));
     c+=vec3(.016,.052,.065)*wash*(noise_a+.25);
   }
   if(plate_id==2){
     vec2 arch=wp.xy-vec2(13.42,6.24);
     float painted=glade(arch.x,-8.0,8.1,1.41)*smoothstep(-4.,-1.62,arch.y);
     float rib=smoothstep(.064,.259,layer.r-layer.b)*smoothstep(.171,.46,layer.r);
     float metal=smoothstep(.03,.34,layer.r)*(1.-rib);
     vec2 dx=1./vec2(textureSize(book,0));
     float lintel=max(.0,layer.a-texture(book,u+dx*vec2(-1.36,-2.)).a);
     float edge=lintel*(.381+.619*sun)*(.48+.67*noise_b);
     c*=1.-.295*painted*(1.-rib);
     c+=vec3(.15,.173,.147)*edge*painted;
     c+=vec3(.139,.078,.018)*metal*painted*sun*(.354+noise_a);
   }
   if(plate_id==0&&band==3){
     // Divide lit windows into bays so no two groups fluctuate together.
     float bay=glade(xy.x,27.4,34.31,1.54)*smoothstep(3.86,4.63,xy.y);
     float glass=smoothstep(.118,.482,layer.r-layer.b)*smoothstep(.248,.674,layer.r);
     float life=.73+.18*sin(dusk_time*.713+floor(xy.x*1.139)*3.194)+.162*noise_a;
     c+=vec3(.349,.148,.044)*glass*bay*life;
   }
   if(plate_id==4){
     vec2 dx=1./vec2(textureSize(book,0));
     float rim=clamp(1.-texture(book,u+vec2(2.6,-3.)*dx).a,.0,1.);
     float bronze=smoothstep(.0,.09,layer.g-layer.b*.82);
     float damp=smoothstep(.6,4.,wp.y);
     c*=mix(vec3(.79,.83,.945),vec3(.833,1.04,1.07),bronze);
     c+=rim*vec3(.522,.29,.092)*damp*(.276+.643*sun)*(1.-depth_grade*.94);
     c+=vec3(.065,.042,.02)*bronze*damp*sun;
     // Sun behind the plinth. The warm veiling light fills its silhouette
     // above the cornice. The face and saddle share the same rough patina.
     float statue=1.-smoothstep(.616,.676,u.y);
     vec3 aged=c*vec3(.683,.72,.756);
     float grey=dot(aged,vec3(.21,.72,.07));
     aged=mix(aged,vec3(grey),.36*statue);
     vec3 veil=(vec3(.075,.061,.062)+sun*vec3(.06,.047,.027))*(.82+.23*noise_b);
     c=mix(c,aged+veil*.47*statue+vec3(.008,.009,.011),depth_grade);
   }
   float spill=exp(-abs(wp.x-shard_light.x)*1.042-abs(wp.y-.87)*.86);
   c+=spill*shard_light.w*vec3(.067,.169,.22);
 }else{
   // Keep the approach and the landing clear as the lens pushes in.
   vec2 diff=(SCREEN_UV-vec2(.5,.552))*vec2(1.73,1.);
   float safe=smoothstep(.342,.66,length(diff));
   if(band==6){
     float top=1.-smoothstep(.127,.391,SCREEN_UV.y+.112*(1.-safe));
     float foot=smoothstep(.732,.941,SCREEN_UV.y);
     a*=max(max(top,foot),safe*.43)*mix(.18,.944,smoothstep(13.,20.21,CAMERA_POSITION_WORLD.z));
   }
   c*=band==6?vec3(.43,.461,.61):vec3(.65,.67,.747);
 }
 if(band==4 && plate_id==0){
  float rooted=1.-smoothstep(1.34,2.75,wp.y);
  float wash=smoothstep(.064,.46,max(c.g,max(c.r,c.b)));
  c*=1.-.205*rooted*wash;
  c=mix(c,vec3(dot(c,vec3(.24,.67,.09)))*vec3(.891,.99,1.07),.115*rooted);
 }
 if(band<5 && plate_id!=4){
    float light_mask=smoothstep(.055,.331,c.r-c.b)*smoothstep(.08,.44,c.r);
    c=courtyard_air(c,wp,eye,light_mask);
    // Distant windows can glow without matching the contrast of the near flames.
    if(band==3 && plate_id==0)c*=1.-.24*depth_grade*light_mask;
 }
  if(!prior_court){
 // Selective aerial perspective. Each gallery keeps its own palette,
 // while contrast falls away in a few larger masses behind the fight.
 float ash=smoothstep(34.8,43.9,wp.x);
 float strip=smoothstep(1.48,3.04,wp.y);
 float dark_tone=dot(c,vec3(.247,.658,.095));
 vec3 lake_air=mix(vec3(.079,.109,.132),vec3(.036,.116,.153),water);
 vec3 evening_air=mix(lake_air,vec3(.22,.131,.109),autumn_sun);
 if(band<3){
  float family=(band==0?.13:(band==1?.17:.14));
  c=mix(c,evening_air*(.81+.47*noise_a),family*(.61+.38*height));
  c=mix(c,vec3(dot(c,vec3(.28,.61,.11)))*mix(vec3(.894,.977,1.136),vec3(1.16,.904,.806),autumn_sun),.106);
 }
 if(band==3){
  float court=glade(wp.x,38.7,73.55,5.1);
  float depth=plate_id==3?.093:(plate_id==5?.232:.188);
  float low=1.-smoothstep(.12,3.87,wp.y);
  float banding=clamp(.73+.28*noise_b+.16*noise_a,.0,1.04);
  // Small pools of transmitted light, partially screened by the masonry.
  float glass=smoothstep(.068,.351,layer.r-layer.b)*smoothstep(.087,.51,layer.r);
  float window=sin(wp.x*1.913+.09*wp.y)+.63*cos(.77*wp.x-1.68*wp.y);
  float shade_level=clamp(.39+.18*window+.17*noise_b,.19,.83);
  vec3 softened=c/(1.+max(c.r,c.g)*(.47+1.15*court));
  softened*=mix(vec3(.779,.869,.965),vec3(.891,.952,1.016),strip);
  softened+=vec3(.048,.026,.009)*glass*shade_level;
  c=mix(c,softened,.48+court*.47);
  float fresnel=exp(-abs(wp.x-51.4)*.235);
  vec3 veil=mix(evening_air,vec3(.266,.162,.112),court*fresnel*(.48+.334*noise_a));
  c=mix(c,veil*banding,(depth+.091*low+.049*court)*(.965-.371*glass));
  if(plate_id==3){
   float dark_sill=.27*low+.11*(1.-strip);
   c*=1.-dark_sill;
   c=mix(c,.47*c+vec3(.078,.047,.045),.413*court);
  }
  if(plate_id==5){
   float floor_fog=1.-smoothstep(-.09,2.83,wp.y+.94*noise_b);
   c=mix(c,vec3(.238,.128,.104),.131+.178*floor_fog);
   c+=vec3(.056,.036,.011)*fresnel*(.12+.46*noise_a);
   a*=.87;
  }
 }
 if(band==4&&plate_id==0){
  vec3 ink=mix(vec3(.026,.033,.043),vec3(.041,.033,.041),ash);
  float shade_edge=1.-smoothstep(.32,2.47,wp.y);
  c=mix(c*.871,ink,.094+.14*shade_edge);
  c*=1.-smoothstep(.11,.414,dark_tone)*.183;
 }
 if(plate_id==6){
  c=mix(c*.846,vec3(.023,.023,.03),.14);
  a*=.91;
 }
 if(plate_id==4){
  float pedestal=smoothstep(.635,.718,u.y);
  float tinting=smoothstep(.04,.842,u.x+.08*noise_b)*pedestal;
  c+=vec3(.009,.011,.014)*tinting;
  c*=1.-.095*pedestal;
 }
  }
 c*=mix(vec3(1.),vec3(1.088,.831,.727),vigil*.628);
 ALBEDO=c*glaze;
 ALPHA=clamp(a,.0,1.);
}
