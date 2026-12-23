shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, fog_disabled;
uniform float phase;
void fragment(){
 float kind=UV2.x;
 float k=UV2.y;
 vec3 ink=max(COLOR.rgb,vec3(.001));
 float x=clamp(UV.x,0.,1.);
 float y=abs(UV.y);
 float radial=max(0.,1.-dot(UV,UV));
 float endcap=smoothstep(.0,.103,x)*(1.-smoothstep(.81,1.,x));
 float heat=0.;
 float a=0.;
 if(kind>2.5&&kind<3.5){
  a=(.146*radial+.54*pow(radial,4.)+.41*pow(radial,17.));
  heat=.11*pow(radial,9.);
 }else if(kind<.5){
  float edge=1.-smoothstep(.0,1.,y);
  float centre=1.-smoothstep(.0,.17+fwidth(y),y);
  a=(.27*edge+.62*centre+.13*edge*edge)*endcap;
  heat=centre*.53;
 }else if(kind<1.5){
  float s=UV.y;
  float score=.093+.053*cos(x*8.-phase*2.);
  float streak=1.-smoothstep(.0,score+fwidth(s),abs(s-.57));
  float vein=.5+.5*sin(s*24.+sin(x*9.)*1.1-2.5*phase);
  float c=1.-smoothstep(.46,1.,y);
  a=(c*(.208+.156*vein+.192*s)+streak*.91)*pow(max(.0,sin(3.14159*x)),.39);
  heat=streak*.791;
 }else if(kind<2.5){
  a=(1.-smoothstep(.35,1.,y))*(.7+.3*endcap);
  heat=.26*(1.-smoothstep(.0,.7,y));
 }else{
  // Backlit water sheets. Foam rides the moving outer boundary and
  // breaks into smaller veins as the crest falls back.
  float h=UV.y*.5+.5;
  float q=x*21.+.293*sin(x*22.+h*1.93);
  float flow=.5+.5*sin(4.3*q+2.*h-phase*4.4+1.41*sin(q*6.2+phase*.99));
  float rib=pow(flow,6.)*.34+pow(flow,.91)*.35;
  float crown=smoothstep(.68,.978,h)*(.221+rib);
  float border=(1.-smoothstep(.025,.099,abs(.93-h)))*(.325+.666*flow);
  a=(.36*rib+.24*crown+.79*border+.089)*endcap*smoothstep(.0,.42,h);
  heat=border+.271*crown;
 }
 ALBEDO=mix(ink,vec3(.946,.986,1.),clamp(heat,0.,.96))*k;
 ALPHA=clamp(a,.0,1.);
}
