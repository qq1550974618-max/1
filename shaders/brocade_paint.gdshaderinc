
// Coordinates follow the moving edge. The dry interior can fall away without
// breaking the fine outside lip. No screen-space noise or engine time.
float cell(vec2 a){
	vec3 p=fract(vec3(a.xyx)*vec3(.1031,.11369,.13787));
	p+=dot(p,p.yzx+19.19);
	return fract((p.x+p.y)*p.z);
}
float wash(vec2 q){
	vec2 v=floor(q),r=fract(q);
	r=r*r*(3.-2.*r);
	return mix(mix(cell(v),cell(v+vec2(1,0)),r.x),mix(cell(v+vec2(0,1)),cell(v+1.),r.x),r.y);
}
float brush(float a,float w,float px){
	return 1.-smoothstep(max(0.,w-.56*px),w+.59*px,abs(a));
}
void fragment(){
	float x=UV.x, y=UV.y, t=UV2.y;
	float px=clamp(fwidth(y),.001,.18);
	int id=int(floor(UV2.x+.25));
	{
		vec3 base=vec3(.026,.045,.295), sil=vec3(.054,.71,1.75),tip=vec3(.45,2.31,2.6), gilt=vec3(2.27,1.14,.34);
		if(id==1){
			base=vec3(.158,.008,.33); sil=vec3(.661,.251,1.75);tip=vec3(1.79,1.587,2.28);gilt=vec3(.31,1.35,2.4);
		} else if(id==2) {
			base=vec3(.35,.014,.088);sil=vec3(1.13,.121,.048);tip=vec3(2.07,1.13,.486); gilt=vec3(2.2,.399,.97);
		} else if(id==3){
			base=vec3(.093,.004,.207);sil=vec3(.253,.142,1.66);tip=vec3(.35,1.65,2.65);gilt=vec3(1.873,1.61,2.113);
		} else if(id==4){
			base=vec3(.053,.082,.133);sil=vec3(.653,.862,1.254);tip=vec3(2.046,2.13,2.218);gilt=vec3(.683,1.661,2.314);
		} else if(id==5){
			base=vec3(.004,.058,.196);sil=vec3(.048,.964,1.168);tip=vec3(.517,1.86,1.96);gilt=vec3(1.875,.538,1.03);
		} else if(id==6){
			base=vec3(.114,.002,.043);sil=vec3(1.19,.019,.064);tip=vec3(2.03,.413,.091);gilt=vec3(2.3,1.21,.26);
		} else if(id==7){
			base=vec3(.052,.009,.183);sil=vec3(.547,.076,.988);tip=vec3(1.64,.66,1.93);gilt=vec3(2.28,1.22,.339);
		}
		float span=clamp(x,0.,1.);
		float f=x*1.8-t*.53;
		float grain=wash(vec2(4.6*f,y*14.25+sin(f*4.1)));
		float wisp=wash(vec2(9.*f,y*33.11+3.*grain-t*.56));
		float vein=wash(vec2(f*15.2,y*5.27+grain));
		float q=y+.147*(.5-grain)*y+.023*(.5-wisp);
		float opening=smoothstep(.0,.27,span);
		float pearl=brush(q-.185,.012+.012*vein,px);
		float stria=brush(q-.271-.105*sin(x*6.+t)*(.68-span),.009+.011*grain,px);
		float border=brush(q-.074-.037*cos(x*7.1+t),.011,px);
		float gold=brush(q-.518-.143*sin(x*4.73+t),.011,px);
		float grainline=brush(q-.77-.113*sin(x*6.18+t*1.43),.008,px);
		float scatter=smoothstep(.31,.59,wisp*.65+.35*vein);
		float veinlight=pow(max(.0,1.-abs(q-.181)*3.93),2.1);
		float fade=clamp((.89-y)*2.6+grain-.42,0.,1.);
		float interior=smoothstep(.131,.239,q)*(1.-smoothstep(.344,1.09,q));
		float flay=smoothstep(.0,.23,(grain*.63+wisp*.37)*.467 +(.976-q)*.71-(1.-opening)*.303-.147);
		float amount=.907*interior*flay*fade+.46*veinlight+.45*pearl+.44*stria+.76*scatter*(gold+border)+grainline*.46;
		float wave=smoothstep(.0,.9,x+.062*sin(t+q*3.1));
		vec3 body=mix(base,sil,clamp(veinlight*.75+.031*wisp+.14*grain*grain+vein*interior*.048,0.,1.));
		body=mix(body,tip,veinlight*(.46+.51*wave));
		body+=tip*(stria*.48+.763*grainline)*(.385+.615*wisp);
		body+=gilt*scatter*(1.08*gold+.84*border);
		body+=vec3(1.12,1.36,1.461)*pearl*(.344+.656*vein);
		body+=sil*(wisp*wisp*.278+.017)*interior;
		body+=gilt*pow(max(.0,grain-.56)*2.,3.)*interior;
		float ends=smoothstep(.0,.057,x)*(1.-smoothstep(.966,1.,x));
		float seam=.442+.129*sin(5.73*x+t*.419)+.165*(grain-.5);
		float lace=brush(y-seam,.011+.024*wisp,px)*smoothstep(.417,.636,vein);
		body=mix(body,gilt,lace);
		float fleck=smoothstep(.677,.79,grain*.36+wisp*.64)*smoothstep(.3,.49,q);
		body+=tip*fleck*.96;
		float fracture=smoothstep(.286,.381, .348*wisp+.52*grain+.31*vein);
		amount*=mix(1.,fracture,smoothstep(.26,.719,q));
		ALBEDO=body;
		ALPHA=clamp(amount,0.,.993)*COLOR.a*ends*smoothstep(-.003,.064,y)*(1.-smoothstep(.913,1.,y));
	}
#ifdef TIDE_FRONT
	ALPHA*=fc_opacity_scale*(1.-fc_protect*fc_pose_mask(SCREEN_UV));
#endif
}
