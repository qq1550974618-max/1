shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, blend_mix, fog_disabled, shadows_disabled;
uniform sampler2D grain: repeat_enable, filter_linear_mipmap;
uniform float age;
varying float floor_y;
void vertex(){floor_y=(MODEL_MATRIX*vec4(VERTEX,1.)).y;}
void fragment(){
	// UV.x follows the cutting edge. UV.y is distance back into its wake.
	float x=UV.x;
	float y=UV.y;
	float time=age;
	float n=texture(grain,vec2(x*.381-time*.91,y*.101+.047*time)).r;
	float f=texture(grain,vec2(x*.694-time*1.1+y*.047,y*.492)).b;
	float n2=texture(grain,vec2(x*1.94-time*3.,y*.94+x*.31)).g;
	float u=COLOR.g;
	float slip=.015*(n2-.5)+.012*(n-.5);
	float v=y-.108+slip;
	float taper=smoothstep(.001,.154,x)*(1.-smoothstep(.912,1.,x));
	float lift=exp(-abs(v)*9.2);
	float core=1.-smoothstep(.002,.033+fwidth(y)*.72,abs(v));
	float smoke=smoothstep(.24,.71,.66*n+.52*f-.26*y);
	float rag=.526+.65*smoke+.29*(n2-.5)-.23*age;
	float fin=smoothstep(.009,.081,y)*(1.-smoothstep(rag-.29,rag+.03,y));
	float chip=smoothstep(.621,.769,f*.56+n2*.63);
	float flash=exp(-abs(v-.059-.091*y*(f-.37))*71.);
	float hair=1.-smoothstep(.0,.019,abs(v-.224-.067*sin(x*10.+COLOR.b*5.)-.025*(f-.5)));
	float lick=1.-smoothstep(.0,.027,abs(v-.476-.073*sin(x*6.7+1.6)-.083*(f-.45)));
	float silk=fin*(.576+.426*lift+.243*smoke)*(.55+.45*u);
	float fill=clamp(silk+core+flash*.37+fin*(.78*chip+.42*hair+.287*lick),.0,1.);
	vec3 ember=vec3(.99,.145,.016);
	vec3 blood=vec3(.048,.001,.016);
	vec3 color=mix(blood,vec3(.361,.006,.014),clamp(.912-y*1.667+.271*(f-.52),.0,1.));
	color=mix(color,ember,clamp(.96*lift+chip*.65,.0,1.));
	color+=vec3(.659,.077,.041)*smoke*(.153+.86*hair+.57*lick);
	color+=vec3(.648,.313,.067)*lift+vec3(1.451,.994,.461)*(core+.21*flash);
	color=mix(color,vec3(.85,.031,.012)+.41*color,COLOR.r*.481);
	ALBEDO=color;
	ALPHA=min(.989,fill*taper*COLOR.a)*smoothstep(-.062,.082,floor_y)*(1.-smoothstep(.817,.988,y));
}
