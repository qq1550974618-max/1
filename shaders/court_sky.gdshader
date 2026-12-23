shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "res://shaders/shade_tree.gdshaderinc"
varying vec3 sky_pos;
void vertex(){
 sky_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float noise1(vec2 u){return texture(weather_map,u).r;}
float pile(vec2 u){
 return .521*noise1(u)+.293*noise1(u*2.151+1.087)+.128*noise1(u*4.317)+.058*noise1(u*10.13);
}
void fragment(){
 vec3 p=sky_pos;
 float cam=CAMERA_POSITION_WORLD.x;
 vec2 dir=(p.xy-CAMERA_POSITION_WORLD.xy)/max(.001,CAMERA_POSITION_WORLD.z-p.z);
 vec2 u=dir+vec2(cam*.00364,.0);
 float base=dir.y;
 float tide=hearth(cam);
 float fog=estuary(cam);
 vec2 st=vec2(u.x*1.82-dusk_time*.0014,u.y*4.07);
 float mass=pile(st*.351+vec2(.147,-.142));
 float crest=pile(st*.722+vec2(mass*.09-.00091*dusk_time,.22));
 float cloud=.461*mass+.539*crest;
 float d=base+.11*(mass-.5);
 vec3 bottom=mix(vec3(.494,.406,.276),vec3(.103,.298,.419),fog);
 vec3 top=mix(vec3(.066,.126,.222),vec3(.022,.086,.161),fog);
 float band=smoothstep(-.04,.268,d);
 vec3 dusk=mix(bottom,top,band);
 dusk=mix(dusk,mix(vec3(.97,.314,.161),vec3(.139,.071,.137),band),tide*.934);
 vec2 sun=u-vec2(.236,.085);
 float r=length(sun);
 float gleam=(.174+tide*1.248)*(1.-fog*.918);
 vec3 flame=vec3(1.,.461+.151*(1.-tide),.218);
 float bank=1.-smoothstep(.286,.694,cloud);
 vec3 sky=dusk*(.734+.773*bank);
 sky+=mix(vec3(.342,.154,.064),vec3(.069,.121,.179),fog)*smoothstep(.36,.753,cloud)*(1.-smoothstep(.0,.176,d));
 sky+=flame*(.491*exp(-2.82*r)+1.04*exp(-9.7*r)+1.86*exp(-22.2*r))*gleam*(.21+.88*bank);
 float lo=1.-smoothstep(.033,.0347,r);
 float gauze=smoothstep(.313,.738,cloud);
 sky+=lo*vec3(2.18,1.519,.974)*gleam*(.97-.86*gauze);
 sky=mix(sky,vapour_color(vec3(cam,7.,-110.)),1.-smoothstep(-.174,.016,base));
 sky=mix(sky,sky*vec3(1.15,.71,.734),vigil*.813);
 ALBEDO=sky*glaze;
}
