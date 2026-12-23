shader_type spatial;
render_mode unshaded,cull_disabled,blend_add,depth_draw_never,fog_disabled,shadows_disabled;
uniform sampler2D haze: repeat_enable,filter_linear_mipmap;
uniform float clock;
varying float above;
void vertex(){above=(MODEL_MATRIX*vec4(VERTEX,1.)).y;}
void fragment(){
 float r=abs(UV.y);
 float s=UV.x;
 float n=texture(haze,vec2(s*.83-clock*.195,UV.y*.071+clock*.15)).r;
 float frost=texture(haze,vec2(s*.13-clock*.024,UV.y*.033)).b;
 float hot=exp(-r*r*103.);
 float strand=1.-smoothstep(.028,.163,abs(r-(.25+.089*sin(s*24.+clock*13.)+.132*(n-.5))));
 float dust=smoothstep(.356,.71,n+.23*frost-.139*r);
 float fringe=(1.-smoothstep(.0,1.,r))*(.42+.47*frost);
 float glow=.38*fringe+.61*strand*dust+1.21*hot;
 float cleft=smoothstep(.01,.32,frost+.31*(1.-r));
 ALBEDO=COLOR.rgb*(.41+glow*1.29)+vec3(1.,.9,.69)*hot*.32;
 ALPHA=COLOR.a*glow*cleft*smoothstep(-.057,.027,above);
}
