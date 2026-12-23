shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,shadows_disabled,fog_disabled;
uniform float time;
uniform sampler2D noise_field:filter_linear_mipmap,repeat_enable;
varying flat float life;
varying flat float bright;
varying flat float seed;
varying flat int kind;
varying flat int filigree;
varying flat int pigment;
varying flat float turn;
varying flat float size_px;
varying flat float kick;

// Each fragment of water has a birth point and velocity. Drag, two scales
// of rotating flow and gravity are integrated independently of its emitter.
void vertex(){
	vec3 start=MODEL_MATRIX[3].xyz;
	vec3 launch=MODEL_MATRIX[0].xyz;
	vec3 data=MODEL_MATRIX[1].xyz;
	float power=MODEL_MATRIX[2].x;
	float dt=time-data.x;
	life=clamp(dt/max(.001,data.y),.0,1.);
	seed=INSTANCE_CUSTOM.y;
	kind=int(floor(INSTANCE_CUSTOM.x+.5));
	pigment=kind/16;
	filigree=(kind/8)%2;
	kind=kind%8;
	float energy=INSTANCE_CUSTOM.z;
	float floor_y=INSTANCE_CUSTOM.w;
	if(dt<.0 || life>=1.){
		POSITION=vec4(3.,3.,3.,1.);
		bright=.0;
	}else{
		float k=1.71+2.38*seed;
		if(kind==1)k*=.62;
		float drag=1./(1.+k*dt);
		vec3 pos=start+launch*(dt*drag);
		vec3 velocity=launch*drag*drag;
		vec3 phase=vec3(7.73,9.4,11.51)*dt+start.yzx*vec3(2.57,3.9,3.4)+vec3(.0,4.1,9.43);
		float th=seed*23.421+dt*15.69;
		vec3 curl=vec3(cos(phase.x)+sin(phase.y),sin(phase.z)-cos(phase.y),cos(phase.x+phase.y));
		pos+=dt*(.61*curl+vec3(.24*sin(th),.173*cos(th),.14*sin(1.52*th)));
		velocity+=curl*.53;
		pos.y-=dt*dt*.5*data.z;
		velocity.y-=dt*data.z;
		kick=.0;
		if(pos.y<floor_y && launch.y<3. && start.y>=floor_y){
			float depth=floor_y-pos.y;
			kick=smoothstep(.0,.033,depth);
			pos.y=floor_y+min(.153,depth*.273)*exp(-depth*3.8);
			velocity.y=abs(velocity.y)*.2;
			energy*=exp(-depth*4.6);
		}
		vec4 c=VIEW_MATRIX*vec4(pos,1.);
		vec2 v=(VIEW_MATRIX*vec4(velocity,.0)).xy;
		float delta=2.*max(.2,-c.z)/(max(.001,abs(PROJECTION_MATRIX[1][1]))*VIEWPORT_SIZE.y);
		float angle=atan(v.y,v.x+.0001);
		float speed=length(v);
		float fade=1.-smoothstep(.071,1.,life);
		float pulse=.78+.22*cos(2.74*th+phase.x);
		float radius=mix(.0078,.0179,seed*seed)*(.561+.439*fade)*power;
		bright=energy*fade*pulse;
		vec2 extent=vec2(radius*(1.+.157*speed),radius);
		turn=th;
		if(kind==0){
			// Droplets smaller than a pixel lose radiance, not history.
			bright*=min(1.,radius/(.71*delta));
			extent=max(extent,vec2(.831*delta));
		}else if(kind==1){
			extent=vec2((.022+speed*(.01+.03*seed)),.0069+.006*seed)*power;
			extent.y=max(.963*delta,extent.y);
			bright*=.683;
		}else if(kind==2){
			extent=vec2(.033+.019*seed,.025+.007*seed)*power;
			angle+=life*4.7+seed*9.13;
			bright*=.724;
		}else if(kind==3){
			extent=vec2(.035+.066*seed)*power;
			angle=th*.161;
			bright*=.576;
		}else if(kind==4){
			extent=vec2(.247+.286*seed,.168+.234*seed)*power*(.53+1.32*life);
			angle+=.614*sin(phase.x)*life;
			bright=energy*pow(1.-life,1.61)*smoothstep(.0,.133,life);
		}else{
			extent=vec2(.166+.071*seed)*power;
			angle+=.913*life;
			bright*=.486;
		}
		// Variants share the simulation, age, seed and water contact. The
		// material is carried by each mote, so cancelled skills keep their tails.
		if(filigree==1){
			if(kind==1 || kind==2){
				float flutter=.29+.71*abs(cos(seed*19.37+life*5.61));
				extent=vec2(.035+.048*seed,.014+.022*seed)*power;
				extent*=vec2(kind==1?1.22:.9,flutter);
				extent.y=max(.96*delta,extent.y);
				angle+=sin(seed*14.+life*6.37)*.617+life*.89;
				bright*=1.064;
			}else if(kind==0){
				extent.x*=1.43;
				angle+=.47*sin(seed*18.+life*7.);
			}
		}
		extent.x*=1.+.694*kick;
		vec2 q=(UV*2.-1.)*extent;
		size_px=extent.y/delta;
		vec2 axis=vec2(cos(angle),sin(angle));
		c.xy+=axis*q.x+vec2(-axis.y,axis.x)*q.y;
		POSITION=PROJECTION_MATRIX*c;
	}
}
float bell(float a){return exp(-a*a);}
void fragment(){
	vec2 p=UV*2.-1.;
	float r=length(p);
	float val=0.;
	vec3 color=mix(vec3(.32,.75,1.27),vec3(1.17,1.53,1.74),seed);
	float hot=.0;
	if(kind==0){
		float f=1.-smoothstep(.26,.97,r);
		float l=bell(3.*length(p-vec2(.15,-.22)));
		val=f*(.54+1.7*l)+.37*bell(3.66*(r-.521));
		hot=1.96*l;
	}else if(kind==1){
		float v=p.y-(.391-seed*.782)*p.x*p.x;
		val=bell(v*2.127)*(.5+.47*p.x)*(1.-smoothstep(.58,1.,p.x));
		hot=.58*val;
	}else if(kind==2){
		vec2 w=p;
		w.y*=1./(.27+.73*abs(cos(1.32*turn)));
		float len=length(w);
		float lip=bell((len-.493)*6.8);
		float ray=bell(length(w-vec2(-.26,.28))*5.62);
		float inner=bell(length(w-vec2(.146,-.18))*2.12);
		val=(.38*lip+.442*inner+1.13*ray+.091*step(len,.627))*(1.-smoothstep(.56,.83,len));
		hot=ray*2.4+lip*.42;
	}else if(kind==3){
		float a=abs(p.x);float b=abs(p.y);
		float point=max(.0,1.-.71*a-1.41*b);
		float ridge=max(.0,1.-a*1.2-b*4.);
		val=point*(.24+.5*step(p.y,.0))+ridge*1.44;
		hot=.53*ridge;
	}else if(kind==4){
		vec2 drift=vec2(.078*life,-.151*life);
		vec2 coord=p*vec2(.186,.264)+vec2(seed,seed*12.61);
		vec3 a=texture(noise_field,coord+drift).rgb;
		vec3 b=texture(noise_field,coord*1.92+.269*a.xy-drift).rgb;
		float w=texture(noise_field,coord*4.76+.203*b.xy-drift*.31).r;
		float n=.38*a.r+.42*b.r+.2*w;
		float e=1.-smoothstep(.141,.98,r);
		float v=bell((n-.49)*18.);
		val=e*(.016+.411*smoothstep(.414,.72,n)+.053*v);
		color=mix(vec3(.08,.23,.391),vec3(.71,1.073,1.243),smoothstep(.27,.69,n));
	}else{
		float sparkle=pow(max(.0,1.-r),2.73)*bell(min(abs(p.x),abs(p.y))*37.);
		val=exp(-r*r*18.)*.105+sparkle*1.76;
		hot=sparkle*1.48;
	}
	if(filigree==1 && (kind==1 || kind==2)){
		// Folded, translucent willow leaves with a curved vein and tapered tips.
		float spindle=max(0.,1.-p.x*p.x);
		float vein=p.y-(.19+.19*sin(17.*seed+life*6.))*spindle;
		float cover=spindle*(.67-.22*p.x)-abs(vein);
		float aa=clamp(1.13/max(.1,size_px),.05,.6);
		float body=smoothstep(-aa*.42,aa*.58,cover)*(1.-smoothstep(.78,1.,abs(p.x)));
		float fold=smoothstep(-.12,.06,vein);
		val=body*(.47+.39*fold);
		hot=body*bell(11.*vein)*(.21+.27*seed);
	}
	ALBEDO=color+vec3(1.23,1.32,1.38)*hot+vec3(.31)*kick;
	if(pigment==1){
		ALBEDO=dot(ALBEDO,vec3(.2126,.7152,.0722))*vec3(.953,.993,1.064);
	}else if(pigment==2){
		vec3 ink=vec3(.323,.946,1.46);
		if(seed>.893)ink=vec3(.758,1.103,1.27);
		ALBEDO=color*ink+vec3(1.27,1.36,1.41)*hot+vec3(.31)*kick;
	}
	ALPHA=clamp(val*bright,.0,.74);
}
