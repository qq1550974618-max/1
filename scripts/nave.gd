extends Node3D
const F=preload("res://scripts/forge.gd")
const Art=preload("res://shaders/painted.gdshader")
const Air=preload("res://shaders/airborne.gdshader")
const Eclipse=preload("res://shaders/lunar.gdshader")
const Water=preload("res://shaders/water.gdshader")
const Weather=preload("res://shaders/weather.gdshader")
const Fields=preload("res://prints/grain.png")
const Tiles=preload("res://prints/slate.png")
const Plates=[
	[preload("res://prints/wash.png"),3.82,-16.,-4.,47.5,20.5,-124],
	[preload("res://prints/coast.png"),2.74,-15.2,-3.6,52.3,18.8,-116],
	[preload("res://prints/apse.png"),1.86,-14.5,-3.85,62.,18.6,-110],
	[preload("res://prints/galleries.png"),1.435,-14.8,-3.8,71.6,18.5,-96],
	[preload("res://prints/garden.png"),1.144,-14.4,-3.10,81.,17.6,-83],
	[preload("res://prints/frieze.png"),.949,-12.7,8.55,81.5,5.3,-43],
	[preload("res://prints/leaves.png"),.777,-18.,-1.8,106.,17.7,52],
	[preload("res://prints/clock.png"),1.68,-6.77,-6.77,13.54,13.54,-103]]
const Lamps=[[-7.26,1.86],[-3.94,.72],[4.34,1.09],[8.45,2.6],[12.81,1.71],[16.75,2.09],[21.63,1.11],[25.01,1.09],[28.33,2.52],[33.42,.84],[36.05,2.61],[39.32,1.3],[43.61,2.46],[49.65,.71],[54.31,1.64],[59.7,2.48]]
# Local luminous flux at the lanterns. The spent lamps remain visible silhouettes.
const Flux=[.12,.38,.12,.90,.07,.41,.13,.16,.83,.04,.22,.05,.117,.0,.35,.11]
const Spans=[[-14.,9.,.0,.0],[9.,11.6,.0,.416],[11.6,14.,.416,.416],[15.86,20.1,.416,.416],[20.1,22.72,.416,.0],[24.24,36.71,.0,.0],[38.54,76.5,.0,.0]]
var rng=RandomNumberGenerator.new()
var env:Environment
var camera:Camera3D
var mirror:Camera3D
var pond:SubViewport
var lamps=[]
var plates=[]
var celestial=[]
var flock=preload("res://scripts/flight.gd").new()
var atm=[]
var waters=[]
var windmats=[]
var coasts:Node3D
var front:Node3D
var galleries:Node3D
var petals:Node3D
var lightshafts:Node3D
var relics:Node3D
var ground
const DEFAULT_MOOD=1
var mood=DEFAULT_MOOD
var clock=0.
var weather_pull=.0
var weather_offset=.0
var rain=.86
var fog=1.
var bloom=1.
var puddles=.91
var strength=1.
var warmth=1.
var focus=.71
var sky_gain=1.
var cam_height=3.81
var distance=20.4
var elevation=0.
var steps=PackedVector3Array()
var step_id=0
var strobe=0.
var eclipse=.0
var bounce=Vector3.ZERO
var ember_color=Color.WHITE
var edge_hue=Color.WHITE
var mist_tone=Color.WHITE
var lightning=0.
var wicks=[]
var fixtures=[]
var previous_time=.0
var rite=.0
var reverse=.0
var gale=.0
var wheel=.0
var glints=[]
var rim_lights=[]
var palette=[
 ["月下晚祷","233843","456274","91b2c4","ffb06a","c8e7ee"],
 ["落日花窗","9e574d","c38362","ffca9e","ff8c41","fff7cc"],
 ["翡翠雾港","224453","49927e","7cd2b1","ff7636","ffcb83"]]
func r(a,b):return rng.randf_range(a,b)
func v(a,b,c):return Vector3(a,b,c)
func frame(parent,material,p,w,h,priority,mask=1):
	var quad=QuadMesh.new()
	quad.size=Vector2(w,h)
	material.render_priority=priority
	var o=F.put(parent,quad,material,p)
	o.layers=mask
	return o
