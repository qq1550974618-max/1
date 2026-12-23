void fragment(){
 vec2 p=UV*2.-1.;
 float core=max(0.,1.-dot(p,p));
 float light=mix(core*core,core,.32);
 ALBEDO=COLOR.rgb*1.42;
 ALPHA=COLOR.a*light;
#ifdef TIDE_FRONT
	ALPHA*=fc_opacity_scale*(1.-fc_protect*fc_pose_mask(SCREEN_UV));
#endif
}
