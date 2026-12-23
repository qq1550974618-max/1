// Atmospheric perspective in world metres. Shared by scenery meshes and
// painted cards. Their depth, camera, alpha, occlusion, and layout stay fixed.
uniform float depth_grade : hint_range(0.,1.) = 1.;
vec3 courtyard_air(vec3 c,vec3 p,float direction,float emissive){
 float z=-p.z;
 float bank=smoothstep(1.38,5.55,z);
 float trees=smoothstep(5.89,10.37,z);
 float farbank=smoothstep(11.43,22.73,z);
 float hills=smoothstep(22.,42.,z);
 float crossing=estuary(direction);
 float warm=hearth(direction);
 // Shared moving breaks in the shadow, not screen-space bands.
 vec2 flow=vec2(p.x*.038+p.z*.009,p.y*.039);
 float cloud=textureLod(weather_map,flow+vec2(.0035*dusk_time,0.),2.).g;
 float hollow=1.-smoothstep(1.4,7.9,p.y+cloud*.86);
 vec3 air=mix(vec3(.104,.127,.157),vec3(.072,.215,.251),crossing);
 air=mix(air,vec3(.256,.123,.093),warm*.91);
 float sky=smoothstep(1.04,11.3,p.y);
 air*=.817+.267*cloud+.133*sky;
 // The river is already luminous. Keep the haze against its bridge restrained.
 float volume=(.038*bank+.325*trees+.081*farbank+.012*hills)*(.57+.43*hollow)*(.75+cloud*.46);
 volume*=mix(1.,.49,max(.84*crossing,warm));
 volume*=mix(1.,.22,smoothstep(31.,62.,z));
 float veil=clamp(volume*rain_mist,0.,.5);
 // A brighter pocket of air sits behind the entrance pillars. It reaches
 // the distant trunk under the crown but leaves the canopy and gate intact.
 float grove=glade(p.x,-15.3,-3.1,4.1)*(1.-smoothstep(3.6,8.1,p.y));
 float against=grove*trees*(1.-hills);
 air+=vec3(.021,.032,.041)*against*(.61+.75*cloud);
 // A dark shoulder in front of each rear opening, for legible overlaps.
 float shoulder=smoothstep(2.15,4.05,z)*(1.-smoothstep(5.76,7.87,z));
 float leafroof=smoothstep(1.9,4.31,p.y);
 vec3 wet=mix(c,air,veil*(1.-.37*emissive));
 // Cool dark garden margin just behind the traversable strip.
 float edge=smoothstep(.36,1.43,z)*(1.-smoothstep(2.17,4.36,z));
 float hedge=edge*(1.-smoothstep(1.43,3.48,p.y))*(1.-emissive);
 wet*=mix(vec3(1.),vec3(.653,.71,.79),hedge);
 wet*=1.-.19*shoulder*(1.-.51*leafroof)*(1.-emissive);
 // Keep the original soft silhouette of the plants closest to the lens.
 float frame=smoothstep(1.33,4.25,p.z);
 wet*=mix(vec3(1.),vec3(.733,.783,.878),frame);
 
 return mix(c,wet,depth_grade);
}
