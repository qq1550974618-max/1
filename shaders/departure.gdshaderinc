// Only the settled pose sheds. The same scalar field dates each mote and
// dissolves the exact texel in the live orthographic portrait.
float salt520(vec2 p){
 vec3 v=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
 v+=dot(v,v.yzx+33.33);
 return fract((v.x+v.y)*v.z);
}
float fleecy520(vec2 p){
 vec2 b=floor(p),u=fract(p);u=u*u*(3.-2.*u);
 return mix(mix(salt520(b),salt520(b+vec2(1.,0.)),u.x),
            mix(salt520(b+vec2(0.,1.)),salt520(b+vec2(1.)),u.x),u.y);
}
float lift_at(vec2 q,float facing){
 vec2 arc=vec2((q.x-.5)*facing,q.y-.81);
 float front=.58+arc.x*.93+arc.y*1.14;
 float veil=.21*(fleecy520(q*13.)-.5)+.13*(fleecy520(q*47.)-.5)+.097*(fleecy520(q*134.)-.5);
 return clamp(front+veil,.035,.966);
}