func place(p,x,y):
	return Vector3(x*p,3.81+(6.19-y)*p,20.4*(1.-p))
func engrave(i,parent):
	var row=Plates[i]
	var p=row[1]
	var sheet=Vector2(row[4],row[5])
	var pos=place(p,row[2]+row[4]*.5,row[3]+row[5]*.5)
	if i==7:pos=place(p,49./p,5.17)
	var extension=11.5 if i==5 else .0
	pos.x+=extension*p*.5
	var shader=F.shader(Art,{"extension":extension,"book":row[0],"noise_tex":Fields,"band":i,"dip":Vector2(row[2],row[3]),"canvas":sheet})
	var leaf=frame(parent,shader,pos,(row[4]+extension)*p,row[5]*p,row[6],2 if i in [5,6] else 1)
	leaf.name="Plate"+str(i)
	plates.append(shader)
	return leaf
func veil(parent,kind,xyz,w,h,rank,c,amp,slant=.24,mask=1):
	var m=F.shader(Air,{"weave":Fields,"kind":kind,"tone":c,"power":amp,"lean":slant,"seed":r(0.,41.),"rose":Plates[2][0]})
	var n=frame(parent,m,xyz,w,h,rank,mask)
	atm.append([m,amp,kind,c,n])
	return n
func halo(parent,pt,size,hue,intensity,rank=-80,mask=1):
	veil(parent,2,pt,size,size,rank,Color(hue),intensity,.0,mask)
func set_atmosphere():
	# Light is anchored to the actual rose, the breach in the gallery and the
	# glazed garden. At the clock only the occulted sun is visible.
	veil(galleries,3,place(1.852,.64,3.44),15.2,15.1,-108,Color("a4cde4"),.063)
	veil(lightshafts,0,v(.02,4.,-6.41),17.,13.4,-94,Color("a4d0e0"),.223)
	veil(lightshafts,5,v(13.76,4.77,-5.39),14.7,13.64,-94,Color("ffe1b0"),.125)
	veil(lightshafts,6,v(27.88,4.17,-3.97),17.86,12.46,-81,Color("ffdaa8"),.138)
	for q in [[-3.,1.32,17.,2.95,.041],[3.17,.84,12.3,1.4,.047],[16.88,1.49,16.,5.29,.058],[24.58,.93,15.,1.73,.034],[31.41,1.09,8.,2.21,.044],[36.3,1.65,10.,5.36,.052],[45.85,.76,14.,2.55,.032],[55.,2.7,16.,6.47,.055]]:
		veil(self,1,v(q[0],q[1],-4.5),q[2],q[3],-89,Color("93b5c2" if q[0]<22. or q[0]>34. else "e6c8a6"),q[4])
	for x in [-1.1,14.87,22.42,36.97,49.]:
		veil(self,1,v(x,-1.66,-1.24),r(15.,21.),3.16,-74,Color("7ba0ad"),.077)
	for x in [14.04,15.75,22.75,24.17,36.89,38.43]:
		veil(self,4,v(x,-1.47,-.18),r(.78,1.22),3.9,-72,Color("75a2b6"),.20)
	for j in Lamps.size():
		var a=Lamps[j]
		var q=v(a[0],floor_y(a[0])+(a[1] if a[1]>1.1 else .53),-2.93)
		var icy=a[0]>34. and a[0]<45.
		lamps.append(Vector4(q.x,q.y,Flux[j],1. if icy else 0.))
		if Flux[j]>.14:
			halo(galleries,q,(2.05 if a[1]>.72 else 1.56)+Flux[j]*1.42,"b6d7db" if icy else "ffb56e",Flux[j]*.131)
	halo(galleries,place(1.425,8.19,3.18),6.97,"e7b378",.069,-92)
	for j in 2:
		var m=F.shader(Eclipse,{"field":Fields,"hand":bool(j)})
		var p=place(1.683,49./1.683,5.17)
		if j:p.z+=.142
		frame(relics,m,p,17.32 if j==0 else 13.21,17.32 if j==0 else 13.21,-102 if j else -105)
		celestial.append(m)
