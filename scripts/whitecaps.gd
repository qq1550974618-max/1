extends MeshInstance3D
const F=preload("res://scripts/forge.gd")
var arcs=[]
var clouds=[]
var m=ImmediateMesh.new()
var t=.0
var connected=false
var seq=0
func setup():
	mesh=m
	material_override=F.shader(preload("res://shaders/whitecaps.gdshader"),{"haze":preload("res://prints/grain.png")})
	material_override.render_priority=1
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb=AABB(Vector3(25,-3,-14),Vector3(55,24,30))
func reset():
	arcs.clear();clouds.clear();connected=false
	m.clear_surfaces()
func bloom(at,size,height=1.):
	clouds.append([at,size,t,height])
func v(p,u,f,a,b,blade=false):
	m.surface_set_uv(Vector2(u,f))
	m.surface_set_color(Color(.0 if blade else 1.,1.,b,clampf(a,.0,1.)))
	m.surface_add_vertex(p)
func draw_band(l,r,fade,phase):
	var v0=l[1]-l[0]
	var v1=r[1]-r[0]
	if v0.length_squared()<.1 or v1.length_squared()<.1:return
	var count=clampi(ceili(v0.angle_to(v1)/.121),1,15)
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in count+1:
		var f=float(i)/count
		var a=l[0].lerp(r[0],f)
		var b=v0.slerp(v1,f)
		var age=(t-lerpf(l[2],r[2],f))/fade
		var alpha=(1.-smoothstep(.0,1.,age))*.959
		var shift=.077*age
		var travel=clampf(l[1].distance_to(r[1])/maxf(.001,r[2]-l[2]),.0,150.)
		alpha*=smoothstep(4.,24.,travel)
		var u=lerpf(l[2],r[2],f)*5.16
		var edge=1.055+shift
		var width=(.483+.114*smoothstep(26.,67.,travel))*(1.-.916*smoothstep(.12,1.,age))
		v(a+b*(edge-width),u,.0,alpha,phase-1.,true)
		v(a+b*edge,u,1.,alpha,phase-1.,true)
	m.surface_end()
func draw_surf(d):
	var phase=(t-d[2])/.62
	var grow=1.-pow(1.-phase,3.)
	var fade=1.-smoothstep(.102,.97,phase)
	for side in [-1.,1.]:
		m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 39:
			var u=float(i)/38.
			var h=maxf(.0,sin(u*PI))
			var x=(grow*3.54)*u*d[1]*side
			var crest=.796+.166*sin(u*23.+side*2.+phase*5.)+.091*cos(57.*u+side*5.-phase*8.)
			var lift=(pow(h,1.3)*.51+smoothstep(.32,.92,u)*.862)*crest*sin(PI*pow(phase,.527))
			var pos=d[0]+Vector3(x,.0,.02+.48*u)
			var power=fade*(1.-smoothstep(.82,1.,u))
			v(pos+Vector3.DOWN*.123,u*1.172,.0,power,.0)
			v(pos+Vector3(.67*side*u,1.32*lift*d[3],.082),u*1.172,1.,power,.0)
		m.surface_end()
# A shallow elliptical wake follows the wet path while both crests peel out.
func fault(x,radius,age,phase):
	var fade=1.-smoothstep(.881,1.306,age)
	var centre=Vector3(x,.063,-.23)
	material_override.set_shader_parameter("clock",t)
	var half_width=minf(1.34,radius*.558)
	var heat=clampf(phase-1.,.0,1.)
	for layer in 2:
		var radius1=radius-layer*(.388+.244*age)
		var span=.79 if not layer else .46
		m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 101:
			var a=i*TAU/100.
			var ax=cos(a)
			var az=sin(a)
			var drift=.042*sin(13.*a+8.71*age)+.055*sin(29.*a-4.71*age)
			var opacity=(.29+.71*pow(absf(ax),3.))*(1. if not layer else .498)
			for edge in [0.,1.]:
				var r=radius1-(.914-edge)*span+drift
				var point=centre+Vector3(ax*r,.016+.057*edge+absf(ax)*.037,az*half_width*r/radius)
				m.surface_set_color(Color(1.,.0,heat,opacity*fade))
				m.surface_set_uv(Vector2(1.62*a,edge))
				m.surface_add_vertex(point)
		m.surface_end()
	for side in [-1.,1.]:
		for j in 2:
			m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
			for k in 31:
				var f=k/30.
				var h=(.923-.123*age)*(1.-.34*j)*fade
				var lift=h*pow(f,.631)*(.92+.104*sin(23.*f+side*4.+age*5.))
				var span=(1.-f)*(1.62+age*.481)
				var n=centre+Vector3(side*(radius-span-.163*j),.0,.49-.799*j+.096*sin(5.*f))
				var alpha=fade*smoothstep(.0,.41,f)*(1.-smoothstep(.816,1.,f))*(1.-j*.312)
				var p=n+Vector3(side*(.62-.47*pow(f,3.)),lift,.026)
				v(n+Vector3.DOWN*.055,f*1.46+side*.187+age*.16,.0,alpha,heat)
				v(p,f*1.46+side*.187+age*.16,1.,alpha,heat)
			m.surface_end()

func update_sweep(dt,h,tip,visible_arc,phase,side):
	t+=dt
	var fade=.158 if phase==1 else .174
	if visible_arc:
		if not connected:seq+=1
		arcs.append([h,tip,t,seq])
	connected=visible_arc
	while not arcs.is_empty() and t-arcs[0][2]>fade:arcs.pop_front()
	while not clouds.is_empty() and t-clouds[0][2]>.62:clouds.pop_front()
	m.clear_surfaces()
	if arcs.is_empty() and clouds.is_empty():return
	material_override.set_shader_parameter("clock",t)
	for i in range(1,arcs.size()):
		if arcs[i-1][3]==arcs[i][3]:draw_band(arcs[i-1],arcs[i],fade,phase)
	for d in clouds:draw_surf(d)
