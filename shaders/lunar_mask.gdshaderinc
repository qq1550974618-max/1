// Clip only the foreground effects. At every camera angle the per-pixel
// alpha comes from the rig being rendered in this frame.
uniform sampler2D fc_pose_tex : source_color,filter_linear,repeat_disable;
uniform mat3 fc_uv=mat3(1.);
uniform float fc_opacity_scale=1.;
uniform float fc_protect=.0;
float fc_pose_mask(vec2 screen){
 vec3 pt=fc_uv*vec3(screen,1.);
 if(pt.z<=0.)return 0.;
 vec2 st=pt.xy/pt.z;
 if(min(st.x,st.y)<0.||max(st.x,st.y)>1.)return 0.;
 return smoothstep(.06,.864,textureLod(fc_pose_tex,st,0.).a);
}
