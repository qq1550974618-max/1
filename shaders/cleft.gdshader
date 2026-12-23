shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, blend_mix, fog_disabled, shadows_disabled;
uniform sampler2D grain: repeat_enable,filter_linear_mipmap;
uniform float gait=0.;

uniform float sign_x=1.;
uniform vec2 pivot=vec2(0.0);
varying vec2 coord;
void vertex(){coord=VERTEX.xy;}
float sq(float x){return x*x;}
float gate(float v,float d){return 1.-smoothstep(d*.29,d+fwidth(v)*.6,abs(v));}
void fragment(){
	vec2 p=coord;
	p.x*=sign_x;
	float x=p.x;
	float y=p.y;
	vec3 ember=vec3(.97,.111,.017);
	vec3 honey=vec3(1.18,.497,.062);
	vec3 chalk=vec3(1.54,1.16,.487);
	vec3 gold=vec3(1.65,.83,.24);
	float a=.0;
	vec3 outc=vec3(0.);
	if(gait>=0.){
		// The vacuum around the blade condenses into an interrupted, rotating seal.
		float c=gait;
		float u=smoothstep(.0,.46,c);
		float late=smoothstep(.51,1.,c);
		vec2 s=p-pivot;
		float r=length(s);
		float theta=atan(s.y,s.x+.0001);
		float R=(1.39+.148*sin(c*3.14)+.22*(1.-late))*(.77+.23*u);
		float turn=(theta+c*2.1+c*c*.61);
		float notch=abs(fract(turn*3.819718)-.5);
		float mark=abs(fract((theta-c*2.)*1.90986)-.5);
		float ring=gate(r-R,.014)*smoothstep(.071,.147,notch);
		ring+=gate(r-R+.074,.009)*smoothstep(.17,.33,mark);
		ring+=gate(r-R-.069,.018)*smoothstep(.32,.471,mark);
		float ray=gate(r-R-.016,.062+.142*step(.423,mark))*gate(notch,.088);
		float sigil=gate(abs(r-R)+notch*.522-.099,.011)*smoothstep(.41,.44,mark);
		float coil=gate(r-R*.746-.067*sin(theta*4.+c*9.),.028)*smoothstep(.03,.78,sin(theta*3.-c*10.));
		float lit=(ring*.85+ray+sigil+coil*.89)*u*(.455+.53*late);
		float smoke=texture(grain,(s*vec2(.5,.53))*.22+vec2(.0,c*.17)).g;
		float halo=exp(-r*r*1.04)*(.24+late*.46)+exp(-sq((r-R)*4.1))*.271;
		a=min(.89,(.33+smoke*.37)*u*exp(-sq(r*.46))+lit+halo*u*.37);
		outc=mix(vec3(.089,.004,.019),ember,clamp(halo+smoke*.172,0.,1.))*u+gold*lit;
		// The fore-edge is a warning. The space behind the knight stays open.
		float lane=smoothstep(.12,.76,x)*smoothstep(.48,.98,c);
		float cut=gate(y-.016*x,.012+.0023*x);
		float mist=exp(-abs(y)*2.2);
		a=clamp(a+lane*(cut*.86+.26*mist),0.,.99);
		outc+=lane*(cut*honey+mist*vec3(.55,.03,.0));

	}
	ALBEDO=outc;
	ALPHA=a;
}
