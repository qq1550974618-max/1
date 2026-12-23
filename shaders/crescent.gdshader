shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;
uniform sampler2D salt:repeat_enable,filter_linear_mipmap;
uniform float time;
void fragment(){
 float s=UV.x;
 float x=UV.y;
 float n=texture(salt,vec2(s*.492-time*.127,x*.107+sin(s*6.)*.033)).g;
 float grain=texture(salt,vec2(s*1.382-time*.173,x*.27)).r;
 float flow=sin(16.*s-.52*time)*.5+.5;
 // Outer bevel, torn underwash and a few discontinuous cuts inside the wake.
 float lip=.891+.012*sin(11.*s)+.019*(n-.54);
 float rim=1.-smoothstep(.012,.061,abs(lip-x));
 float halo=1.-smoothstep(.021,.206,abs(lip-x));
 float film=pow(smoothstep(.04,.92,x),1.62)*(1.-smoothstep(.854,1.,x));
 float shadow=1.-smoothstep(.74,.94,x);
 float breakage=smoothstep(.27,.65,n+.168*flow-.11);
 float furl=abs(x-(.622+.131*cos(5.18*s+.35)));
 float filament=(1.-smoothstep(.003,.024,furl))*breakage;
 float vapor=smoothstep(.194,.839,x)*shadow*smoothstep(.43,.646,n+grain*.19);
 float broken=(1.-smoothstep(.0,.018,abs(x-(.293+.253*s+.051*sin(s*9.)))))*smoothstep(.4,.66,grain);
 float flakes=smoothstep(.72,.9,grain*.62+n*.51)*smoothstep(.0,.576,x);
 vec3 color=COLOR.rgb;
 vec3 white=vec3(1.27,1.284,1.298);
 ALBEDO=mix(color*.681,white,rim*.92)+color*(.29*halo+.23*film+.86*filament+flakes*.56);
 ALPHA=clamp((.21*film+.243*halo+.62*rim+.367*filament+.102*vapor+.317*broken+flakes*.34)*COLOR.a,0.,.93);
}
