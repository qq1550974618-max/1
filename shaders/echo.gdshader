shader_type spatial;
render_mode blend_add,cull_disabled,depth_draw_never,unshaded,fog_disabled;
uniform sampler2D plate:source_color,filter_linear,repeat_disable;
uniform sampler2D noise_field:filter_linear_mipmap,repeat_enable;
uniform vec3 hue:source_color;
uniform float opacity=1.;
uniform float mixing=1.;
uniform bool still_life=false;
void fragment(){
 float elapsed=clamp(1.-opacity,.0,1.);
 vec2 uv=UV;
 vec2 a=vec2(.21,-.12)*elapsed;
 vec2 flow=texture(noise_field,uv*vec2(.991,1.451)+a).rg-.5;
 vec2 drift=texture(noise_field,uv*2.437+flow*.412-a).rg-.5;
 if(!still_life)uv+=(flow*.049+drift*.035)*elapsed*elapsed;
 vec4 col=texture(plate,uv);
 vec2 p=vec2(.0049,0.);
 float s=min(min(texture(plate,uv-p).a,texture(plate,uv+p).a),min(texture(plate,uv+p.yx).a,texture(plate,uv-p.yx).a));
 float n=.5+.61*drift.r+.39*flow.g;
 float lift=clamp(1.2-uv.y,.0,1.);
 float fade=1.-smoothstep(.02,.966,elapsed);
 float rim=1.-s;
 float alpha=col.a*mixing;
 if(still_life){
   float band=.85+.109*sin(UV.y*613.+elapsed*16.);
   ALBEDO=hue*(.166+.619*rim+.36*col.g)*band;
   ALPHA=alpha*opacity*(.61+.39*opacity);
 }else{
   float mask=smoothstep(elapsed*.9-.147,elapsed*.9+.142,n*.782+lift*.173);
   ALBEDO=hue*(.041+.51*rim+col.g*.239)+vec3(.043,.137,.193)*smoothstep(.34,.78,n);
   ALPHA=alpha*fade*mask*(.47+.66*lift);
 }
}
