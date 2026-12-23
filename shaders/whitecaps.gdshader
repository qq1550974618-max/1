shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never,fog_disabled;
uniform sampler2D haze:repeat_enable,filter_linear_mipmap;
uniform float clock;
uniform vec3 hero;
varying float above;
void vertex(){above=(MODEL_MATRIX*vec4(VERTEX,1.)).y;}
void fragment(){
 vec2 p=UV;
 float u=p.x;
 float f=p.y;
 float n=texture(haze,vec2(u*.829-clock*.16,1.524*f+u*.473)).r;
 float j=texture(haze,vec2(u*2.332+clock*.328,6.317*f+1.641*u)).r;
 float c=texture(haze,vec2(u*1.367-clock*.27,f*12.65-clock*.314)).r;
 float rip=.178*(n-.5)+.111*(j-.5)+.021*sin(u*52.+f+clock*11.);
 float lip=.837+.58*rip;
 float edge=1.-smoothstep(.012,.121,abs(f-lip));
 float foam=1.-smoothstep(.0005,.032,abs(f-lip+.034*(c-.5)));
 float spray=smoothstep(.568,.83,j*.64+n*.36)*smoothstep(.08,.31,f);
 float secondary=1.-smoothstep(.0,.021,abs(f-.677-rip));
 float dust=smoothstep(.541,.81,c*.582+j*.418);
 float wash=smoothstep(.0,.342,clamp(f+rip-.185,.0,1.))*(1.-smoothstep(lip-.006,lip+.042,f));
 float strip=1.-smoothstep(.0,.014,abs(f-.443-rip-.11*(n-.5)));
 vec3 bright=mix(vec3(1.,.684,.292),vec3(1.295,.267,.047),COLOR.b);
 vec3 smoke=mix(vec3(.161,.092,.067),vec3(.297,.031,.054),COLOR.b);
 vec3 blade=mix(smoke,bright,smoothstep(.392,.952,f+.89*rip));
 blade*=.481+.717*n;
 blade+=vec3(1.05,.712,.363)*edge*.79;
 blade+=vec3(1.401,1.121,.873)*foam+bright*(secondary*.581+strip*.72);
 blade+=bright*(dust+spray);
 float alpha=.31*wash+.49*edge+.713*foam+.398*spray+.23*secondary+.194*strip+.491*dust*wash;
 alpha*=smoothstep(.0,.26,f)*(1.-smoothstep(.896,1.,f));
 if (COLOR.r<.5) {
   // Smoked red enamel inside, a narrow white-hot rim and broken gold flakes outside.
   float end=smoothstep(.0,.84,COLOR.a);
   float v=f-.018*(n-.5)-.007*sin(u*11.+clock*4.);
   float k=v-.881;
   float rim=1.-smoothstep(.008,.030,abs(k));
   float glint=exp(-abs(k)*13.);
   float shade=.31*n+.43*c+.26*j;
   float torn=.153*(n-.48)+.148*(j-.49)+.27*(1.-end);
   float flank=smoothstep(.02,.34,v-torn)*(1.-smoothstep(.84,.906,v));
   float bleed=smoothstep(.26,.73,shade-.16*torn);
   float vein=1.-smoothstep(.003,.021,abs(v-.691+.055*sin(u*4.)+.039*(c-.5)));
   float echo=1.-smoothstep(.0,.016,abs(v-.943-.012*(j-.5)));
   float inner=1.-smoothstep(.005,.023,abs(v-.278-.13*(n-.5)-.046*cos(u*12.)));
   float spots=smoothstep(.61,.777,j*.67+c*.33)*smoothstep(.28,.89,v);
   vec3 flaw=mix(vec3(.127,.004,.017),vec3(.246,.006,.019),COLOR.b);
   vec3 enamel=mix(flaw,vec3(.81,.068,.018),smoothstep(.243,.96,v+.18*(shade-.42)));
   enamel*=.71+.47*bleed;
   blade=enamel+vec3(.85,.236,.026)*(glint+.6*inner+.65*vein)*(.57+.6*bleed);
   blade+=vec3(1.9,1.64,.741)*rim+vec3(1.1,.751,.111)*(spots+.59*echo*bleed);
   alpha=flank*(.245+.325*bleed+.159*end)+.19*glint+.857*rim+bleed*(.267*vein+.47*echo+.21*inner)+.55*spots;
   alpha*=1.-smoothstep(.968,1.,v);
 }
 if (COLOR.g<.5) {
   float crest=f-.79+.29*rip;
   float core=1.-smoothstep(.009,.076,abs(crest));
   float wake=1.-smoothstep(.03,.48,abs(crest));
   float flakes=smoothstep(.498,.817,n*.29+j*.71);
   float filament=1.-smoothstep(.012,.056,abs(f-.493+.064*(c-.5)));
   float cutout=smoothstep(.0,.18,f)*(1.-smoothstep(.908,1.,f));
   blade=mix(vec3(.451,.131,.041),bright,wake)+vec3(1.07,.865,.456)*core+flakes*bright*.46;
   alpha=cutout*(.6+.4*n)*(.23*wake+.81*core+.618*filament*flakes+.161*flakes);
 }
 ALBEDO=blade;
 ALPHA=clamp(alpha*COLOR.a,.0,.848)*smoothstep(-.037,.049,above);
}
