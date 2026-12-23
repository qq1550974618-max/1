shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled, shadows_disabled;
uniform float shade;
uniform float depth;
uniform float sea_strength=0.;
void vertex(){
 vec4 p=PROJECTION_MATRIX*vec4(0.,0.,-depth,1.);
 POSITION=vec4(VERTEX.xy,p.z/p.w,1.);
}
void fragment(){
 vec2 coord=SCREEN_UV-vec2(.50,.49);
 float v=smoothstep(.09,.69,length(coord));
 ALBEDO=vec3(.0032,.0076,.030);
 ALBEDO=mix(ALBEDO,vec3(.0024,.009,.033)+vec3(.003,.014,.027)*(1.-v),sea_strength);
 ALPHA=max(shade*(.61+.18*v),sea_strength*(.80+.136*v));
}
