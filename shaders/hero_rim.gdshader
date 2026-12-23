shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled, shadows_disabled;
#include "res://shaders/lunar_mask.gdshaderinc"
uniform float ink_strength=.0;
uniform float fc_restore=.0;
void vertex(){ POSITION=vec4(VERTEX.xy,.0,1.); }
void fragment(){
 vec2 uv=SCREEN_UV;
 vec3 u=fc_uv*vec3(uv,1.);
 if(u.z<=0.) discard;
 vec2 pos=u.xy/u.z;
 if(min(pos.x,pos.y)<-.016||max(pos.x,pos.y)>1.016)discard;
 vec2 dx=vec2(1.16/VIEWPORT_SIZE.x,0.);
 vec2 dy=vec2(.0,1.16/VIEWPORT_SIZE.y);
 float a=fc_pose_mask(uv);
 float ring=max(max(fc_pose_mask(uv-dx),fc_pose_mask(uv+dx)),max(fc_pose_mask(uv-dy),fc_pose_mask(uv+dy)));
 float key=max(max(fc_pose_mask(uv-1.97*dx),fc_pose_mask(uv+1.97*dx)),max(fc_pose_mask(uv-1.97*dy),fc_pose_mask(uv+1.97*dy)));
 // A thin cool keyline backed by a darker separation, not a halo over the face.
 vec4 live=textureLod(fc_pose_tex,pos,0.);
 vec3 rim=mix(vec3(.012,.016,.038),vec3(.47,.759,1.081),ring);
 ALBEDO=mix(rim,live.rgb/max(.40,live.a),smoothstep(.05,.63,a));
 ALPHA=(max(.0,max(key*.78,ring)-a)*.74+a*mix(.031,.941,fc_restore))*ink_strength;
}
