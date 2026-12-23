varying vec4 prime;
varying float flank;
varying vec2 petal;
varying float lower;
varying float shine;
float square(float x){return x*x;}
void vertex(){
 prime=INSTANCE_CUSTOM;
 float phase=prime.x*6.283185;
 lower=step(1.5,UV.x);
 petal=vec2(UV.x-2.*lower,UV.y);
 flank=sign(VERTEX.x);
 float l=abs(VERTEX.x);
 float bend=mix(.64+.657*sin(phase),.185+.147*sin(phase),prime.w);
 float turn=bend+(.142*lower-.173*l)*cos(phase);
 float c=cos(turn),s=sin(turn);
 VERTEX.z+=.094*l*l*cos(phase-.44*lower);
 VERTEX.xz=vec2(VERTEX.x*c-flank*VERTEX.z*s,VERTEX.z*c+l*s);
 shine=.57+.4*c+.1*cos(phase+petal.y*4.);
}
void fragment(){
 float u=petal.x, r=petal.y;
 float grand=prime.w;
 float phase=prime.x*6.283185;
 float ir=sin(phase+u*5.-r*4.18);
 float bands=mix(11.,8.,lower);
 float nu=(u+.032*sin(r*4.1+5.*u))*bands;
 float line=abs(sin(3.14159*nu));
 float wall=(1.-smoothstep(.004,.086,line))*smoothstep(.13,.56,r);
 float border=1.-smoothstep(.019,.072,1.-r);
 float coast=1.-smoothstep(.004,.023,abs(r-.873+.027*cos(nu*6.283)));
 float thin=1.-smoothstep(.006,.052,abs(r-.353-.047*cos(nu*3.14159)));
 float eyes=length(vec2((r-.786)*12.,(fract(u*bands)-.5)*2.18));
 float spots=(1.-smoothstep(.33,.92,eyes))*smoothstep(.298,.662,u+.41*lower);
 float cel=pow(max(.0,sin(u*bands*3.14159)),2.);
 bool silver=prime.z>=2.;
 float hue=silver?prime.z-2.:prime.z;
 vec3 inside=mix(vec3(.057,.14,.376),vec3(.4,.026,.175),hue);
 vec3 outside=mix(vec3(.064,1.26,1.37),vec3(1.47,.171,.339),hue);
 vec3 light=mix(vec3(1.33,2.54,2.22),vec3(2.55,1.556,.57),hue);
 vec3 gold=mix(vec3(1.12,.801,.56),vec3(1.83,.592,.187),hue);
 vec3 tint=mix(inside,outside,.22+(.42+.19*ir)*smoothstep(.16,.78,r)+.151*cel);
 tint=mix(tint,vec3(.1,.025,.164),(.22+.24*grand)*smoothstep(.59,.98,r));
 tint*=.84+.28*ir+.56*square(sin(u*11.+r*3.));
 tint+=vec3(.427,.196,.816)*pow(max(.0,sin(13.*u-11.*r+phase*.53)),5.)*(1.-hue)*.39;
 tint=mix(tint,inside,.65*wall);
 tint+=light*(.43*border+.32*thin+spots*.76)+gold*(.56*coast+.146*wall+.64*border);
 tint+=light*exp(-r*7.)*.73;
 tint*=shine;
 float scalar=mix(.87,.73,grand);
 if(grand>.01){
   // A second, translucent membrane with cloisonne cells and a scalloped edge.
   float s=u*(lower>.5?8.:13.)+.062*sin(r*9.+u*17.)+.061*sin(u*25.);
   float d=fract(s)-.5;
   float vein=(1.-smoothstep(.005,.024,abs(abs(d)-.5)))*smoothstep(.04,.72,r);
   float bead=exp(-square(d*7.)-square((r-.878)*32.));
   float leaf=length(vec2(d*1.75,(r-.669+.116*d*d+.036*sin(u*31.))*4.3));
   float cell=1.-smoothstep(.48,.99,leaf);
   float rim=1.-smoothstep(.006,.051,abs(leaf-.895));
   float flash=smoothstep(.37,1.,sin(r*5.67+u*6.4-phase));
   float twinkle=pow(max(0.,sin(9.2*r-6.*u-3.*phase)),6.);
   vec3 dusk=vec3(.008,.009,.074);
   vec3 iris=mix(vec3(.046,.016,.316),vec3(.123,.029,.476),lower);
   vec3 fire=mix(vec3(.059,.688,1.12),vec3(.636,.231,.916),lower*.63);
   vec3 glimmer=vec3(.381,1.186,1.414);
   vec3 ochre=vec3(1.74,1.055,.474);
   float thin_edge=1.-smoothstep(.0,.013,abs(r-.984));
   vec3 coat=mix(dusk,iris,clamp((1.-smoothstep(.64,.82,r))*(.49+.46*flash),.0,1.));
   coat=mix(coat,fire,(.23+.67*flash)*cell);
   coat+=fire*(.062+.539*flash)*exp(-square((r-.384-.123*sin(u*11.))*7.));
   coat+=vec3(.187,.136,.527)*exp(-square((r-.205)*6.))*(1.-abs(d));
   coat+=glimmer*.084*twinkle;
   coat=mix(coat,dusk,vein*.89);
   coat+=ochre*(rim*.44+.83*bead+.42*coast+.878*thin_edge);
   coat+=glimmer*(.262*border+.13*thin+.155*wall+.35*spots+.081*vein);
   coat+=vec3(.302,.721,.95)*exp(-square((r-.949)*21.));
   tint=mix(tint,coat,grand);
 }
 if(silver)tint=dot(tint,vec3(.2126,.7152,.0722))*vec3(.948,.991,1.061);
 ALBEDO=tint*scalar;
 ALPHA=prime.y*mix(.953,.82+.16*max(border,spots)-.26*(1.-r)*(1.-wall),grand);
#ifdef TIDE_FRONT
	ALPHA*=fc_opacity_scale*(1.-fc_protect*fc_pose_mask(SCREEN_UV));
#endif
}
