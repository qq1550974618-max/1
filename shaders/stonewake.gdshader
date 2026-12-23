shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,fog_disabled;
uniform sampler2D grain : repeat_enable,filter_linear;
uniform float charge=0.;
uniform float origin=0.;
uniform float hit_age=-1.;
varying vec2 stone;
void vertex(){stone=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
vec2 vein(vec2 coord){
	vec2 id=floor(coord), ft=fract(coord);
	vec2 nearest=vec2(10.);
	for(int x=-1;x<2;x++){
		for(int y=-1;y<2;y++){
			vec2 box=vec2(float(x),float(y));
			vec2 c=box+.16+.68*fract(sin(vec2(dot(box+id,vec2(19.1,73.6)),dot(box+id,vec2(61.8,11.15))))*11421.47)-ft;
			float r=dot(c,c);
			nearest=vec2(min(nearest.x,r),min(nearest.y,max(nearest.x,r)));
		}
	}
	return sqrt(nearest);
}
void fragment(){
	vec2 p=stone;
	float time=max(0.,hit_age);
	float dist=abs(p.x-origin);
	float n=texture(grain,p*vec2(.13,.21)).r;
	float chips=texture(grain,p*vec2(.5,.84)).r;
	vec2 stones=vein(p*vec2(1.34,1.6)+.264*vec2(n,chips));
	float edge=stones.y-stones.x;
	float w=clamp(.011+fwidth(edge)*.35,.016,.071);
	float main=1.-smoothstep(.006,w,edge);
	float cover=(1.-smoothstep(.96,1.,abs(UV.y-.5)*2.));
	float buildup=charge*(.32+.68*smoothstep(.11,.83,n))*(.71+.29*sin(2.72*p.x-18.*charge));
	float burst=0., ember=.0;
	if(hit_age>=0.){
		float age=max(.0,time-.049*smoothstep(0.,12.,dist));
		burst=(1.-smoothstep(.03,.284,age))*(.39+.61*chips);
		ember=(1.-smoothstep(.265,.4,time))*(.79+.21*cos(23.*age+dist*1.34));
		buildup=0.;
	}
	float glow=exp(-edge*10.67);
	vec3 bed=vec3(1.1,.191,.031)*(buildup+.93*ember)*(glow*.68+main*1.18);
	vec3 flame=burst*(vec3(1.71,.391,.039)*(.26+glow)+vec3(2.82,1.87,.632)*main);
	ALBEDO=bed+flame;
	ALPHA=cover;
}