func pave():
	ground=F.shader(Water,{"reflection":pond.get_texture(),"noise_tex":Fields,"slab":Tiles})
	waters=[ground]
	for q in Spans:
		var w=q[1]-q[0]
		var m=PlaneMesh.new()
		m.size=Vector2(Vector2(w,q[3]-q[2]).length()+.003,2.41)
		var floor=F.put(self,m,ground,v((q[0]+q[1])*.5,.5*(q[2]+q[3]),-.1646))
		floor.rotation.z=atan2(q[3]-q[2],w)
		floor.layers=2
	var basin=F.shader(Water,{"reflection":pond.get_texture(),"noise_tex":Fields,"slab":Tiles,"deep":true})
	waters.append(basin)
	var sea=PlaneMesh.new()
	sea.size=Vector2(124,52)
	F.put(self,sea,basin,v(26.,-2.27,-16.7)).layers=2
func setup():
	rng.seed=712057
	name="Cathedral"
	camera=Camera3D.new()
	camera.fov=32.5
	camera.near=.08;camera.far=184.
	add_child(camera)
	camera.current=true
	camera.position=v(0,cam_height,distance)
	pond=SubViewport.new()
	pond.name="TidalReflection"
	pond.size=Vector2i(672,378)
	pond.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	pond.world_3d=get_viewport().world_3d
	add_child(pond)
	mirror=Camera3D.new()
	mirror.fov=camera.fov
	mirror.near=camera.near
	mirror.far=camera.far
	mirror.cull_mask=1
	pond.add_child(mirror)
	mirror.current=true
	env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("14223a")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("7594b3")
	env.ambient_light_energy=.52
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.0
	env.glow_enabled=true
	env.glow_strength=.93
	env.glow_bloom=.008
	env.glow_hdr_threshold=1.076
	env.glow_hdr_scale=1.3
	env.glow_blend_mode=Environment.GLOW_BLEND_MODE_ADDITIVE
	var world=WorldEnvironment.new()
	world.environment=env
	add_child(world)
	mirror.environment=env.duplicate()
	mirror.environment.glow_enabled=false
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=v(-37,136,0)
	sun.light_energy=1.33
	sun.light_color=Color("a7dafe")
	add_child(sun)
	galleries=F.joint(self);galleries.name="Nave"
	front=F.joint(self);front.name="LensForeground"
	petals=F.joint(self)
	petals.add_child(flock)
	lightshafts=F.joint(self)
	relics=F.joint(self)
	coasts=F.joint(self)
	steps.resize(6)
	for i in 6:steps[i]=v(0,0,-9)
	for i in 8:engrave(i,[self,coasts,galleries,galleries,galleries,self,front,relics][i])
	set_atmosphere()
	suspend(preload("res://prints/rig_galleries.gd").FIXTURES,1.435,false)
	suspend(preload("res://prints/rig_leaves.gd").FIXTURES,.777,true)
	add_candles(preload("res://prints/wicks_galleries.gd").DATA,1.435,-95)
	add_candles(preload("res://prints/wicks_garden.gd").DATA,1.144,-82)
	pave()
	# A separate start point keeps the original 240 falling paths stable
	# independently of the number of emissive objects in a district.
	rng.seed=712057
	for _i in 225:r(.0,1.)
	drops()
	apply_look()
func suspend(records,depth,near):
	for row in records:
		var hook=F.joint(front if near else galleries,place(depth,row[1],row[2]))
		hook.name="Lantern_"+str(fixtures.size())
		var mat=F.shader(preload("res://shaders/brass.gdshader"),{"page":row[0],"close":near})
		var centre=Vector3(.0,-.5*row[4]*depth,.0)
		frame(hook,mat,centre,row[3]*depth,row[4]*depth,51 if near else -93,2 if near else 1)
		if not row[5].is_empty():add_candles(row[5],depth,-92,hook)
		fixtures.append([hook,mat,depth,.0,.0,centre.y])
