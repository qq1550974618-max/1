// Bend only the lower part of the three bob layers. Shared by the colour,
// normal and silhouette passes. The default leaves all other surfaces alone.
uniform vec3 bob_bend=vec3(0.);
void bob_motion(inout vec3 p, inout vec3 n) {
 if(dot(bob_bend,bob_bend)<0.00000001)return;
 float weight=smoothstep(39.,168.,-p.y);
 vec3 delta=bob_bend*weight;
 vec3 arm=p-vec3(0.,-37.,-32.);
 vec3 change=cross(delta,arm);
 p+=change+0.5*cross(delta,change);
 n=normalize(n+cross(delta,n));
}
