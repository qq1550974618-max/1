shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,blend_add,fog_disabled;
uniform sampler2D noise_tex:filter_linear_mipmap,repeat_enable;
uniform float clock;
uniform float amount=.4;
uniform vec3 grade=vec3(1.);
uniform int style=0;
varying vec3 wp;
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 float edge=smoothstep(.0,.18,UV.x)*(1.-smoothstep(.79,1.,UV.x))*smoothstep(.0,.17,UV.y)*(1.-smoothstep(.68,1.,UV.y));
 vec2 u=wp.xy;
 float t=clock*.203;
 float wave=texture(noise_tex,u*.135+vec2(t*.43,-t*.14)).r;
 if(style==0){
  float phase=(u.x-u.y*.57)*.097+.031*t;
  float b=texture(noise_tex,vec2(phase,.56+sin(.198*t)*.067)).r;
  float a=texture(noise_tex,vec2(phase*.384,-t*.008)).r;
  float ray=smoothstep(.50,.773,b*.71+a*.29)*.76+smoothstep(.46,.88,a)*.235;
  ALBEDO=vec3(1.,.87,.503)*grade;
  ALPHA=edge*amount*ray*(.72+.57*wave);
 }else{
  float foam=texture(noise_tex,u*vec2(.474,.793)-vec2(t*.731,t*.74)).r;
  ALBEDO=vec3(.51,.881,1.)*grade;
  ALPHA=edge*amount*smoothstep(.24,.76,.6*foam+.4*wave);
 }
}