func sway(t):
	var dt=clampf(t-previous_time,.0,.052)
	if previous_time>t:
		for state in fixtures:state[3]=.0;state[4]=.0
	previous_time=t
	for v1 in fixtures:
		var hook=v1[0]
		var tx=hook.position.x
		var seed=tx*3.362
		var far=v1[2]>1.
		var k=1.862+.173*sin(seed*.073) if far else 2.394+.31*cos(seed)
		var dx=tx-gust.x
		var wind=(.0177 if far else .037)*sin(t*.838+seed+.097*sin(t*1.51))
		wind+=(.007 if far else .024)*cos(t*1.671+.579*seed)
		var impulse=gust.z*exp(-absf(dx)*.23)*(.168 if far else .31)*gust.w
		impulse+=bounce.z*exp(-absf(tx-bounce.x)*.34)*signf(tx-bounce.x)*.417
		v1[4]+=dt*((wind+impulse-v1[3])*k*k-v1[4]*1.63)
		v1[3]=clampf(v1[3]+v1[4]*dt,-.175,.175)
		hook.rotation.z=v1[3]
		hook.rotation.y=.026*sin(seed+t*.81)+v1[3]*.36
		v1[1].set_shader_parameter("flicker",.957+.027*sin(t*3.971+seed)+.016*cos(t*7.46+seed*2.51))
		v1[1].set_shader_parameter("rite",rite)
func add_candles(data,factor,priority,hook=null):
	if data.is_empty():return
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=QuadMesh.new()
	mm.instance_count=data.size()
	for i in data.size():
		var record=data[i]
		var size=record[2]*.172
		var pos=place(factor,record[0],record[1]-size*.52)
		if hook!=null:pos-=hook.position
		pos.z+=.011
		mm.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*size*factor*5.8),pos))
		mm.set_instance_custom_data(i,Color(record[3],0.,0.))
	var n=MultiMeshInstance3D.new()
	n.name="Vigil"+str(wicks.size())
	var fire=F.shader(preload("res://shaders/vigil.gdshader"),{})
	fire.render_priority=priority
	n.multimesh=mm
	n.material_override=fire
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if hook:hook.add_child(n)
	else:galleries.add_child(n)
	wicks.append(fire)
# Curled petal meshes, simulated in the same coordinates as the character.
# A petal narrows at its stem, cups at its centre, and has a two-lobed lip.
func petal_surface(kind):
	var q=preload("res://scripts/enamel.gd").new()
	var rounder=kind==2
	var n=12
	var w=10
	for i in n+1:
		var u=i/float(n)
		var s=pow(maxf(.00012,sin(u*PI)),.437 if rounder else .839)
		var b=(.259 if rounder else .168)*s*((.543+.985*u) if rounder else (1.117-.39*u))
		for j in w+1:
			var v0=(j/float(w)) * 2.-1.
			var edge=v0*v0
			var notch=.097*exp(-13.*edge)+edge*.041 if rounder else .006+.031*edge
			var x=(u-.43)-pow(u,4.)*notch+.028*v0*s
			var y=v0*b+(.083 if rounder else .119)*sin(4.65*u)*s
			var z=(.143*edge-.073)*s+.264*u*u*u-.103*u+.052*v0*u
			var dir=Vector3(.103-.721*u*u,-v0*.836-.196*u,1.).normalized()
			q.vert(v(x,y,z),dir,u,j/float(w),.0)
			if i<n and j<w:
				var off=i*(w+1)+j
				q.quad(off,off+w+1,off+w+2,off+1)
	return q.mesh()
