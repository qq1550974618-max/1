extends MeshInstance3D
# A swept, tilted sector. The fading breadth depends on distance along the
# visible arc, not distance from the hand or the capture frame rate.
# Both the moving cutting edge and the air it displaces retain their radius.
# All new breadth is on the hilt side of the stroke.
const INNER_GAIN=.30
const CURVES=[
	[-1.529,1.361,-.552,-.109,.514,.167],
	[1.416,-1.314,-.629,.137,.562,.174],
	[-1.884,1.465,-.494,-.164,.435,.137],
	[1.776,-1.552,-.369,.163,.396,.133],
	[-1.781,1.706,-.603,.113,.712,.209]]
const TONES=[Color(.961,.854,.694),Color(.653,.844,1.),Color(.606,.812,1.),Color(.759,.912,1.),Color(1.,.886,.699)]
var bands={}
var brush=ImmediateMesh.new()
var serial=-1
func _ready():
	mesh=brush
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	material_override=preload("res://scripts/forge.gd").shader(preload("res://shaders/crescent.gdshader"),{"salt":preload("res://prints/grain.png")})
	material_override.render_priority=7
	custom_aabb=AABB(Vector3(-15,-8,-8),Vector3(100,37,16))

func reset():
	bands.clear()
	brush.clear_surfaces()

func trim(now):
	for id in bands.keys():
		var track=bands[id]
		while not track.q.is_empty() and now-track.q[0][2]>track.life:track.q.pop_front()
		if track.q.is_empty():bands.erase(id)

func add(g,id,kind,origin,span,sample,phase,hit,air):
	var arc=CURVES[kind]
	var f=g.facing
	var key=id*10+kind
	if not bands.has(key):
		bands[key]={"q":[],"life":arc[5],"kind":kind,"side":f,"base":g.y}
	var track=bands[key]
	# A single monotone stroke with peak angular velocity through the active beat.
	# The curve passes the forward meridian at the unmodified damage time.
	var pivot=clampf(hit,.16,.83)
	var x=clampf(phase/pivot if phase<pivot else (phase-pivot)/(1.-pivot),.0,1.)
	var angle
	if phase<pivot:angle=arc[0]*(1.-x*(.293+1.273*x-.566*x*x))
	else:angle=arc[1]*(1.-(1.-x)*(.293+1.273*(1.-x)-.566*(1.-x)*(1.-x)))
	var tilt=arc[2]+(.08*sin(kind*2.21) if air else .0)
	var depth=sqrt(1.-tilt*tilt)*(-1. if kind in [1,3] else 1.)
	var lateral=Vector3(.0,tilt,depth)
	var radial=Vector3(f,arc[3],.0).slide(lateral).normalized()
	var inner=origin+Vector3(f*.026,.039*float(kind==1),.0)
	# Allow the blade to move behind the character on the first half of the stroke.
	var ray=(radial*cos(angle)+lateral*sin(angle))*span
	var tip=inner+ray
	tip.y=maxf(tip.y,g.y+.061)
	ray=tip-inner
	var q=track.q
	if not q.is_empty():
		var p=q.back()
		var a=p[0];var b=p[1];var when=p[2]
		var turn=b.angle_to(ray)
		if turn<.00021:return
		# Smooth high speed arcs over the swept angle instead of joining frame endpoints.
		var n=clampi(ceili(turn/.051),1,24)
		for i in range(1,n):
			var u=float(i)/n
			q.append([a.lerp(inner,u),b.slerp(ray,u),lerpf(when,g.clock,u),lerpf(p[3],sample,u)])
		if turn>.073 and floori(sample*16.)!=floori(p[3]*16.):
			var tangent=(ray-b).normalized()
			g.trail.motes.burst(tip,4,tangent*.68+ray.normalized()*.24,3 if kind==4 else 2,.378,.48,.029)
	q.append([inner,ray,g.clock,sample])

func knot(p,u,v,c,k):
	brush.surface_set_color(Color(c,k))
	brush.surface_set_uv(Vector2(u,v))
	brush.surface_add_vertex(p)

func paint(track,now):
	var list=track.q
	if list.size()<3:return
	var kind=track.kind
	var total=.0
	var distances=PackedFloat32Array([.0])
	for i in range(1,list.size()):
		total+=list[i][1].angle_to(list[i-1][1])
		distances.append(total)
	if total<.061:return
	var shine=smoothstep(.07,.604,total)*(1.-smoothstep(.0,.88,(now-list[-1][2])/track.life))
	var width=CURVES[kind][4]*1.22
	var c=TONES[kind]
	brush.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in list.size():
		var node=list[i]
		var ray=node[1];var age=clampf((now-node[2])/track.life,.0,1.)
		var u=distances[i]/total
		var sharp=pow(maxf(.0,sin(PI*u)),.825)
		var strength=(1.-smoothstep(.012,1.,age))*smoothstep(.0,.14,u)*(1.-smoothstep(.946,1.,u))
		var breadth=(.004+width*sharp*(.54+.6*u))*(1.-age*.52)*minf(total,1.)
		var edge=node[0]+ray*(1.+.064*age+.014*sharp)
		var axis=ray.normalized()
		knot(edge-axis*breadth*(1.+1.093*INNER_GAIN),u,.0,c,shine*strength)
		knot(edge+axis*breadth*.093,u,1.,c,shine*strength)
	brush.surface_end()

func display(g):
	brush.clear_surfaces()
	material_override.set_shader_parameter("time",g.clock)
	for track in bands.values():paint(track,g.clock)
