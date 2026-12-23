shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform float flash=0.;
uniform float ambient=1.;
void fragment(){
 vec3 n=normalize(NORMAL);
 if(n.z<0.)n=-n;
 float r=UV.y;
 float y=sin(UV.x*6.28318531);
 float top=.5-.5*y;
 float u=cos(UV.x*6.28318531);
 float lip=smoothstep(.412,.59,r)*(1.-smoothstep(.69,.786,r));
 float ridge=smoothstep(.212,.346,r)*(1.-smoothstep(.334,.426,r));
 float key=dot(n,normalize(vec3(-.33,.59,.726)));
 vec3 skin=mix(vec3(.792,.351,.306),vec3(1.,.745,.64),smoothstep(-.66,.92,key));
 vec3 bowl=mix(vec3(.93,.441,.336),vec3(.523,.135,.107),top*.80+.20*(1.-smoothstep(.0,.48,r)));
 vec3 col=mix(bowl,skin,clamp(lip+.46*ridge+.22*(1.-top),0.,1.));
 col=mix(col,vec3(.495,.14,.12),smoothstep(.71,.834,r)*.68);
 float helix=smoothstep(.2,.33,r)*(1.-smoothstep(.35,.425,r))*(1.-smoothstep(.25,.95,u+.25*y));
 col=mix(col,vec3(1.,.642,.525),.54*helix);
 col*=1.-.211*top*top-.125*smoothstep(.44,.95,u);
 col*=vec3(1.,.97,.997);
 ALBEDO=mix(col*ambient,vec3(1.39,1.14,1.04),flash);
 if(CAMERA_VISIBLE_LAYERS==12u)ALBEDO=vec3(clamp(.5+(VERTEX.z+4.)*.32,.01,.99),n.xy*.5+.5);
}