var gust=Vector4.ZERO
func drops():
	var counts=[2440,314,61,23]
	var samples=[3484,424,152,88]
	for i in counts.size():
		var m=F.shader(Weather,{"mode":i})
		windmats.append(m)
		var mm=MultiMesh.new()
		mm.mesh=QuadMesh.new() if i<=1 else petal_surface(i)
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.use_custom_data=true
		mm.instance_count=samples[i]
		mm.visible_instance_count=counts[i]
		for j in mm.instance_count:
			var pos=v(r(-14.,14.),r(-1.,9.),r(-5.87,4.24))
			var scale_t=v(1.,1.,1.)
			var hue=Color.WHITE
			var roll=.0
			match i:
				0:
					scale_t=v(r(.0041,.011),r(.087,.273),1.)
					roll=-.161+r(-.052,.02)
					hue=Color(.38,.611,.81,r(.056,.331))
				1:
					scale_t=Vector3.ONE*r(.033,.115)
					hue=Color(1.,r(.48,.74),.227,r(.38,.875)) if j%3 else Color(.503,.903,1.,r(.31,.71))
				2:
					scale_t=Vector3.ONE*r(.048,.143)
					roll=r(-PI,PI)
					hue=Color(r(.364,.771),r(.018,.097),r(.052,.121),r(.653,.916))
				3:
					scale_t=Vector3.ONE*r(.063,.132)
					roll=r(-PI,PI)
					hue=Color(r(.647,.9),r(.152,.372),.054,r(.601,.873))
			var t=Transform3D(Basis(Vector3.BACK,roll).scaled_local(scale_t),pos)
			mm.set_instance_transform(j,t)
			mm.set_instance_color(j,hue)
			mm.set_instance_custom_data(j,Color(r(0.,1.),r(0.,1.),r(0.,1.),r(0.,1.)))
		var n=MultiMeshInstance3D.new()
		n.name=["Rain","Dust","Roses","CopperLeaves"][i]
		n.multimesh=mm
		n.custom_aabb=AABB(v(-55,-12,-17),v(165,42,44))
		n.material_override=m
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.layers=2
		petals.add_child(n)

func ripple(x,z=0.):
	steps[step_id]=v(x,z,clock)
	step_id=(step_id+1)%6

static func floor_y(x):
	if x>36.71 and x<38.54:return -1.63
	if x>14.0 and x<15.86:return -1.46
	if x>22.72 and x<24.24:return -1.6
	if x>=9. and x<=11.6:return (x-9.)*.16
	if x>11.6 and x<20.1:return .416
	if x>=20.1 and x<=22.7:return (22.7-x)*.16
	return 0.

var court
var inside=false
var chapel=[]
var chapel_waters=[]
var rain_before=.86

func set_chapter(second):
	if inside==second:return
	if not court:
		chapel_waters=waters
		for n in get_children():
			if n is Node3D and n!=camera and not n is Light3D:chapel.append([n,n.visible])
		court=preload("res://scripts/courtyard.gd").new()
		add_child(court)
		court.setup(self)
	inside=second
	for parts in chapel:
		if inside:parts[1]=parts[0].visible
		parts[0].visible=not inside and parts[1]
	court.visible=inside
	if inside:rain_before=rain
	rain=.532 if inside else rain_before
	waters=court.surfaces if inside else chapel_waters
	ground=waters[0]
	env.ambient_light_color=Color("aecfee") if inside else Color("7594b3")
	env.ambient_light_energy=.742 if inside else .52
	for n in get_children():
		if n is DirectionalLight3D:
			n.light_color=Color("ffeac6") if inside else Color("a7dafe")
			n.rotation_degrees=v(-43,39,0) if inside else v(-37,136,0)
	apply_look()

