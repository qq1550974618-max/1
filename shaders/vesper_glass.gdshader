shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,fog_disabled,depth_draw_never,shadows_disabled;

// Silver leaf and the blue glass of the nave. The UVs come solely from
// the free edge of a gesture. No geometry runs back to the casting hand.
uniform sampler2D noise_field : filter_linear_mipmap, repeat_enable;
float ribbon(float d, float width, float px) {
	float m=max(width,px);
	return (1.-smoothstep(m*.27,m+px,abs(d))) * min(1.,width/max(.0001,px));
}
void fragment() {
	float x=UV.x;
	float y=UV.y;
	float mode=UV2.x;
	float t=UV2.y;
	float high=step(1.5,mode);
	float lifted=step(.5,mode)-high;
	float py=clamp(.65*fwidth(y),.001,.19);
	float px=clamp(fwidth(x),.0003,.09);
	float wave=texture(noise_field,vec2(x*.82-.13*t, y*.43+.017*t)).r;
	float glaze=texture(noise_field,vec2(x*2.7-.32*t, y*1.7)+.097*wave).g;
	float taper=smoothstep(.005,.094+px,x)*(1.-smoothstep(.932,1.,x));
	float edge=.146+.017*sin(x*6.28318+t*.55)+.018*(wave-.5);
	float outside=y-edge;
	float line=ribbon(outside,.027+.005*lifted,py);
	float foot=smoothstep(-.074-py,.018+py,outside);
	float light=exp(-abs(outside)*8.);
	// Small lancet windows with broken facets and a thin silver setting.
	float count=mix(7.,9.,lifted)+4.*high;
	float section=x*count + .29*mode - t*.043;
	float local=2.*fract(section)-1.;
	float corner=abs(local);
	float cell=floor(section);
	float variation=.5+.5*sin(cell*22.317+mode*6.38);
	float crown=.34+.23*(1.-corner*corner)-.126*corner+.041*variation;
	float point=crown+.152*(1.-corner);
	float end=point+.034*(wave-.5);
	float inside=1.-smoothstep(end-.07,end+.034+py,y);
	float bevel=ribbon(y-crown,.012,py)*smoothstep(.09,.39,corner);
	float rib=ribbon(y-.237,.008,py);
	float lead=ribbon(y-point,.009,py);
	float glass=foot*inside;
	float diamond=abs(local)*1.19+abs(y-.416)*5.8;
	float gem=1.-smoothstep(.41,.51+py,diamond);
	float bevel_gem=ribbon(diamond-.55,.042,py*5.);
	float split=smoothstep(-.04,.06,local-(y-.45)*1.89);
	float shine=pow(max(0.,cos(9.*x+6.*y-t*2.43+.17*mode)),10.);
	float bright=smoothstep(.36,.72,glaze*.41+wave*.59);
	float age=smoothstep(.0,.47,x);
	float frame=1.-smoothstep(.04,.085,px);
	vec3 shade=mix(vec3(.019,.076,.158),vec3(.129,.333,.469),variation*.58+.42*lifted);
	vec3 lunar=vec3(.724,.884,.99);
	vec3 pearl=vec3(1.04,1.12,1.23);
	vec3 gilt=vec3(1.21,.764,.326);
	vec3 body=mix(shade,lunar,.153+.19*split+.186*bright+.16*shine);
	body=mix(body,vec3(.16,.30,.53),.17*high);
	float detail=(.36*bevel+.27*lead+.33*rib+.28*bevel_gem)*frame;
	body=mix(body,lunar,clamp(detail,0.,1.));
	float gold=clamp((gem*(.58+.42*variation)+.39*bevel_gem)*frame,0.,1.);
	body=mix(body,mix(pearl,gilt,step(.596,variation)),gold);
	float core=clamp(line+.34*light+.24*shine*glass,0.,1.);
	body=mix(body,pearl*(1.13+.34*shine),core);
	float tongue=ribbon(y-(.73+.078*sin(x*9.+.71*t)),.011,py)*smoothstep(.05,.58,bright)*lifted;
	float linen=glass*(.34+.21*variation+.074*shine)+.32*light+.32*detail+gold*.49;
	float alpha=max(max(linen,line),.42*tongue);
	body=mix(body,lunar,tongue);
	ALBEDO=body;
	ALPHA=clamp(alpha,0.,1.)*taper*COLOR.a*(.63+.37*age);
}
