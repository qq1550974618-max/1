shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled,fog_disabled,depth_draw_opaque;
uniform sampler2D painting:source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D noise_tex:filter_linear_mipmap,repeat_enable;
uniform float clock;
uniform float offset;
uniform float lift;
uniform vec3 grade;
float noise(vec2 p){return texture(noise_tex,p).r;}
void fragment(){
 vec2 p=UV;
 p+=vec2(offset,lift);
 p.x=clamp(p.x,.0001,.9999);
 p.y=clamp(p.y,.0001,.996);
 vec3 raw=texture(painting,p).rgb;
 float clouds=1.-smoothstep(.373,.568,p.y);
 if(clouds>.001)p.x-=.0033*clouds*sin(.104*clock+.67*p.y);
 float sea=smoothstep(.765,.786,p.y);
 float falls=(1.-smoothstep(.05,.21,abs(raw.b-raw.r)))*smoothstep(.211,.64,raw.b)*smoothstep(.51,.61,p.y)*(1.-sea);
 float glint=noise(p*vec2(15.9,28.1)+clock*vec2(.172,.27));
 p.x+=sea*.00136*sin(247.*p.y+clock*2.17);
 p.y+=sea*.00126*cos(93.*p.x+clock*2.51+p.y*217.);
 vec3 col=texture(painting,p).rgb;
 col+=vec3(.093,.21,.252)*falls*noise(vec2(p.x*44.63,p.y*5.22-clock*.474));
 col+=vec3(1.83,1.57,.91)*sea*smoothstep(.74,.907,glint)*(.57+.43*sin(13.*p.x+clock*.5));
 vec2 diff=(p-vec2(.093,.149))*vec2(1.92,1.);
 col+=vec3(1.,.863,.592)*exp(-dot(diff,diff)*12.)*.31;
 col=mix(col,vec3(.63,.845,.974),.043+.081*smoothstep(.32,.86,p.y));
 ALBEDO=col*grade;
}
