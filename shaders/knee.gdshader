shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform mat3 below=mat3(1.);
uniform mat3 above=mat3(1.);
uniform float depth=0.;
uniform float flash=0.;
uniform vec2 fit=vec2(1.);
varying vec3 rest;
void vertex(){
 rest=VERTEX;
 float a=smoothstep(-30.,30.,rest.y);
 vec3 bx=normalize(mix(below[0],above[0],a));
 vec3 by=normalize(mix(below[1],above[1],a));
 vec3 bz=normalize(cross(bx,by));
 mat3 joint=mat3(cross(by,bz),by,bz);
 vec3 p=mix(below*vec3(0.,rest.y*fit.y,0.),above*vec3(0.,rest.y*fit.x,0.),a);
 VERTEX=p+joint*vec3(rest.x,0.,rest.z);
 NORMAL=normalize(joint*NORMAL);
}
void fragment(){
 vec3 n=normalize(NORMAL);
 float side=abs(dot(n,VIEW));
 float lam=dot(n,normalize(vec3(-.31,.65,.67)));
 float wrap=.684*smoothstep(-.727,.51,lam)+.316*smoothstep(-.14,.046,lam);
 float h=rest.y;
 float front=smoothstep(-7.,21.,rest.z);
 float cap=exp(-pow(abs(h-2.)/20.,2.))*front;
 float shadow=smoothstep(27.,92.,h);
 vec3 col=mix(vec3(.873,.458,.402),vec3(1.,.835,.748),.14+.86*wrap);
 col=mix(col,vec3(.996,.472,.438),cap*.393);
 float u=rest.x/18.;
 col*=1.-.12*(1.-smoothstep(.28,1.85,abs(h+10.-4.*u*u)))*(1.-smoothstep(.21,.831,abs(u)))*front;
 col+=vec3(.076,.096,.11)*cap*(1.-smoothstep(.7,5.1,length(rest.xy-vec2(-6.,5.))));
 col+=vec3(.082,.087,.076)*cap*(1.-smoothstep(.4,2.5,length(rest.xy-vec2(3.1,4.))));
 float aa=max(.016,.64*fwidth(lam));
 float target=.839+.135*smoothstep(-.28-aa,-.28+aa,lam);
 col*=mix(1.,target/max(.2,col.r),.84);
 col*=mix(vec3(1.),vec3(.758,.493,.527),shadow);
 col*=1.-.078*(1.-smoothstep(-44.,-35.,h));
 col*=mix(vec3(1.),vec3(.685,.586,.665),depth);
 col=mix(vec3(.303,.089,.122),col,smoothstep(.0,.135,side));
 ALBEDO=mix(col,vec3(1.65,1.17,.94),flash);
 // Orthographic relief. R = depth along camera axis, GB = view normal XY.
 if(CAMERA_VISIBLE_LAYERS==12u) {
    vec3 rel_n=normalize(NORMAL);
    if(rel_n.z<.0)rel_n=-rel_n;
    ALBEDO=vec3(clamp(.5+(VERTEX.z+4.)*.32,.01,.99),rel_n.xy*.5+.5);
 }
}
