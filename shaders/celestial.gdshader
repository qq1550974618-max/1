shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never,fog_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap,repeat_enable;
uniform float phase=0.;
uniform float depth=0.;
uniform float enemy=0.;
uniform float drift=0.;
uniform float orient=1.;

float star_hash(vec2 uv){
 vec3 n=fract(uv.xyx*vec3(.1337,.117,.1047));
 n+=dot(n,n.zxy+33.31);
 return fract((n.x+n.y)*n.z);
}
float band(float v,float w){
 return 1.-smoothstep(.0,w+fwidth(v)*.575,abs(v));
}
float grain(vec2 p){
 float a=texture(noise_tex,.716*p).r;
 float b=texture(noise_tex,p*1.33+vec2(.114,.638)).g;
 float c=texture(noise_tex,p*3.74+b*.018).r;
 return .51*a+.311*b+.179*c;
}
float dust(vec2 p,float n,float time){
 vec2 id=floor(p*n);
 vec2 q=fract(p*n)-.5;
 float h=star_hash(id), d=star_hash(id+21.);
 q+=vec2(d-.5,h-.5)*.682;
 float k=exp(-dot(q,q)*384.)+.14*exp(-dot(q,q)*84.);
 return k*step(.83,h)*(.61+.382*sin(13.44*h+time*4.14+21.*d));
}
void fragment(){
 vec2 q=(UV-.5)*vec2(1.7777778,-1.);
 float t=phase;
 float iris=smoothstep(.185,.43,t);
 vec2 dir=vec2(orient,1.);
 vec2 center=mix(vec2(.31,.075),vec2(-.037,.119),iris)*dir;
 center+=vec2(.076*orient,-.056)*smoothstep(.5,.71,t);
 vec2 uv=q-center;
 float f=drift;
 vec2 cloud=q*vec2(.51,1.36)+vec2(f*.013,f*.026);
 float h=grain(cloud*.924);
 float m=grain(cloud*1.73-vec2(f*.017,.0));
 float warm=enemy;
 vec3 base=mix(vec3(.004,.009,.036),vec3(.026,.003,.021),warm);
 vec3 glint=mix(vec3(.047,.327,.606),vec3(.766,.031,.033),warm);
 vec3 silver=mix(vec3(.53,.925,1.12),vec3(1.48,.677,.254),warm);
 vec3 rose=mix(vec3(.396,.071,.376),vec3(.676,.139,.021),warm);
 float size=mix(.537,.301,iris)+.024*sin(t*9.);
 float r=length(uv)/size;
 float a=atan(uv.y,uv.x);
 float au=a/TAU+.5;
 float baroque=smoothstep(.38,.77,h+.18*m);
 vec3 nebula=glint*baroque*baroque*.27+rose*pow(max(.0,m*.811+q.y*.243),3.)*.57;
 vec3 col=base+nebula;
 col+=silver*(dust(q+f*.004,33.,f)*.87+dust(q-f*.006,16.,f)*.69);
 float ridges=texture(noise_tex,vec2(au*3.+.02*t,r*.147)).g;
 float halo=exp(-abs(r-1.)*3.5);
 col+=glint*(.12+.79*ridges*ridges)*halo;
 col+=silver*exp(-abs(r-1.)*29.)*.32;
 col+=rose*pow(max(0.,.5+.5*cos(a*6.-f)),9.)*.124*halo;
 float stone=grain(uv*1.64+vec2(.9,.04*t));
 vec3 pearl=mix(silver*.46,silver*1.17,smoothstep(.137,.886,stone));
 pearl*=.7+.2*grain(uv*7.)+.33*pow(clamp(r,0.,1.),3.);
 vec2 axis=uv/size+vec2((.52-.87*t)*orient,.123-.071*iris);
 float bite=1.-smoothstep(.843,.858,length(axis));
 vec3 ink=base+nebula*.31+glint*.073*stone;
 pearl=mix(pearl,ink,bite*(.883+.117*warm));
 pearl+=silver*.58*band(length(axis)-.864,.015);
 // Eclipse at contact. Both facings describe the very same orbital phase.
 float eclipse=smoothstep(.656,.711,t)*(1.-smoothstep(.734,.782,t));
 pearl=mix(pearl,base*.81+glint*.017,eclipse*.987);
 col=mix(col,pearl,1.-smoothstep(.997,1.005,r));
 col+=eclipse*(vec3(1.1,.676,.189))*exp(-abs(r-1.)*63.);
 vec3 gilt=vec3(1.19,.783,.39);
 float rings=band(r-1.,.011)+.42*band(r-1.046,.004)+.57*band(r-1.187,.006);
 float polar=au*24.+.31*orient*f;
 float frac=fract(polar)-.5;
 float lobes=band(length(vec2(frac*.286,(r-1.095)*1.65))-.128,.0065);
 float bead=band(length(vec2(frac*.79,(r-1.187)*1.13)),.027);
 float index=band(fract(au*120.+1.55*orient*f)-.5,.033)*(1.-smoothstep(.019,.026,abs(r-1.24)));
 float rays=band(sin(12.*a+.31*TAU*orient*f),.022)*smoothstep(1.19,1.25,r)*(1.-smoothstep(1.58,1.91,r));
 col+=gilt*(rings*.62+bead*1.63+lobes*.378+index*.32+rays*.212);
 float border=1.-smoothstep(.09,.52,abs(q.y+.46));
 col=mix(col,base+rose*m*.21,border*smoothstep(.264,.744,h+.24*m));
 col*=1.-.47*smoothstep(.42,.967,length(q));
 ALBEDO=col;
 ALPHA=depth;
}
