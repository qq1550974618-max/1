shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform float luma=1.;
uniform float flash=0.;
uniform float pink=0.;
uniform float ambient=1.;
uniform vec3 root=vec3(0.);
varying vec3 q;
#include "res://shaders/bob_motion.gdshaderinc"
void vertex(){q=VERTEX+root;bob_motion(VERTEX,NORMAL);}
void fragment(){
 vec3 n=normalize(NORMAL);
 if(n.z<0.)n=-n;
 float edge=abs(dot(n,VIEW));
 float occ=clamp((UV2.x-.038)/.93,0.,1.);
 float seed=UV2.y;
 float s=UV.y;
 float a=UV.x*6.28318531;
 float crown=smoothstep(-84.,38.,q.y);
 float back=smoothstep(10.,76.,-q.z);
 float cap=smoothstep(-64.,32.,q.y);
 float parting=smoothstep(26.,75.,q.y)*(1.-smoothstep(3.,32.,abs(q.x)));
 float base=cos(a);
 float ridges=cos(3.*a+seed*4.7+.67*sin(3.2*s+seed));
 float fine=fwidth(UV.x);
 float visible=1.-smoothstep(.011,.052,fine);
 // Lock-relative light. The back and lower sections retain contrast
 // even when the camera is viewing the shaded side of the hairstyle.
 float key=dot(n,normalize(vec3(-.306,.817,.605)));
 float fillet=.044*ridges+.034*sin(2.*a+seed*3.);
 float rim=smoothstep(.035,.31,edge);
 // Broad colour follows the crown before any lock receives highlights.
 float shellLight=dot(normalize(q*vec3(1.,.77,1.)+vec3(.0,18.,13.)),vec3(-.105,.853,.248));
 float value=.398+.155*crown+.108*shellLight+.152*key+.015*base+.342*fillet-.196*parting
            -.108*(1.-cap)*back-.024*(1.-rim)-.357*occ;
 vec3 violet=vec3(.091,.067,.135);
 vec3 shade=vec3(.247,.207,.351);
 vec3 light=vec3(.545,.488,.67);
 vec3 pearl=vec3(.846,.804,.965);
 vec3 col=mix(violet,shade,smoothstep(-.24,.26,value));
 col=mix(col,light,smoothstep(.177,.56,value));
 col=mix(col,pearl,smoothstep(.48,.89,value));
 // A low-contrast comb of strands following the sweep. Lines converge
 // at crest and tip; fwidth fades details when they approach a pixel.
 float u=a+.028*sin(s*4.1+3.7*a)+.07*sin(s*3.2+seed*5.1);
 float fibre=sin(u*9.+seed*2.)+.53*cos(15.*u-3.1*seed)+.31*sin(23.*u+2.1*s);
 float comb=cos(4.*u+seed*2.71+.56*sin(u*3.3));
 float slit=smoothstep(.867,.995,comb);
 float vein=smoothstep(.91,.995,cos(u*16.+.44*comb+seed*1.11));
 float grainAA=1.-smoothstep(.007,.026,fine);
 col*=1.+(.045*fibre-.081*slit-.077*vein)*visible*grainAA;
 // Soft longitudinal fibres with narrow, intermittent light catches.
 float flow=u+.013*sin(6.*s+3.*seed)+.025*sin(2.3*s+5.*u-2.91*seed);
 float filament=cos(25.*flow+.3*sin(8.*flow)+seed*.94);
 float gap=smoothstep(.79,.977,filament)*smoothstep(.1,.85,cos(6.*flow+4.3*s+3.*seed));
 float glimmer=smoothstep(.72,.991,cos(25.*flow+1.72+seed))*(.5+.5*sin(6.3*s+2.*u));
 col+=vec3(.95,.91,1.)*(.133*glimmer-.106*gap)*visible*(1.-smoothstep(.014,.034,fine));
 // Two narrow satin responses, deliberately offset at a crossing.
 float spread=2.8*(seed-.5)+.55*ridges+.24*fibre*visible;
 float slope=n.y-.21*n.x+.071*spread;
 float under=1.-smoothstep(-70.,3.,q.y);
 float shine=1.-smoothstep(.052,.28,abs(slope-.47));
 float strand=.34+.66*smoothstep(.23,.966,cos(u*2.7+seed*1.85+.36*s));
 float lightband=q.y-36.+.278*abs(q.x)+.191*abs(q.z)+3.3*spread;
 // Long, discontinuous glints follow the curvature, not the edge of each mesh.
 float drift=sin(1.7*s+.6*seed+u*1.16);
 float pen=lightband+12.*drift+1.86*sin(4.7*u+seed);
 float glaze=exp(-pow(abs(pen)/14.1,2.));
 float comb2=smoothstep(.3,.94,cos(4.9*flow-.63*seed+.33*drift));
 float crest=1.-smoothstep(1.,15.,abs(lightband));
 float second=smoothstep(.373,.919,cos(u*5.4+seed*4.));
 float opposing=1.-smoothstep(.015,.176,abs(slope+.343));
 float middle=smoothstep(.052,.71,base)*(.71+.29*ridges);
 float channel=smoothstep(.51,.964,cos(2.*a+.71*seed+.25*sin(3.*s)));
 float satin=.434*shine*strand+crest*(.39+.35*second)+opposing*.151;
 float skylight=pow(max(.0,key),2.)*(.32+.24*second);
 float crownGlow=exp(-pow(abs(lightband-6.)/21.5,2.));
 float glint=mix(.166*skylight+.123*satin+.197*crownGlow+(.272+.524*comb2)*glaze,.172*skylight+.171*satin,under);
 float grain=1.-smoothstep(.02,.182,abs(sin(4.*u+.58*sin(2.*a)+.75*seed)));
 float sheen=smoothstep(.22,.92,cos(2.*u-1.2*seed+.48*s));
 float broken=.37+.63*smoothstep(-.1,.8,cos(u*7.2-.23*seed+.5*s));
 float thin=grain*visible*smoothstep(.0,.8,base);
 glint+=.084*thin+.069*sheen*broken+.097*smoothstep(.28,.89,n.y)*middle;
 
 glint+=.057*channel*middle+.093*opposing*middle;
 glint*=rim*(1.-smoothstep(.07,.48,occ));
 col=mix(col,vec3(1.07,1.045,1.082),min(.862,glint));
 col*=mix(vec3(1.),vec3(.667,.607,.793),smoothstep(.24,.716,occ));
 // Shoulder highlights curve down the length of a turning lock.
 float light_ribbon=exp(-pow(abs(pen+42.+7.9*drift)/18.,2.));
 float fleck=.42+.58*smoothstep(-.12,.811,sin(flow*5.1+1.97*seed));
 float pearly=rim*(1.-smoothstep(.06,.4,occ))*(.19+.69*fleck)*light_ribbon;
 col=mix(col,vec3(.977,.928,1.016),.41*pearly);
 // Two very narrow glints. Their length and width change from lock to lock.
 float specComb=sin(flow*9.91+seed*4.29+.06*sin(6.*s));
 float notch=smoothstep(.837,.994,specComb)*smoothstep(.26,.9,cos(2.12*flow+2.6*seed+3.2*s));
 float slender=smoothstep(.69,.96,cos(3.1*flow+.25*sin(4.*s)-seed*2.3));
 float backband=exp(-pow(abs(lightband+68.+26.*drift)/22.,2.));
 float strandLight=(.182*glaze+.187*light_ribbon+.196*backband)*slender+.192*notch*grainAA;
 col=mix(col,vec3(.984,.963,1.021),strandLight*visible*rim*(1.-smoothstep(.18,.54,occ)));
 col*=luma;
 // A few staggered nib-shaped marks within the curved highlight band.
 float fibre_span=.23+.77*smoothstep(-.29,.804,cos(9.*u+.59*seed+3.4*s));
 float sparkle=1.-smoothstep(1.6,5.1,abs(lightband+2.9*fibre));
 col=mix(col,vec3(1.033,1.027,1.087),.232*rim*visible*fibre_span*sparkle*(1.-smoothstep(.02,.43,occ)));
 col=mix(col,vec3(.123,.074,.184),.121*(1.-smoothstep(.011,.086,edge)));
 if(pink>0.){
   vec3 rose=mix(vec3(.54,.114,.178),vec3(1.,.594,.614),smoothstep(-.43,.747,key));
   rose*=1.-.57*occ;
   col=mix(col,rose,pink);
 }
 if(pink<.1){
   // Major locks share a crown shadow. Leave a clean band of reflected
   // sky and hold the contact shadow where two locks overlap.
   float group=.356+.175*crown+.177*shellLight+.035*key-.074*parting-.076*back-.283*occ;
   float aa=max(.012,.75*fwidth(group));
   float shade_step=smoothstep(.294-aa,.294+aa,group);
   float pearl_step=smoothstep(.487-aa,.487+aa,group);
   float ellipsoid=.00175*q.x*q.x+.0032*q.z*q.z;
   float sweep=q.y-31.+ellipsoid+3.35*drift+.92*fibre;
   float ribbon=(1.-smoothstep(3.8,6.3,abs(sweep)))*(.33+.67*strand)*(.27+.73*rim);
   float mass=.254+.267*shade_step+.332*pearl_step+.242*ribbon;
   float target=mass*luma*(1.-.257*occ);
   float current=max(col.r,max(col.g,col.b));
   col*=mix(1.,clamp(target/max(.025,current),.43,1.93),.961*rim);
 }
 ALBEDO=mix(col*ambient,vec3(1.39,1.14,1.04),flash);
 // Orthographic relief. R = depth along camera axis, GB = view normal XY.
 if(CAMERA_VISIBLE_LAYERS==12u) {
    vec3 rel_n=normalize(NORMAL);
    if(rel_n.z<.0)rel_n=-rel_n;
    ALBEDO=vec3(clamp(.5+(VERTEX.z+4.)*.32,.01,.99),rel_n.xy*.5+.5);
 }
}
