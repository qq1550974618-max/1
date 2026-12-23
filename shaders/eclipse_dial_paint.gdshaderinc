uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float sec;
uniform float side;
uniform float pulse;
varying float presence;
varying float glancing;
float rnd(float f){return fract(sin(f*74.23+3.24)*2454.648);}
mat2 rot(float a){return mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));}
void vertex(){
	float angle=UV2.x;
	float layer=UV2.y;
	float h=rnd(angle+layer*.324);
	float j=rnd(angle+6.07);
	float intro=2.709+.173*layer+.116*h;
	float inlay=smoothstep(intro,intro+.385,sec);
	float split=smoothstep(4.732+(3.-layer)*.04,5.576+.226*h,sec);
	float linger=(1.-smoothstep(5.096+.17*h,5.553+.271*j,sec));
	float spin=(.49+.32*j)*(1.-inlay)*side;
	vec2 axis=vec2(cos(angle),sin(angle));
	vec2 local=VERTEX.xy;
	vec2 center=axis*(.145+layer*.247);
	vec2 delta=local-center;
	float turn=(split*(2.1+3.6*h)+spin)*(j-.5)*2.;
	vec2 shape=rot(turn)*(delta*vec2(mix(1.,.27,split),cos(split*(2.2+5.*j))));
	local=rot(spin+.321*side*split)*(center+shape);
	local+=axis*(.231*(1.-inlay)+split*(.54+1.06*h));
	local.y-=split*split*.437;
	VERTEX=vec3(local,(1.-inlay)*(.21+h*.316)+split*(j-.38)*1.38+.013*layer);
	presence=inlay*linger;
	glancing=split*(1.-split)*sin(13.*split+9.*j);
}
float ink(float d,float width,float aa){
	return (1.-smoothstep(max(0.,width-aa),width+aa,abs(d)))*min(1.,width*1.67/aa);
}
float star(vec2 p,float radius,float aa){
	p=abs(p);
	float f=pow(sqrt(p.x)+sqrt(p.y),2.);
	return 1.-smoothstep(radius-aa,radius+aa,f);
}
void fragment(){
	vec2 p=UV;
	float r=length(p);
	float aa=max(.00055,.65*fwidth(r));
	float a=atan(p.y,p.x+.00001);
	float time=sec-2.709;
	float close=smoothstep(4.126,4.68,sec);
	float release=smoothstep(4.732,5.18,sec);
	float tide=texture(grain,p*.418+vec2(time*.007,0.)).r;
	float grainy=texture(grain,p*1.63).g;
	vec3 brass=vec3(.747,.411,.126);
	vec3 silver=vec3(.682,.854,.971);
	vec3 obsidian=vec3(.005,.012,.034);
	vec3 sea=vec3(.012,.086,.179);
	vec3 body=mix(obsidian,sea,.59*tide+.213*grainy+.145*p.y);
	// Fine suspended points of light in a midnight-blue glass core.
	vec2 dust=p*17.14;
	float id=floor(dust.x)+floor(dust.y)*124.;
	float s=rnd(id);
	float particle=length(fract(dust)-vec2(.278+.397*rnd(id+13.),.261+.41*rnd(id+17.)));
	float twinkle=step(.79,s)*(1.-smoothstep(.0,.065+.02*sin(s*82.+sec*4.),particle));
	body+=silver*twinkle*.54;
	// A cool silver crescent contracts to an eclipse. Only a narrow limb
	// catches direct light, preserving the dark silhouette at the centre.
	vec2 luna=p-vec2(-.055*side,.063);
	vec2 orbit=vec2(.304*side,-.087)*(1.-close+.81*release);
	float rim=length(luna)-.498;
	float occult=length(luna-orbit)-.486;
	float lune=(1.-smoothstep(-aa,aa,rim))*smoothstep(-aa,aa,occult);
	float face=clamp(.239+.26*tide+.273*grainy+.128*p.y,.06,.84);
	body=mix(body,mix(vec3(.069,.208,.37),silver,face),lune);
	body+=lune*ink(occult-.019,.0038,aa)*silver*.56;
	float thin=ink(rim,.0041,aa);
	body+=thin*mix(silver,brass,close)*.91;
	body+=vec3(.21,.141,.068)*exp(-abs(rim)*38.)*close;
	// Gothic enamel band, inlaid minute graduations and eight moon phases.
	float band=(1.-smoothstep(.985,.994,r))*smoothstep(.704,.711,r);
	float angle=a/TAU+.5+side*(.026*time-.045*close);
	float panel=angle*24.;
	float cell=fract(panel)-.5;
	float seed=rnd(floor(panel));
	float facets=abs(cell)*.412+abs(r-.844);
	float bezel=ink(facets-.139,.0035,aa);
	vec3 enamel=mix(vec3(.013,.046,.102),vec3(.053,.214,.287),.72*seed+.22*tide+.12*grainy);
	enamel=mix(enamel,obsidian,smoothstep(.119,.147,facets)*.83);
	enamel+=brass*bezel*.74;
	body=mix(body,enamel,band);
	float ticks=abs(fract(angle*120.+.5)-.5)*.049;
	float cuts=ink(ticks,.0022,aa)*smoothstep(.905,.916,r)*(1.-smoothstep(.954,.96,r));
	float gran=ink(r-.716,.007,aa)+ink(r-.765,.0038,aa)+ink(r-.974,.006,aa)+ink(r-.991,.003,aa);
	body+=brass*(.57*cuts+.92*gran)+silver*(ink(r-.693,.003,aa)+ink(r-.962,.0021,aa))*.61;
	float section=angle*8.;
	vec2 coin=vec2((fract(section)-.5)*.681,r-.853);
	float bezel2=length(coin);
	float isGem=1.-smoothstep(.074,.074+aa,bezel2);
	float offset=.076*cos(floor(section)*PI*.25+.124);
	float shadow=length(coin-vec2(offset,.0))-.053;
	vec3 phase=mix(obsidian,silver,smoothstep(.0,aa,shadow)*(1.-smoothstep(.05,.05+aa,bezel2)));
	body=mix(body,phase,isGem);
	body+=brass*ink(bezel2-.073,.005,aa);
	float band2=(a/TAU+.5-side*.037*time)*12.;
	vec2 pt=vec2((fract(band2)-.5)*.309,r-.641);
	body+=mix(silver,brass,step(.5,fract(floor(band2)*.5)))*star(pt,.043,aa)*.91;
	body+=brass*ink(r-.637,.0019,aa)*.35;
	float key=pow(max(0.,cos(a*3.+time*2.641)),22.)*.145;
	body*=.91+.296*pulse+key;
	body+=max(glancing,0.)*silver*.93;
	ALBEDO=clamp(body,vec3(.001),vec3(1.02));
	float pane=.149+.584*band+.312*lune+.103*close+.213*thin;
	ALPHA=clamp(pane*presence,0.,.926)*(1.-smoothstep(.994,1.003,r));
#ifdef TIDE_FRONT
	ALPHA*=fc_opacity_scale*(1.-fc_protect*fc_pose_mask(SCREEN_UV));
#endif
}
