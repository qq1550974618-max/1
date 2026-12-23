shader_type spatial;
render_mode cull_disabled,unshaded,fog_disabled,shadows_disabled;
uniform float age;
uniform float side;
varying vec3 tint;
void vertex(){
	float d=INSTANCE_CUSTOM.r;
	float t=age-.009*d-.046*INSTANCE_CUSTOM.b;
	float pass=step(0.,t)*(1.-step(.79,t));
	float l=INSTANCE_CUSTOM.g;
	float b=INSTANCE_CUSTOM.b;
	float plume=INSTANCE_CUSTOM.a;
	// Fired paving splinters tumble about two local axes. The wider faces stay in shadow.
	float a=t*(6.+17.*l)+b*11.;
	float v=t*(5.+6.*b)+2.3*l;
	mat2 rz=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
	mat2 ry=mat2(vec2(cos(v),sin(v)),vec2(-sin(v),cos(v)));
	vec3 p=VERTEX;
	p.xy=rz*p.xy;
	p.xz=ry*p.xz;
	vec3 n=NORMAL;
	n.xy=rz*n.xy;n.xz=ry*n.xz;
	p.x+=side*(d+(1.+l*2.3)*t);
	p.y+=.022+(1.86+6.1*plume)*t-12.2*t*t;
	p.z+=(b-.5)*2.37+(l-.5)*t*3.03;
	VERTEX=pass>0.?p:vec3(0.,-2.,0.);
	float light=max(0.,dot(n,normalize(vec3(-side,.61,.46))));
	tint=mix(vec3(.022,.012,.024),vec3(.25,.054,.01),light);
	tint+=vec3(1.72,.436,.024)*smoothstep(.51,.85,light)*exp(-max(0.,t)*3.64);
	tint+=vec3(.94,.19,.024)*step(.83,plume)*exp(-max(0.,t)*5.22);
}
void fragment(){ALBEDO=tint;}