func apply_look():
	if inside:
		court.apply_look()
		return
	var p=palette[mood]
	ember_color=Color(p[4])
	edge_hue=Color(p[3])
	mist_tone=Color(p[1])
	env.glow_intensity=.256*bloom
	env.tonemap_exposure=.923*strength
	for i in plates.size():
		var m=plates[i]
		m.set_shader_parameter("sky",mist_tone)
		m.set_shader_parameter("moon",edge_hue)
		m.set_shader_parameter("candle",ember_color)
		m.set_shader_parameter("soft",[1.06,1.48,.81,.35,.0,.0,3.15,.48][i]*focus)
		m.set_shader_parameter("heat",warmth)
		m.set_shader_parameter("light",1. if lightshafts.visible else .56)
		m.set_shader_parameter("sky_gain",sky_gain)
		m.set_shader_parameter("bias",1. if mood else .0)
		m.set_shader_parameter("air",fog)
	for m in atm:
		var v1=m[3].lerp(edge_hue,.57 if mood else .22) if m[3].b>m[3].r else m[3].lerp(ember_color,.32)
		var rate=warmth if m[2]==2 else fog
		if m[2]==3:rate=sky_gain
		if m[2]==4:rate=.55+rain*.45
		m[0].set_shader_parameter("tone",v1)
		m[0].set_shader_parameter("power",rate*m[1])
	for m in wicks:m.set_shader_parameter("warmth",warmth)
	for fix in fixtures:
		fix[1].set_shader_parameter("warmth",warmth)
		fix[1].set_shader_parameter("soft",focus)
	for m in windmats:m.set_shader_parameter("rain",rain)
	for w in waters:
		w.set_shader_parameter("lum",edge_hue)
		w.set_shader_parameter("light",sky_gain if lightshafts.visible else .0)
		w.set_shader_parameter("wet",puddles)
		w.set_shader_parameter("glow",warmth)
		w.set_shader_parameter("patter",rain)
		w.set_shader_parameter("lamps",PackedVector4Array(lamps))
func nearby(x):
	if inside:return court.nearby(x)
	var pair=Vector2(0.,0.)
	for l in lamps:
		var u=clampf(1.-absf(l.x-x)*.255,0.,1.)
		var weight=l.z*u*u*(3.-2.*u)
		if weight>absf(pair.y):pair=Vector2(l.x-x,weight*(1.-l.w*1.91))
	return pair
func update_scene(t:float,player:Vector3,target:Vector3):
	# The bell affects suspended rain, flame and glass. Foot ripples use world time.
	if t<clock:weather_offset=.0
	weather_offset+=clampf(t-clock,.0,.06)*weather_pull
	var climate=t-weather_offset
	clock=t
	if inside:
		strobe=.0
		court.step(climate,player)
	else:
		sway(t)
		for m in wicks:
			m.set_shader_parameter("clock",climate)
			m.set_shader_parameter("gust",gust)
			m.set_shader_parameter("flare",bounce)
			m.set_shader_parameter("rite",rite)
		if petals.visible:flock.flight(t,player)
		strobe=.014*pow(maxf(.0,cos(t*.071-1.3)),12.)
		for m in plates:m.set_shader_parameter("time",t)
		for i in [0,1,2,3]:plates[i].set_shader_parameter("storm",strobe*rain)
		for i in [3,4,5]:plates[i].set_shader_parameter("surge",bounce)
		plates[6].set_shader_parameter("hero",Vector2(player.x,player.y))
		plates[7].set_shader_parameter("eclipse",eclipse)
		for m in celestial:
			m.set_shader_parameter("time",t)
			m.set_shader_parameter("eclipse",eclipse)
			m.set_shader_parameter("reverse",reverse)
			m.set_shader_parameter("rite",rite)
		for q in atm:
			if absf(q[4].position.x-camera.position.x)<27.:q[0].set_shader_parameter("time",climate)
	for m in waters:
		m.set_shader_parameter("clock",t)
		m.set_shader_parameter("actor",Vector2(player.x,player.z))
		m.set_shader_parameter("enemy",Vector2(target.x,target.z))
		m.set_shader_parameter("heights",Vector2(player.y-(court.floor_y(player.x) if inside else floor_y(player.x)),target.y))
		m.set_shader_parameter("feet",steps)
		m.set_shader_parameter("surge",bounce)
	for m in ([] if inside else windmats):
		m.set_shader_parameter("origin",camera.position)
		m.set_shader_parameter("gust",gust)
		m.set_shader_parameter("clock",climate)
	mirror.position=camera.position
	mirror.position.y=2.*elevation-camera.position.y
	mirror.rotation=Vector3(-camera.rotation.x,camera.rotation.y,-camera.rotation.z)
	mirror.fov=camera.fov
