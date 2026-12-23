shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform sampler2D book: source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D noise_tex: filter_linear_mipmap,repeat_enable;
uniform int band=0;
uniform float time=0.;
uniform float eclipse=0.;
uniform float clock_veil=0.;
uniform float air=1.;
uniform float heat=1.;
uniform float sky_gain=1.;
uniform float light=1.;
uniform float storm=0.;
uniform vec3 sky:source_color=vec3(.16,.31,.51);
uniform vec3 candle:source_color=vec3(1.,.42,.14);
uniform vec3 moon:source_color=vec3(.2,.61,.83);
uniform float bias=0.;
uniform vec2 hero;
uniform vec3 surge=vec3(0.);
uniform float soft=.0;
uniform vec2 dip;
uniform vec2 canvas;
uniform float extension=0.;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
float circle_glow(vec2 p,vec2 a,vec2 r){
 vec2 d=(p-a)/r;
 return exp(-dot(d,d));
}
float segment(vec2 q,vec2 end){
 return length(q-end*clamp(dot(q,end)/dot(end,end),0.,1.));
}
void fragment(){
 vec2 xy=dip+UV*(canvas+vec2(extension,0.));
 vec2 uv=UV;
 // The old bridge artwork ends at the crown of the last arch. Finish its other half.
 if(band==5){uv.x=1.-abs(1.-UV.x*(1.+extension/canvas.x));}
 vec3 pat=texture(noise_tex,xy*vec2(.153,.164)).rgb;
 float age=texture(noise_tex,xy*.392).r;
 float f=texture(noise_tex,xy*vec2(.048,.079)+vec2(time*.003,0.)).r;
 float vapour=texture(noise_tex,xy*vec2(.063,.186)+vec2(time*.009,-time*.003)).g;
 float dark=smoothstep(.08,.86,f+.16*(vapour-.5));
 if(band==0){
  uv+=vec2(.0031*(sin(.099*time+xy.y*.22)+f-.5),.0015*cos(.17*time+xy.x));
 }
 if(band==6){
  uv.x+=.0012*(sin(.73*time+xy.x*1.9)*.44+.5*sin(time*.47+xy.y+xy.x*.53));
  uv.y+=.0023*sin(.97*time+xy.x*2.3+xy.y*.71);
 }
 vec4 t=texture(book,uv,soft);
 if(t.a<.012)discard;
 vec3 c=t.rgb;
 float y=xy.y;
 float fog=0.;
 float gleam=0.;
 float local=0.;
 float coverage=t.a;
 float nave=1.-smoothstep(5.2,11.38,abs(wp.x-.42));
 float heatbox=smoothstep(17.74,25.26,wp.x)*(1.-smoothstep(31.74,38.12,wp.x));
 float west=smoothstep(35.04,44.27,wp.x);
 float grove=wp.x+wp.y*.34-29.87;
 float leafy=texture(noise_tex,vec2(grove*.169+time*.0025,.024*wp.y+.38)).g;
 float manse=wp.x-.69*wp.y-10.53;
 float breakin=exp(-.091*manse*manse);
 float sunlight=heatbox*exp(-.041*grove*grove);
 float moonward=exp(-.064*(wp.x-.297*wp.y+.71)*(wp.x-.297*wp.y+.71));
 float open_air=clamp(nave*moonward+sunlight+breakin*.64,0.,1.);
 float through=circle_glow(xy,vec2(.68,3.46),vec2(3.05,3.44));
 if(band==0){
  c*=mix(vec3(.27,.36,.49),vec3(.61,.86,1.),dark);
  c+=moon*.06*(.47+f);
  c+=storm*vec3(.27,.365,.479)*smoothstep(.2,.8,pat.r);
  c*=sky_gain;
 }else if(band==1){
  fog=air*(.034+.41*smoothstep(3.,9.6,y)*(.64+.74*vapour));
  c*=vec3(.46,.55,.65)*sky_gain;
  c+=vec3(.11,.21,.27)*.22*storm;
 }else if(band==2){
  float gate=through+.31*circle_glow(xy,vec2(.68,7.26),vec2(2.79,2.3));
  float narrow=circle_glow(xy,vec2(.6,5.46),vec2(1.6,3.9));
  float stained=smoothstep(.021,.388,c.b);
  c*=.20+.31*dark+.18*gate;
  c+=c*stained*(.35+.36*gate+.21*narrow)*sky_gain;
  c+=moon*(.006+.044*through+.067*narrow)*light;
  c+=vec3(.13,.15,.17)*storm*stained;
  fog=air*mix(.082,.32,smoothstep(6.12,10.,y))*(.51+.77*f);
 }else if(band==3){
  float lit=circle_glow(xy,vec2(1.1,4.6),vec2(3.9,5.2))+.76*circle_glow(xy,vec2(21.11,7.76),vec2(4.,3.5));
  float damp=smoothstep(.14,.75,c.b);
  float stain=.36+.38*smoothstep(.18,.75,age+.26*pat.g);
  float occlusion=1.-.38*(1.-smoothstep(.15,.73,pat.r+.13*f));
  c*=stain*(.46+.32*dark+.21*lit)*occlusion;
  c+=moon*(.008+.018*lit)*light;
  c+=c*(.74*damp+storm*.61)*sky_gain;
  fog=air*mix(.021,.174,smoothstep(5.4,10.01,y))*(.39+.92*vapour);
 }else if(band==4){
  float offset=leafy*.88-.17;
  float dust=.28+.67*dark+.41*max(0.,offset);
  c*=vec3(.73,.84,.94)*dust;
  fog=air*.047*(.21+vapour);
 }else if(band==5){
  float rim=1.-smoothstep(9.95,10.9,y);
  c*=vec3(.49,.52,.76)*(.57+pat.g*.68+rim*.57);
  c+=moon*min(1.,rim)*.014;
  c+=vec3(.088,.035,.012)*max(0.,sin(1.12*xy.x-.023*time)-.72)*rim;
 }else if(band==6){
  c*=vec3(.32,.36,.48)*(.49+.58*f);
  float border=max(1.-smoothstep(1.07,3.36,y),smoothstep(10.36,11.67,y));
  float centre=1.-smoothstep(8.72,10.45,y);
  float shell=1.-smoothstep(5.69,7.64,y);
  float avoid=1.-smoothstep(.5,1.71,abs(wp.x-hero.x));
  coverage*=max(shell,border)*smoothstep(4.9,12.7,CAMERA_POSITION_WORLD.z);
  coverage*=1.-.88*avoid*smoothstep(8.65,10.93,y);
 }else if(band==7){
  // The clockwork recedes into the violet light. Only the hour inlays shine.
  vec2 pt=xy;
  float a=atan(pt.y,pt.x);
  float pulse=pow(max(.0,cos(a-.58*time)),13.);
  c*=vec3(.91,.74,.75)*(.55+.39*dark+eclipse*.53+pulse*.126);
  c+=vec3(.27,.044,.018)*eclipse*smoothstep(.06,.35,t.r)*.32;
  float r=length(pt);
  fog=.131*air;
 }
 if(band==2)c=mix(c,c/(1.+c*.66),.84);
 // Local material response. Muted copper is not a second amber emitter.
 float lightness=dot(t.rgb,vec3(.222,.694,.084));
 float flame=smoothstep(.24,.78,t.r)*smoothstep(.129,.62,t.g)*smoothstep(.034,.248,t.r-t.b);
 float coolglass=smoothstep(.14,.53,t.b)*smoothstep(.04,.29,t.b-t.r);
 float s=wp.x;
 float vigil=exp(-.66*(s-8.45)*(s-8.45))+.57*exp(-.41*(s+3.94)*(s+3.94))
            +.69*exp(-.571*(s-16.75)*(s-16.75))+.84*exp(-.46*(s-28.33)*(s-28.33))
            +.36*exp(-.54*(s-54.31)*(s-54.31));
 float hearth=clamp(.044+vigil+.436*breakin+.29*sunlight,.0,1.);
 if(band<6){
    float lum=dot(c,vec3(.215,.697,.088));
    float shadow=.497+.561*open_air+.119*dark;
    if(band==0)shadow=.961;
    if(band==1)shadow=.976;
    if(band==2)shadow=.586+.432*through+.41*breakin+.217*sunlight;
    if(band>=3)shadow*=.92+.16*pat.r+.32*heatbox+.09*west;
    vec3 under=mix(vec3(.56,.812,.965),vec3(.52,.79,.738),heatbox);
    under=mix(under,vec3(.671,.597,.778),west);
    float wash=.27+.49*(1.-smoothstep(.003,.106,lum));
    c=mix(c,under*lum,wash)*shadow;
    if(band==2)c*=1.-.236*(1.-through)*nave;
    if(band>=3){
      c*=1.-.78*coolglass;
      c*=1.-.864*flame*(1.-hearth);
      c+=lum*vec3(1.03,.55,.233)*(sunlight*(.072+.473*smoothstep(.33,.83,leafy))+breakin*.401);
      c+=moon*(.016+.084*lum)*moonward*nave;
      c+=vec3(.042,.057,.051)*heatbox*(.36+dark)*smoothstep(.49,.83,leafy)*smoothstep(1.3,4.24,wp.y);
      c+=vec3(.121,.086,.051)*sunlight*leafy*smoothstep(2.42,8.,wp.y)*smoothstep(.021,.134,lum);
      c+=vec3(.144,.043,.021)*lum*west;
    }
    float burn=heat*flame*hearth*(.866+.022*sin(3.3*time+wp.x*.81));
    c+=burn*(t.rgb*.36+candle*.526);
 }else if(band==7){
    c+=t.rgb*flame*.113;
 }
 vec3 fog_col=mix(sky,moon*vec3(.62,.87,1.),.52)*(.39+dark*.46)*(.72+.28*sky_gain);
 fog_col*=vec3(.778,.861,.901)*(.71+.37*open_air);
 fog_col=mix(fog_col,vec3(.115,.079,.063),heatbox*.41);
 c=mix(c,fog_col,clamp(fog,0.,.81));
 c*=mix(vec3(1.),.41+moon*1.09,bias*.47);
 c+=max(c-.025,vec3(.0))*(pat.b-.5)*.048;
 // Faint pigments break mechanical uniformity at the scale of a surface.
 c*=.879+.137*age+.094*pat.g;
 if(surge.z>.005&&band>2&&band<6){
   vec2 at=(wp.xy-vec2(surge.x,1.15))/vec2(2.11,2.47);
   float fall=exp(-dot(at,at))*(band==4?.32:.128)*surge.z;
   c+=mix(vec3(.131,.617,1.),vec3(.92,.287,.061),surge.y)*(.11+.612*t.rgb)*fall;
 }
 if(band<5)c*=1.04+.159*dark;
 if(band>=1 && band<=5){
  vec3 fill=mix(vec3(.62,.89,1.),vec3(1.,.791,.521),.56*heatbox+.27*west);
  float key=.64+.22*open_air+.29*dark;
  c+=fill*sqrt(max(c,vec3(0.)))*(.077*key)*(1.-smoothstep(.09,.42,c.g));
 }
 if(band<4)c*=1.-.36*smoothstep(7.1,8.9,y);
 if(band==7)c*=mix(vec3(1.),vec3(.218,.286,.474),clock_veil);
 ALBEDO=c;ALPHA=clamp(coverage,0.,1.);
}
