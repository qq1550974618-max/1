// Four different openings, measured in world metres rather than a grid of lights.
// Sample an oblique section of the lantern court glazing on the wet receivers.
vec3 glen_prism(vec3 w){
 vec2 k=w.xz-w.y*SOL.xz/SOL.y;
 float crossway=glade(k.x,7.2,20.8,1.4);
 float wake=textureLod(weather_map,k*vec2(.069,.036)+vec2(dusk_time*.0067,-.0041*dusk_time),1.3).r;
 float sunfleck=textureLod(weather_map,k*.315+vec2(wake*.323,dusk_time*.017),1.3).b;
 float aperture=max(.0,canopy(w))*(.57+.65*wake);
 float pane_force=clamp(.056+aperture*1.11,.0,1.16);
 float beam=k.x-.373*k.y;
 float opening=glade(beam,-8.64,-4.33,.85)+.79*glade(beam,25.81,31.23,.63)+.55*glade(beam,46.4,54.8,1.13);
 vec2 coord=vec2(beam*1.43+k.y*.057,k.y*.571-w.x*.08)+.107*sunfleck;
 vec2 bay=abs(fract(coord)-.5);
 vec2 pane=1.-smoothstep(vec2(.377),vec2(.51),bay);
 float lattice=.14+.86*pane.x*pane.y;
 float sector=fract(sin(dot(floor(coord),vec2(20.3,4.731)))*201.13);
 vec3 glass=mix(vec3(1.,.455,.153),vec3(.227,.681,.94),smoothstep(.38,.82,sector));
 glass=mix(glass,vec3(.96,.42,.18),smoothstep(38.,59.,w.x)*.591);
 vec3 pane_flux=glass*opening*lattice*pane_force;
 pane_flux+=mix(vec3(.659,.371,.14),vec3(.093,.462,.658),crossway)*pane_force*.42;
 return pane_flux*smoothstep(.19,.741,.61*sunfleck+.39*wake)*(.19+.96*thin_cloud(w));
}
