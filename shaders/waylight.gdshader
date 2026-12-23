shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;
uniform float seconds;
uniform float shown=0.;
float sliver(float x,float w){ return exp(-abs(x)/max(.0001,w)); }
float arrow(vec2 p,float size,float aa){
    p.y=abs(p.y);
    float t=clamp(p.y/size,0.,1.);
    float d=p.x+size*t*(.925-.16*t);
    float width=size*(.118+.051*(1.-t))*(1.-.99*t*t);
    float ridge=1.-smoothstep(width,width+aa,abs(d));
    float tail=1.-smoothstep(.90,1.02,p.y/size);
    return (ridge+.42*sliver(d,width*.92+aa)) * tail;
}
float star(vec2 p,float r){
    p=abs(p)/r;
    return exp(-6.*max(p.x,p.y))+.57*exp(-3.*min(p.x,p.y)*16.-1.83*max(p.x,p.y));
}
void fragment(){
    vec2 p=(UV-vec2(.5,.5))*vec2(3.94,2.18);
    float aa=max(.002,fwidth(p.x));
    float t=seconds;
    float breath=.5+.5*cos(4.37*t-.75);
    vec3 gold=vec3(1.66,.982,.316);
    vec3 ice=vec3(.22,1.05,1.45);
    vec3 white=vec3(1.85,1.83,1.52);
    vec2 head=p-vec2(.283+.175*sin(4.37*t-.68),.055);
    float glow=exp(-dot(head*vec2(1.62,2.9),head*vec2(1.62,2.9)));
    vec3 ink=mix(ice,gold,.34)*glow*(.128+.12*breath);
    for(int i=0;i<2;i++){
        float k=float(i);
        float touch=.5+.5*sin(4.37*t+.75+1.27*k);
        vec2 q=head+vec2(.264*k,.0);
        ink+=mix(white,ice,k*.75)*arrow(q,.241-.068*k,aa)*(.62+.79*touch);
    }
    ink+=gold*star(head,.151)*(.66+.42*breath);
    float ht=p.y-.055;
    for(int j=0;j<3;j++){
        float a=float(j);
        float s=fract(t*.733+a*.31);
        float x=p.x+1.61-s*2.56;
        float spread=(p.x-.43)*(p.x-.43);
        float y=ht+(.06*a-.056)*spread+.074*(a-1.)*sin(p.x*2.51+t*1.063+a);
        float spark=exp(-2.81*abs(x))*(1.-smoothstep(.15,.8,x));
        float fire=sliver(y,.006+.51*aa)+.23*sliver(y,.045);
        ink+=mix(ice,gold,a*.464)*fire*spark*sin(3.14159*s);
    }
    for(int j=0;j<13;j++){
        float a=float(j);
        float s=fract(a*.618034+t*(.52+.186*sin(a*7.78)));
        vec2 spark=vec2(-1.859+3.37*s,.055+.526*sin(11.396*a+3.64*s)*(.21+.79*abs(2.*s-1.)));
        ink+=mix(ice,gold,fract(.387*a))*star((p-spark)*vec2(.586,1.),.092+.046*sin(a))*sin(3.14159*s);
    }
    // A narrow broken reflection on the last paving stone.
    float trace=exp(-abs(p.y-.972)*20.)*(.65+.35*cos(153.*(p.y-.916)+2.*p.x+t*2.71));
    ink+=mix(ice,gold,.368)*trace*exp(-1.56*abs(head.x))*(.26+.371*breath);
    ALBEDO=ink;
    ALPHA=shown*(1.-smoothstep(.79,1.,abs(p.x)*.5076))*(1.-smoothstep(.976,1.088,abs(p.y)));
}