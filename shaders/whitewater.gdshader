shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,fog_disabled,depth_draw_never,shadows_disabled;
uniform sampler2D noise_field:filter_linear_mipmap,repeat_enable;
uniform float softness=1.;
uniform bool palm_palette=false;
float strand(float d, float radius,float aa){
	float v=d/max(aa,radius);
	return exp(-v*v)*min(1.,radius/max(.001,aa));
}
void fragment(){
	float x=UV.x,y=UV.y,t=UV2.y;
	float fx=clamp(fwidth(y)*.61,.0007,.131);
	float kind=UV2.x;
	vec2 path=vec2(.613*x-.171*t,.257*y+.092*t);
	vec3 wave=texture(noise_field,path*vec2(.77,1.74)).rgb;
	vec3 fold=texture(noise_field,vec2(x*.96-t*.266,y*.731+t*.079)+.193*wave.gr).rgb;
	vec3 eddy=texture(noise_field,vec2(x*2.113-t*.47,y*2.23)+wave.rg*.207+fold.gr*.086).rgb;
	float f=.41*wave.r+.37*fold.r+.22*eddy.r;
	float flow=y+.29*(wave.r-.5)*(.123+y)+.061*(fold.r-.5)*(.119+y);
	float wet=.57*wave.r+.25*fold.r+.18*eddy.g;
	float bow=sin(x*5.49-t*.37);
	float spine=.197+.055*bow+.041*(wave.g-.5);
	float lead=flow-spine;
	// The moon return paints an inward-facing crescent. Keep the
	// narrow glint at its cutting edge and carry light into the body.
	bool moon=palm_palette && kind==3.;
	float inside=moon?smoothstep(-.009,.037,lead):0.;
	float rim=strand(lead,(.015+.016*wet)*(1.+.87*inside),fx);
	float back=strand(lead-.057-.038*bow,.006+.014*f,fx);
	float second=strand(lead-.126-.19*wave.g,.005+.009*wet,fx);
	float glimmer=smoothstep(.386,.68,eddy.r*.4+fold.r*.6);
	float ooze=smoothstep(.394,.697,f);
	float brine=exp(-abs(lead)*12.);
	float fume=exp(-abs(lead-.124)*6.61);
	float trail=pow(max(.0,x),1.043);
	float tails=.11+.89*smoothstep(.016,.716,x+.29*(f-.47));
	float progress=smoothstep(.0,.081,x)*(1.-smoothstep(.925,1.,x));
	float body=1.-smoothstep(.44,.944,y);
	float film=brine*(.092+.248*ooze)+fume*(.014+.209*ooze);
	if(moon){
		float veil=1.-smoothstep(.045,.254+.075*ooze,lead);
		film+=inside*veil*(.248+.205*glimmer)*(.61+.39*bow);
	}
	float foam_mask=smoothstep(.473,.666,wet*.75+eddy.r*.25);
	float glints=(.066+1.23*glimmer)*back+.73*second*foam_mask;
	float falloff=mix(.141,.861,trail)*(.52+.48*ooze);
	float coverage=clamp(film+glints+rim*falloff,.0,1.);
	float crest=max(rim,max(back*.73,glints));
	vec3 body_col=mix(vec3(.096,.28,.483),vec3(.81,1.266,1.643),clamp(brine*.64+ooze*.72,.0,1.));
	if(kind==1. || kind==4.)body_col=mix(body_col,vec3(.917,1.148,1.31),.57);
	vec3 hot=mix(vec3(1.114,1.622,1.832),vec3(2.01,2.086,2.127),smoothstep(.341,.831,wet));
	ALBEDO=mix(body_col,hot,clamp(crest*.74+glimmer*.171,.0,1.));
	// Pigments only. The wet brush masks and silhouette stay common.
	bool silver=kind==8. || kind==9.;
	if(silver || (palm_palette && (kind==3. || kind==4.))){
		vec3 deep=silver?vec3(.136,.153,.192):vec3(.024,.124,.343);
		vec3 tide=silver?vec3(.758,.821,.911):vec3(.108,.71,1.44);
		vec3 nacre=silver?vec3(2.063,2.109,2.166):vec3(.758,1.914,2.15);
		float surf=clamp(.21*glimmer+.64*brine+.23*wet,.0,1.);
		vec3 paint=mix(deep,tide,surf);
		paint=mix(paint,nacre,smoothstep(.52,1.,rim)*(.42+.53*wet));
		float metal=smoothstep(.43,.83,glimmer)*(.19*second+back*(silver?(kind==9.?.88:.28):.91));
		paint=mix(paint,silver?vec3(1.21,1.26,1.34):vec3(.817,1.39,1.74),clamp(metal,.0,1.));
		ALBEDO=paint+(silver?vec3(.648,.658,.675):vec3(.48,.66,.74))*rim*rim*glimmer;
	}
	ALPHA=softness*coverage*COLOR.a*progress*tails*body*smoothstep(.0,.137,y);
}
