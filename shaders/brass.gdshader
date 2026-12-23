shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform sampler2D page : source_color,filter_linear_mipmap,repeat_disable;
uniform bool close=false;
uniform float soft=1.;
uniform float warmth=1.;
uniform float rite=0.;
uniform float flicker=1.;
void fragment(){
 vec4 col=texture(page,UV,soft*(close?2.62:.32));
 if(col.a<.009)discard;
 vec3 bronze=col.rgb;
 float amber=smoothstep(.19,.69,bronze.r)*smoothstep(.037,.142,bronze.g);
 vec3 base=bronze*vec3(.493,.567,.621)*.695;
 vec3 bulb=bronze*vec3(.877,.491,.298)+vec3(.158,.095,.055);
 vec3 fire=mix(bulb,bulb*vec3(.487,.81,1.56),rite);
 vec3 shade=base+fire*amber*warmth*flicker*(close?.356:.616);
 if(close)shade*=.471;
 ALBEDO=shade;
 ALPHA=col.a*(close?smoothstep(4.83,12.63,CAMERA_POSITION_WORLD.z):1.);
}
