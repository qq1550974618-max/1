float line(float x, float w){return 1.-smoothstep(w,w+max(.001,fwidth(x)*.7),abs(x));}
void fragment(){
	float u=UV.x;
	float v=UV.y;
	float id=UV2.x;
	vec3 gold=vec3(.654,.348,.103);
	vec3 wine=vec3(.26,.007,.021);
	vec3 col=vec3(.006,.004,.014);
	float alpha=1.;
	if(id<.5){
		float f=u*12.;
		float rib=abs(fract(f)-.5)*2.;
		float facet=.45+.44*cos(f*6.283185-1.9);
		float sheen=.16+.78*pow(max(0.,sin(u*3.14+v*1.4-.18)),3.);
		float wood=line(rib-1.,.062);
		vec3 silk=mix(vec3(.008,.006,.013),vec3(.044,.037,.052),facet*sheen);
		col=mix(silk,vec3(.002,.001,.004),wood);
		col+=vec3(.021,.016,.014)*line(rib-.855,.021)*v;
		if(v<.296){alpha=wood;col=mix(vec3(.009,.005,.009),gold*.45,smoothstep(.16,.31,v));}
		float tip=u*7.;
		float d=fract(tip)-.5;
		float scallop=sqrt(max(0.,1.-4.*d*d));
		float h=(v-.792)*5.;
		if(v>.792){
			// Eyelets and a little loop stitch cut out of black tulle.
			float r=length(vec2(d*2.,h));
			float edge=line(r-.936,.074);
			float yarn=line(abs(fract(tip*2.+h)-.5),.079)+line(abs(fract(tip*2.-h)-.5),.071);
			float daisy=line(r-.586+.111*sin(atan(h,d+.00001)*6.),.047);
			float knot=line(r-.33,.073);
			alpha=clamp(.136+.411*yarn+edge+daisy+knot+wood*.62,.0,1.)*step(h,.46+.55*scallop);
			col=vec3(.004,.002,.006)+vec3(.024,.021,.027)*(edge+daisy);
		}
		float hem=.775-.046*scallop;
		col=mix(col,vec3(.002,.001,.004),line(v-hem,.021));
		col+=gold*.65*(line(v-hem-.013,.002)*.526+line(v-.32,.004))*.518;
		col+=vec3(.143,.076,.025)*line(v-.698-.007*cos(f*3.142),.003)*wood;
		if(min(u,1.-u)<.022){col=vec3(.002,.002,.004)+vec3(.035,.027,.022)*line(u-.017,.004);alpha=step(v,.926);}
	}else if(id<1.5){
		col=wine*(.46+.52*sin(v*3.14)+.16*sin(v*12.+u*1.19))*(.69+.36*sin(u*4.3));
		col+=vec3(.11,.012,.018)*line(v-.27-.099*u,.13);
		col=mix(vec3(.032,.002,.011),col,smoothstep(.0,.13,min(v,1.-v)));
	}else if(id<2.5){
		float thread=fract(u*8.+.13*sin(v*5.));
		col=gold*(.291+.47*thread+.26*cos(u*8.))*(.64+.46*v);
		col+=vec3(.24,.203,.102)*line(v-.287,.057);
		col*=1.-.46*line(v-.35,.04);
		alpha=step(v,.937+.063*thread);
	}else if(id<3.5){
		float r=length(UV-.5);
		alpha=1.-smoothstep(.432,.486,r);
		col=mix(gold,vec3(.138,.011,.013),step(r,.316));
		col+=vec3(1.,.62,.325)*.648*line(length(UV-vec2(.366,.372)),.126);
	}else{
		col=vec3(.19,.062,.015);
	}
	ALBEDO=col;
	ALPHA=alpha*COLOR.a;
#ifdef TIDE_FRONT
	ALPHA*=fc_opacity_scale*(1.-fc_protect*fc_pose_mask(SCREEN_UV));
#endif
}
