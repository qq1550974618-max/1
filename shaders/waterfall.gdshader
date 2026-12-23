shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled,depth_draw_never;
#include "res://shaders/shade_tree.gdshaderinc"
uniform float height_m=14.;
uniform float span=3.;
uniform float slope=.0;
varying vec3 w;
varying vec3 n;
void vertex(){
 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float wave=sin(dusk_time*2.311+UV.y*3.717+UV.x*18.114);
 w.x+=wave*(UV.y*.049)+UV.y*UV.y*sin(dusk_time*.76+UV.x*11.2)*.13;
 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(w,1.);
}
float weather(vec2 uv){return texture(weather_map,uv).r;}
void fragment(){
 float t=dusk_time*sqrt(8.0/height_m);
 float v=UV.y*sqrt(height_m*.119)-t*.543;
 float u=UV.x*span;
 float cut=weather(vec2(u*.419,slope+UV.y*.123-.054*t));
 float a=weather(vec2(u*.751,v*.762+slope));
 float b=weather(vec2(u*2.67+.178*a,v*.611+slope));
 float c=weather(vec2(u*8.46+.196*b,v*1.852+slope));
 float k=weather(vec2(u*1.443+a*.213,v*4.148));
 float p=a*.22+.31*b+.26*c+.21*k;
 float lip=1.-smoothstep(.044,.26,UV.y);
 float mist=smoothstep(.69,1.,UV.y);
 float spume=smoothstep(.4,.738,p+lip*.078+mist*.164);
 float bevel=abs(2.*UV.x-1.)+(a-.5)*.25+.22*(b-.5);
 float veil=(1.-smoothstep(.697,1.,bevel))*smoothstep(.19,.51,cut+.311*(a-.5));
 veil*=.46+.54*smoothstep(.294,.555,.812*cut+.12*c);
 veil*=smoothstep(.0,.087,UV.y);
 float gap=smoothstep(.18,.712,a*.54+.345*b+c*.117-.083*mist);
 float wheel=1.-smoothstep(1.23,3.29,abs(w.x-31.55));
 // The falling lip breaks into narrow, detached streams at the paddle wheel.
 float split=weather(vec2(u*5.61+.196*k,slope+v*.17));
 float filaments=smoothstep(.19,.78,split*.66+.34*c);
 float segments=smoothstep(.55,.85,b*.49+.51*split);
 veil*=mix(1.,(.175+.738*filaments)*(1.-smoothstep(.672,.988,UV.y+(.5-b)*.159)),wheel);
 vec3 foam=mix(vec3(.107,.259,.341),vec3(.731,.836,.77),spume);
 foam=mix(foam,vec3(.278,.444,.553)*(.463+1.861*gap)+segments*vec3(.49,.43,.352),.747*wheel);
 foam+=.372*vec3(.54,.64,.79)*lip+.134*mist;
 foam*=ash_ice(w.x)*.76+sun_fire(w.x)*(.311+.413*field(w));
 vec3 fog=vapour_color(w);
 float rim_light=field(w);
 // A little of the scene is visible between rivulets. Only broken,
 // aerated water under the buckets picks up white.
 float strands=smoothstep(.51,.776,split*.64+c*.36);
 float crack=smoothstep(.435,.584,cut*.49+b*.215+k*.145+c*.15);
 float pouring=1.-smoothstep(.0,2.28,abs(w.y-4.5));
 float splash=smoothstep(.09,.71,spume*strands);
 float glimmer=segments*strands*rim_light;
 vec3 silver=mix(vec3(.078,.158,.227),vec3(.282,.418,.489),.46*gap+.34*k+.2*split);
 silver+=vec3(.274,.292,.313)*splash+vec3(.283,.208,.147)*glimmer;
 silver*=vec3(.87,.927,1.)*(.826+.194*rim_light);
 silver+=vec3(.055,.072,.087)*mist;
 foam=mix(.754*foam,silver,wheel);
 veil*=mix(.91,(.69+.297*crack)*(.91-.12*pouring),wheel);
 ALBEDO=mix(foam*(.538+.52*gap),fog,mist_mix(w)*.93);
 ALPHA=clamp(veil*(.271+.46*gap+.241*spume+.189*mist),0.,.867);
}
