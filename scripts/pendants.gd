extends "res://scripts/masonry.gd"
# Lanterns are hung on the existing cords. No placement RNG from the trees or
# other actors is consumed. Light and reflection use the moving glass position.
func suspend(origin:Vector3,drop:float,d:float,phase:float,cool=false):
	var pivot=Node3D.new()
	pivot.name="GiltPendant"
	pivot.position=origin
	c.detail_root.add_child(pivot)
	var bulb=-Y*drop
	var height=drop-.8*d
	var links=maxi(3,roundi(height/.083))
	var pitch=height/links
	for i in links:
		var v=-Y*pitch*(i+.44)
		if i%2==0:hoop(v,.339*pitch,.0095,bronze_hook,1,1.74,9)
		else:rod(v+Y*pitch*.681,v-Y*pitch*.68,.013,bronze_hook,1)
	lantern(bulb,d,false,true,false)
	for j in 2:
		cyl(bulb+Y*d*(-.18+.366*j),(.209+.056*j)*d,.014*d,bronze_hook,2)
	var tail=bulb-Y*d*.653
	hoop(tail,.052*d,.008,bronze_hook,1,1.65,9)
	for j in [-1.,1.]:
		rod(tail-Y*.054*d,tail-Y*.18*d+X*.065*j*d,.01,bronze_hook,2)
		rod(tail-Y*.18*d+X*.065*j*d,tail-Y*.316*d,.01,bronze_hook,2)
	rod(tail-Y*.285*d,tail-Y*.454*d,.023,Color("88392b"),9)
	b.flush(pivot)
	var tint=Vector3(.421,.813,1.14) if cool else Vector3(1.92,.803,.224)
	var glow=c.flare(bulb+Z*.33*d,Vector2(2.23,2.92)*d,1,tint,.32,phase+origin.x)
	glow.material_override.render_priority=c.strata(origin.z)+2
	glow.reparent(pivot,false)
	c.pendants.append([pivot,bulb,phase,d,.0,.0])
const bronze_hook=Color("644a34")
func fixtures():
	var a=Vector3(-12.739,6.889,-6.185)
	var d=Vector3(-7.31,6.641,-5.793)
	var k=.474
	suspend(a.lerp(d,k)-Y*4.*1.278*k*(1.-k),1.131,.591,.493)
	a=Vector3(.537,6.597,-4.72);d=Vector3(6.982,6.58,-4.751);k=.552
	suspend(a.lerp(d,k)-Y*4.*1.42*k*(1.-k),.86,.562,3.525)
	# A short span of the bridge in the distance, with one working lamp.
	k=7./17.
	suspend(Vector3(5.954+k*20.312,6.654-6.85*k*(1.-k),-21.717-1.817*k),1.25,.859,2.61,true)
