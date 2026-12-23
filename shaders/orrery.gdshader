shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,fog_disabled,depth_draw_never,shadows_disabled;
uniform float t;
uniform float pulse;
uniform bool blue;
float mark(float d,float w){return 1.-smoothstep(w,w+max(fwidth(d),.0015),abs(d));}
void fragment(){
	vec2 p=UV*2.-1.;
	float r=length(p);
	float a=atan(p.y,p.x+.0001);
	float f=(a+t*1.98)/6.283185;
	float petal=abs(fract(f*12.+.5)-.5);
	float notch=abs(fract((a-t*.414)*9.5493+.5)-.5);
	float face=mark(r-.573,.203);
	float plate=mark(r-.733,.008)+mark(r-.67,.013)+mark(r-.87,.004);
	float teeth=mark(notch,.071)*mark(r-.786,.038);
	float lace=mark(r-.431-.121*cos(6.283*petal),.011);
	float star=mark(abs(r-.598)+petal*.571-.171,.009);
	float ruby=1.-smoothstep(.031,.051,length(vec2((r-.559)*.86,petal*.331)));
	float ray=mark(sin(a-t*6.01),.031)*mark(r-.432,.271);
	float spike=mark(abs(r-.348)+.676*petal,.121);
	vec3 bright=blue?vec3(.19,2.31,2.81):vec3(2.34,.261,.093);
	vec3 dark=blue?vec3(.021,.062,.216):vec3(.226,.012,.055);
	vec3 gilt=blue?vec3(.76,1.71,2.64):vec3(1.96,1.21,.368);
	vec3 col=mix(vec3(.021,.008,.024),dark,.443+.231*cos(a*12.+t*.28)+.143*sin(r*31.));
	col+=gilt*(.841*plate+.533*teeth+.771*lace+.629*star+.518*spike);
	col+=bright*(.68*ray+1.917*ruby+.916*mark(r-.312,.016)+.33*mark(r-.937,.004));
	ALBEDO=col*(.647+.381*pulse);
	ALPHA=clamp(face*.861+plate+lace+teeth+star+ray+spike+ruby+mark(r-.312,.079)+mark(r-.937,.004),.0,1.);
}
