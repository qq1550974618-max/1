shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,fog_disabled,depth_draw_never,shadows_disabled;
uniform float beat;
varying float flicker;
varying float mode;
varying float hue;
varying float seed;
varying float age;
void vertex(){
	vec3 origin=MODEL_MATRIX[3].xyz;
	vec3 velo=MODEL_MATRIX[0].xyz;
	vec3 data=MODEL_MATRIX[1].xyz;
	float t=beat-data.x;
	age=clamp(t/max(.001,data.y),.0,1.);
	seed=INSTANCE_CUSTOM.z;
	hue=INSTANCE_CUSTOM.x;
	mode=INSTANCE_CUSTOM.y;
	if(t<.0 || age>=1.){
		POSITION=vec4(3.,3.,3.,1.);
		flicker=.0;
	}else{
		float drag=1.396+1.82*seed;
		float k=1./(1.+t*drag);
		float phase=seed*71.12+age*6.19;
		vec3 pos=origin+velo*t*k;
		vec3 d=velo*k*k;
		pos.y-=.49*data.z*t*t;
		d.y-=data.z*t;
		// A low-frequency orbit and a faster sinusoidal curl.
		pos+=vec3(sin(phase),cos(phase*.62),sin(phase*.9))*t*(.389+.52*seed);
		pos+=vec3(-d.y,d.x,0.)*t*(.19*cos(phase*.561));
		vec4 center=VIEW_MATRIX*vec4(pos,1.);
		vec3 v=(VIEW_MATRIX*vec4(d,.0)).xyz;
		float bright=.737+.26*cos(phase*2.42);
		float size=INSTANCE_CUSTOM.w*(.46+.62*sqrt(1.-age));
		flicker=(1.-smoothstep(.148,.984,age))*bright;
		vec2 dim=vec2(.031);
		float roll=atan(v.y,v.x+.0001);
		if(mode<.5){
			dim=vec2(.057+length(v.xy)*.016,.011+.006*seed);
			flicker*=1.19;
		}else if(mode<1.5){
			dim=vec2(.041+.028*seed);
		}else if(mode<2.5){
			float curl=phase*1.163;
			roll+=age*5.12+seed*4.;
			dim=vec2(.049+.021*seed,.027*(.126+.874*abs(sin(curl))));
		}else{
			roll=.11*phase;
			dim=vec2(.076,.054)*(.82+.19*sin(phase*1.3));
		}
		vec2 basis=vec2(cos(roll),sin(roll));
		vec2 q=(UV*2.-1.)*dim*size;
		center.xy+=basis*q.x+vec2(-basis.y,basis.x)*q.y;
		POSITION=PROJECTION_MATRIX*center;
	}
}
void fragment(){
	vec2 p=UV*2.-1.;
	float r=length(p);
	float glow=exp(-r*r*5.43);
	float shape=glow;
	float bright=.0;
	if(mode<.5){
		float tail=pow(max(.0,.5+.5*p.x),.728);
		shape=(1.-smoothstep(.144,.74,abs(p.y)))*tail*(1.-smoothstep(.6,.96,p.x));
		bright=exp(-abs(p.y)*8.)*tail;
	}else if(mode<1.5){
		shape=.24*glow+exp(-r*r*36.);
		bright=exp(-r*r*56.);
	}else if(mode<2.5){
		float shape1=abs(p.y-.25*p.x*p.x);
		float y=abs(p.x);
		shape=(1.-smoothstep(.65,.76,shape1+y*y*.69))*(1.-smoothstep(.751,.978,y));
		bright=(1.-smoothstep(.016,.12,shape1))*(1.-y);
	}else{
		shape=exp(-min(abs(p.x),abs(p.y))*22.)*pow(max(.0,1.-r),1.146)+glow*.19;
		bright=glow;
	}
	vec3 tint=vec3(.176,1.262,2.413);
	if(hue>.5)tint=vec3(.967,1.364,2.117);
	if(hue>1.5)tint=vec3(2.53,1.033,.144);
	if(hue>2.5)tint=vec3(.475,.586,2.676);
	if(hue>3.5)tint=vec3(1.989,2.173,2.366);
	if(hue>4.5)tint=vec3(.066,2.481,1.672);
	if(hue>5.5)tint=vec3(2.566,.201,.031);
	ALBEDO=tint*(.528+.31*seed)+vec3(1.821,1.699,1.414)*bright;
	ALPHA=shape*flicker;
}
