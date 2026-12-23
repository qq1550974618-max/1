shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,fog_disabled,depth_draw_never,shadows_disabled;
uniform bool frost=false;
uniform bool palm_palette=false;
uniform sampler2D dist:filter_linear_mipmap,repeat_enable;
float sq(float x){return x*x;}
float curve(float x,float s){return exp(-sq(x*min(s,1.16/max(.003,fwidth(x)))));}
void fragment(){
	int style=int(floor(UV2.x+.21));
	int hue=style%10;
	int mode=style/10;
	float t=UV2.y;
	vec2 xy=2.*UV-1.;
	float r=length(xy);
	float a=atan(xy.y,xy.x+.00001);
	vec3 base=vec3(.147,.582,1.401),rim=vec3(.72,1.837,2.45);
	if(hue==1 || hue==7){base=vec3(.363,.153,1.012);rim=vec3(1.438,.807,2.517);}
	if(hue==2){base=vec3(1.24,.179,.013);rim=vec3(2.41,1.263,.317);}
	if(hue==3){base=vec3(.102,.142,.781);rim=vec3(.491,1.04,2.62);}
	if(hue==4){base=vec3(.304,.559,.721);rim=vec3(1.875,2.013,2.117);}
	if(hue==5){base=vec3(.013,.473,.573);rim=vec3(.737,2.076,2.459);}
	if(hue==6){base=vec3(.993,.029,.066);rim=vec3(2.21,.56,.175);}
	if(frost && (hue==8 || hue==9)){
		base=vec3(.116,.132,.161);
		rim=vec3(.974,1.056,1.152);
	}else if(palm_palette && (hue==3 || hue==4)){
		base=vec3(.046,.194,.419);
		rim=vec3(.199,1.261,1.786);
	}else if(frost){base=vec3(.186,.384,.516);rim=vec3(1.291,1.624,1.832);}
	// Low frequency advected vapour, a folded second octave and a torn edge.
	vec2 ux=vec2(UV.x*.615-t*.24,UV.y*.384+t*.071);
	if(mode>=2){ux=vec2(cos(a-1.3*r+t),sin(a-1.3*r+t))*r*.29+vec2(t*.064,-t*.021);}
	vec3 gas=texture(dist,ux).rgb;
	vec3 flow=texture(dist,ux*1.759+.232*gas.xy+vec2(t*.091,-t*.069)).rgb;
	float f=texture(dist,ux*4.321+.151*flow.yx+gas.r*.182+vec2(-.1*t,.0)).r;
	float ash=.518*gas.r+.308*flow.r+.174*f;
	float smoke=smoothstep(.347,.668,ash);
	float marble=abs(flow.r-.508);
	float wisps=curve(marble-.117,22.)*(.31+.69*f);
	float alpha=.0;
	vec3 col=base;
	if(mode==0){
		float x=UV.x,y=UV.y;
		float k=smoothstep(.0,.174,x)*(1.-smoothstep(.879,1.,x));
		float envelope=max(.0,1.-xy.y*xy.y);
		float peel=smoothstep(.12,.73,.697*smoke+.241*f+.19*envelope);
		alpha=envelope*k*(.146+.681*peel+.32*wisps);
		col=mix(base,rim,smoke*.531)*(.33+.516*flow.r);
	}else if(mode==1){
		float p=UV.y+.282*(ash-.481);
		float k=smoothstep(.0,.251,UV.x)*(1.-smoothstep(.907,1.,UV.x));
		float wick=curve(p-.23,18.);
		float billow=curve(p-.43,4.196);
		float fume=pow(smoke,1.91);
		alpha=k*(.277*wick+.78*billow*(.098+fume+.431*wisps))*smoothstep(.04,.212,UV.y)*(1.-smoothstep(.673,.969,UV.y));
		col=mix(base,rim,wick*.462+fume*.325)*(.38+.618*flow.r);
	}else if(mode==2){
		float cloud=curve(r-.47,3.72)*(.374*smoke+.31*wisps);
		float far=.783+.087*(ash-.53);
		float mist=curve(r-far,6.61)*smoke+curve(r-far,31.)*(.153+.677*flow.r);
		alpha=(.756*cloud+mist*.64)*(1.-smoothstep(.894,.995,r));
		col=mix(base,rim,clamp(.34*wisps+mist*.61,.0,1.));
	}else{
		float distance=r+.27*(ash-.5);
		float band=curve(distance-.564,6.192)*(.256+.93*smoke);
		alpha=(.691*band+wisps*.413+smoke*.49)*smoothstep(.0,.43,r)*(1.-smoothstep(.621,1.,r));
		col=mix(base,rim,.57*band);
	}
	ALBEDO=col;
	ALPHA=COLOR.a*clamp(alpha,.0,1.);
}
