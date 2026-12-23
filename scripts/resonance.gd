extends RefCounted
# A single queue drives water displacement, light and the short air shock.
# World-space centers are reprojected after the final camera move each frame.
const MAX=5
var waves=[]
func clear():waves.clear()
func hit(g,p,col,seconds,rad,k=1.):
	if waves.size()==MAX:waves.pop_front()
	waves.append([p,g.clock,col,seconds,rad,k])
func send(g):
	var rings=PackedVector4Array()
	var colors=PackedVector4Array()
	rings.resize(MAX);colors.resize(MAX)
	var pixels=Vector2(1920.,1080.)
	var flash=Vector4.ZERO
	var fracture=Vector4.ZERO
	var strength=.0
	var count=0
	for j in range(waves.size()-1,-1,-1):
		var row=waves[j]
		var t=clampf((g.clock-row[1])/row[3],.0,1.)
		if t>=1.:
			waves.remove_at(j)
			continue
		if g.editing:continue
		var pos=row[0]
		var hue=Color(row[2])
		var radius=row[4]*(1.-pow(1.-t,2.41))
		var k=row[5]*smoothstep(.0,.041,t)*(1.-smoothstep(.093,1.,t))
		rings[count]=Vector4(pos.x,pos.z,radius,k)
		colors[count]=Vector4(hue.r,hue.g,hue.b,1.-t)
		if t<.669 and k>strength and not g.hall.camera.is_position_behind(pos):
			var uv=g.ui.project(pos)/pixels
			var dist=g.ui.project(pos+Vector3.UP*radius).distance_to(uv*pixels)/1080.
			strength=k
			flash=Vector4(uv.x,uv.y,dist,clampf(k*(1.-smoothstep(.31,.669,t)),0.,1.56))
		count+=1
	# One clock, including the gap between an immediate follow-up input
	# and the scheduled last hit. A new action cannot reset the fracture.
	if g.relay.scar_age<g.duration.rift*1.21 and not g.score.locked():
		var p=g.relay.scar
		var uv=g.ui.project(p)/pixels
		var h=g.ui.project(p+Vector3.UP*2.147).distance_to(uv*pixels)/1080.
		var phase=g.relay.rift_visual(g.relay.scar_age/g.duration.rift)
		if not g.editing:fracture=Vector4(uv.x,uv.y,h,phase)
	g.post.set_shader_parameter("shatter",fracture)
	g.post.set_shader_parameter("ripple",flash)
	for m in g.hall.waters:
		m.set_shader_parameter("tides",rings)
		m.set_shader_parameter("tints",colors)
