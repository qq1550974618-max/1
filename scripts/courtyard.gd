extends Node3D
const F=preload("res://scripts/forge.gd")
const Frond=preload("res://shaders/frond.gdshader")
const Air=preload("res://shaders/after_rain.gdshader")
const Stone=preload("res://shaders/court_mat.gdshader")
const Water=preload("res://shaders/lagoon.gdshader")
const Sunset=preload("res://shaders/court_sky.gdshader")
const Shadow=preload("res://shaders/solar.gdshader")
const Grain=preload("res://prints/grain.png")
const Tiles=preload("res://prints/slate.png")
const Headland=preload("res://scripts/headland.gd")
const Panorama=preload("res://shaders/wind_garden.gdshader")
const TABLEAUX=[
	[preload("res://prints/glen_peak.png"),3.82,-17.,-4.2,51.8,17.9,-123],
	[preload("res://prints/glen_weir.png"),2.72,-16.7,-4.,59.5,18.,-115],
	[preload("res://prints/glen_copse.png"),1.88,-17.8,-3.5,72.6,17.3,-105],
	[preload("res://prints/glen_walk.png"),1.462,-19.75,-2.1,85.2,15.2,-84],
	[preload("res://prints/glen_border.png"),1.122,-18.8,1.71,97.5,10.5,-49],
	[preload("res://prints/glen_lip.png"),.959,-20.6,8.84,110.8,5.7,-6],
	[preload("res://prints/glen_screen.png"),.777,-23.8,-2.24,131.1,18.6,48]]
# Narrow plates use independent seeds, projected origins and distances.
const MEMORIAL=[
	[preload("res://prints/glen_bastion.png"),2.285,6.93,.23,29.,9.86,-111,1,"Keep"],
	[preload("res://prints/glen_crossing.png"),1.68,-9.03,.97,38.8,9.82,-93,3,"Ravine"],
	[preload("res://prints/glen_grove.png"),1.313,-15.18,1.54,66.4,9.68,-69,3,"Quay"],
	[preload("res://prints/glen_hart.png"),1.173,-6.45,2.44,5.4,8.19,-14,4,"Hart"],
	[preload("res://prints/yard_abbey.png"),1.395,27.2,4.10,27.10,7.59,-76,3,"ReturnGallery"],
	[preload("res://prints/yard_spandrel.png"),1.086,-15.5,6.59,85.3,4.21,-27,4,"GardenVerges"]]
# Art-only comparison. The camera, existing reflection plane and gameplay
# nodes are deliberately shared. The superseded river overlay is not loaded.
const EarlyWalk=preload("res://prints/before_glen_walk.png")
const EarlyPiers=preload("res://prints/before_glen_grove.png")
const EarlyBronze=preload("res://prints/before_glen_hart.png")
const EarlyBrightPiers=preload("res://prints/before_yard_grove.png")
const EarlyBrightBronze=preload("res://prints/before_yard_hart.png")
const EarlyPaving=preload("res://prints/before_yard_paving.png")
const EarlyQuay=preload("res://prints/before_yard_quay.png")
var earlier=false
var walk_ink:ShaderMaterial
var gallery_additions=[]
var offerings=[[],[]]
var flag_shapes=[]

func set_edition(prior:bool):
	earlier=prior
	walk_ink.set_shader_parameter("book",EarlyWalk if earlier else TABLEAUX[3][0])
	mats[11].set_shader_parameter("coping",EarlyQuay if earlier else preload("res://prints/yard_quay.png"))
	for m in surfaces:
		m.set_shader_parameter("coursing",EarlyPaving if earlier else preload("res://prints/yard_paving.png"))
	for mat in palette:
		if mat.shader in [Stone,Panorama,Water,Frond]:
			mat.set_shader_parameter("prior_court",earlier)
	for mat in wind:mat.set_shader_parameter("prior_court",earlier)
	for node in gallery_additions:node.visible=not earlier
	for i in 2:
		for node in offerings[i]:node.visible=earlier==(i==1)
	for pair in flag_shapes:pair[0].mesh=pair[2] if earlier else pair[1]
	grade_distance(enhanced)

func paint_banks():
	for j in TABLEAUX.size():
		var a=TABLEAUX[j]
		var p=a[1]
		var pos=hall.place(p,a[2]+a[4]*.5,a[3]+a[5]*.5)
		var mat=receiver(Panorama,{"book":a[0],"band":j})
		var layer=hall.frame(self,mat,pos,p*a[4],p*a[5],a[6],2 if j>4 else 1)
		layer.name="Glen"+str(j)
		if j==3:walk_ink=mat
		if j==5:
			# Keep the trailing vine tips on the front wall, below the playable lip.
			layer.position+=Vector3(0,-.208,.714)
	for index in MEMORIAL.size():
		var a=MEMORIAL[index]
		var p=a[1]
		var pos=hall.place(p,a[2]+a[4]*.5,a[3]+a[5]*.5)
		var mat=receiver(Panorama,{"book":a[0],"band":a[7],"plate_id":index+1})
		if index==3:
			stag_ink=mat
			mat.set_shader_parameter("stone_base",preload("res://prints/yard_plinth.png"))
		if index==2:pier_ink=mat
		var layer=hall.frame(self,mat,pos,p*a[4],p*a[5],a[6],1)
		layer.name=a[8]
		if index>=4:gallery_additions.append(layer)
var shoals=[]
const MILL_HUB=Vector3(28.921,2.131,-5.47)
var rotor:Node3D
const SPANS=[[-14.,3.6,0.,0.],[3.6,7.2,0.,.62],[7.2,12.8,.62,.62],[14.33,20.8,.62,.62],[20.8,25.4,.62,0.],[25.4,33.6,0.,0.],[35.9,72.,0.,0.]]
const REGIONS=["枫 影 汀 岸","雾 河 栈 桥","飞 瀑 水 庭","余 烬 誓 台"]
var surfaces=[]
var sky
var mats=[]
var haze=[]
var wind=[]
var palette=[]
var foliage_shapes={}
var foliage_batches=[]
var enhanced=false
var fires=[]
var torches=[]
var next_torch=[]
var rng=RandomNumberGenerator.new()
var hall
var sun_map
var sun_frame
var copy_list=[]
var mounted={}
var fuel=PackedVector4Array()
var fronts=[]
const SUN=Vector3(.39,.68,-1.)
static func region(x):
	return 0 if x<7.2 else 1 if x<21.8 else 2 if x<37.76 else 3

static func floor_y(x):
	if x<SPANS[0][0] or x>SPANS[-1][1]:return .0
	for row in SPANS:
		if x<row[0]:return -1.67
		if x<=row[1]:return lerpf(row[2],row[3],(x-row[0])/(row[1]-row[0]))
	return .0

func quad(w,h,detail=0):
	var q=QuadMesh.new()
	q.size=Vector2(w,h)
	q.subdivide_width=detail
	q.subdivide_depth=detail
	return q

func receiver(code,opt={}):
	var m=F.shader(code,opt)
	palette.append(m)
	return m
func bind(m):
	if mounted.has(m):return
	mounted[m]=true
	m.set_shader_parameter("sun_depth",sun_map.get_texture())
	m.set_shader_parameter("light_view",sun_frame)
	m.set_shader_parameter("mill_center",MILL_HUB)
	m.set_shader_parameter("weather_map",Grain)
	m.set_shader_parameter("ash_yard",true)
# The alpha paintings do not write depth. Composite air, falls and lights
# between their real receivers, so the opposite bank can't veil a nearer tower.
func strata(z):
	if z < -35.09:return -119
	if z < -26.211:return -114
	if z < -17.96:return -108
	if z < -13.87:return -99
	if z < -9.423:return -89
	if z < -6.391:return -78
	if z < -2.491:return -56
	if z < -1.58:return -31
	return -19

func stile_lights():
	# Fixtures live in hundredths of their own painting's projection.
	# Their positions still follow the same 3D camera in combat and close-ups.
	var points=[]
	for d in [-1.,1.]:
		for u in [41.,174.,307.]:
			var k=u/419.
			points.append([1.68,799.+d*u,625.+k*k*(129.+110.*k),1.28,u>300.])
		points.append([1.68,799.+d*21.,392.,.76,false])
		points.append([1.462,-289.+d*291.,283.,1.32,false])
		points.append([1.462,2112.+d*186.,652.,1.74,false])
	for item in points:
		var pos=hall.place(item[0],item[1]*.01,item[2]*.01)
		var lit=Vector3(.559,1.134,1.226) if item[4] else Vector3(1.27,.553,.184)
		flare(pos+Vector3.BACK*.025,Vector2(1.06,1.23)*item[3]*item[0],5,lit,.324,pos.x*.481)

func flare(pos,s,kind,color,energy,bias=.0):
	var m=receiver(Air,{"kind":kind,"power":color,"strength":energy,"bias":bias,"local_spray":kind==2 and s.x<55.})
	m.render_priority=strata(pos.z)+1 if kind==0 or kind==2 or kind==5 else -12
	var n=F.put(self,quad(s.x,s.y),m,pos)
	haze.append([m,n,energy])
	return n
func flame(p,d,large=false):
	var scale_value=d*3.21
	flare(p+Vector3.BACK*.418,Vector2.ONE*scale_value,1,Vector3(1.81,.571,.127),.149 if large else .252 if d>.33 else .55,p.x)
	if d>.33:
		flare(p+Vector3.BACK*.249,Vector2(scale_value*2.8,scale_value*.326),3,Vector3(1.221,.519,.231),.031,p.x)
		torches.append(Vector4(p.x,p.y,p.z,2.46*d*d))
	else:next_torch.append(Vector4(p.x,p.y,p.z,.34))
func nearby(x):
	var candidate=Vector2(0.,0.)
	for f in torches:
		var d=(x-f.x)
		var v=f.w/(.569+.27*d*d+.057*f.y*f.y+.094*f.z*f.z)
		if v>candidate.y:candidate=Vector2(f.x-x,v)
	return candidate
func group_flames():
	for light in next_torch:
		var same=false
		for i in torches.size():
			var a=torches[i]
			if absf(a.x-light.x)<1.12 and absf(a.y-light.y)<.83:
				torches[i]=a+Vector4(0.,0.,0.,light.w)
				same=true
				break
		if not same:torches.append(light)
	fuel.resize(12)
var detail_root=Node3D.new()
var pendants=[]
var last_pendulum=-1.
func pendulum(t:float,eye:Vector3):
	var delta=clampf(t-last_pendulum,.0,.049) if last_pendulum>0.0 else .0
	last_pendulum=t
	for item in pendants:
		var hook=item[0]
		var phase=item[2]
		var drop=item[1]
		var x=hook.position.x
		var wind=.071*sin(.91*t+.446*x)+.037*sin(1.82*t+phase)+.018*sin(t*3.011+x*.151)
		var force=hall.gust.w*hall.gust.z*.71*exp(-.268*abs(x-hall.gust.x))
		var angle=item[4]
		var speed=item[5]
		speed+=((wind+force-angle)*10.1/maxf(.61,-drop.y)-2.211*speed)*delta
		angle=clampf(angle+speed*delta,-.41,.41)
		hook.rotation=Vector3(.037*cos(phase+t),.239*sin(x*.215+t*.763),angle)
		item[4]=angle;item[5]=speed

func light_mix(t,eye):
	var j=0
	if enhanced:
		pendulum(t,eye)
		for f in pendants:
			var p=f[0].transform*f[1]
			if p.z< -10. or absf(p.x-eye.x)>13.53:continue
			var k=f[3]*f[3]*(1.41+.067*sin(6.11*t+f[2])+.024*cos(13.94*t+f[2]))
			fuel[j]=Vector4(p.x,p.y,p.z,k*hall.warmth)
			j+=1
	for f in torches:
		if absf(f.x-eye.x)>18.:continue
		var intensity=f.w*(.895+.076*sin(f.x+t*7.93)+.045*sin(.711*f.z+t*15.19))
		fuel[j]=Vector4(f.x,f.y,f.z,intensity*hall.warmth)
		j+=1
		if j==12:break
	while j<12:
		fuel[j]=Vector4.ZERO
		j+=1
func pools():
	for deep in [false,true]:
		var m=receiver(Water,{"reflection":hall.pond.get_texture(),"noise_tex":Grain,"slab":Tiles,"deep":deep})
		m.set_shader_parameter("coursing",preload("res://prints/yard_paving.png"))
		surfaces.append(m)
		if deep:
			var water=PlaneMesh.new()
			water.size=Vector2(178.,77.)
			F.put(self,water,m,Vector3(26.,-1.67,-21.)).layers=2
			continue
		for s in SPANS:
			var dx=s[1]-s[0]
			var dy=s[3]-s[2]
			var mid=Vector3((s[1]+s[0])*.5,(s[2]+s[3])*.5,0)
			var plane=PlaneMesh.new()
			plane.size=Vector2(Vector2(dx,dy).length()+.003,2.423)
			var n=F.put(self,plane,m,mid+Vector3(.0,.003,-.161))
			n.rotation.z=atan2(dy,dx)
			n.layers=2
func air(band,count):
	var m=F.shader(Frond,{"band":band})
	m.render_priority=[-15,2,5,-11,-19,-54,54][band]
	var a=MultiMesh.new()
	a.transform_format=MultiMesh.TRANSFORM_3D
	a.use_custom_data=true
	a.mesh=quad(2.,2.,9 if band<3 else 0)
	a.instance_count=count
	for i in count:
		var x=rng.randf_range(-20.,20.)
		var y=rng.randf_range(-.3,12.6)
		var z=rng.randf_range(-8.6,-3.29)
		if band==1:z=rng.randf_range(1.62,4.2)
		if band==2:z=rng.randf_range(8.5,10.46)
		if band==3:z=rng.randf_range(-6.7,4.31)
		if band==6:
			z=rng.randf_range(6.87,11.73)
			y=rng.randf_range(.12,7.4)
		if band==4:
			var arc=shoals[i%shoals.size()]
			x=arc[0].x+rng.randf_range(-.536,.536)*arc[1]
			y=arc[0].y+.116
			z=arc[0].z+rng.randf_range(.0,1.771)
		if band==5:
			x=MILL_HUB.x
			y=MILL_HUB.y
			z=MILL_HUB.z
		a.set_instance_transform(i,Transform3D(Basis(),Vector3(x,y,z)))
		a.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	var n=MultiMeshInstance3D.new()
	n.multimesh=a
	n.custom_aabb=AABB(Vector3(-64,-12,-20),Vector3(180,44,45))
	if band==5:n.custom_aabb=AABB(MILL_HUB+Vector3(.3,-3.8,-1.),Vector3(4.72,8.4,3.7))
	n.material_override=m
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if band in [1,2,3,6]:n.layers=2
	add_child(n)
	wind.append(m)

func atlas():
	# Orthographic view of the actual architecture, trunks and canopies.
	sun_map=SubViewport.new()
	sun_map.size=Vector2i(4096,2048)
	sun_map.world_3d=hall.camera.get_viewport().world_3d
	sun_map.render_target_update_mode=SubViewport.UPDATE_ONCE
	sun_map.name="BakedSunMask"
	add_child(sun_map)
	var cam=Camera3D.new()
	sun_map.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=60.
	cam.far=129.
	cam.near=.2
	cam.cull_mask=128
	var target=Vector3(27.,6.,-4.)
	cam.look_at_from_position(target+SUN.normalized()*72.,target,Vector3.UP)
	cam.environment=Environment.new()
	cam.environment.background_mode=Environment.BG_COLOR
	cam.environment.background_color=Color.BLACK
	cam.current=true
	sun_frame=cam.global_transform.affine_inverse()
	var hard=F.shader(Shadow)
	var fronds=F.shader(Shadow,{"leaves":1.})
	var shadow_root=Node3D.new()
	add_child(shadow_root)
	for obj in get_children():
		if not obj is GeometryInstance3D or not obj.material_override in mats:continue
		var idx=mats.find(obj.material_override)
		if idx in [3,7,10,12,13,14]:continue
		var bounds=obj.get_aabb()
		var center=obj.transform*bounds.get_center()
		if center.y<.19 or center.z< -32. or center.z>2.1:continue
		var clone
		if obj is MultiMeshInstance3D:
			clone=MultiMeshInstance3D.new()
			clone.multimesh=obj.multimesh
		elif obj is MeshInstance3D:
			clone=MeshInstance3D.new()
			clone.mesh=obj.mesh
		else:continue
		clone.material_override=fronds if idx==6 or idx==8 else hard
		clone.transform=obj.transform
		clone.layers=128
		clone.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shadow_root.add_child(clone)
	copy_list.append(shadow_root)

func setup(host):
	hall=host
	name="AshGarden"
	rng.seed=118763
	for i in 16:mats.append(receiver(Stone,{"substance":i}))
	sky=F.put(self,quad(340.,167.),receiver(Sunset),Vector3(28,8.,-116.))
	mats[11].set_shader_parameter("coping",preload("res://prints/yard_quay.png"))
	paint_banks()
	stile_lights()
	pools()
	Headland.new(self).build()
	for node in get_children():
		if node is MultiMeshInstance3D and foliage_shapes.has(node.multimesh.mesh):
			var original=node.multimesh.mesh
			foliage_batches.append([node.multimesh,original,foliage_shapes[original]])
	foliage_shapes.clear()
	group_flames()
	detail_root.name="CourtyardAccents"
	add_child(detail_root)
	preload("res://scripts/pendants.gd").new(self).fixtures()
	detail_root.hide()
	for z in [-18.,-9.4,-4.73,-1.33,.792]:
		var soft=.128 if z<-2. else .048
		flare(Vector3(26.,4.83,z),Vector2(166.,17.),0,Vector3(1.,.96,.932),soft,1.956)
	for z in [-23.,-11.47,-5.867,-2.29]:
		var h=6.94 if z<-6. else 2.923
		flare(Vector3(31.,.394+abs(z)*.096,z),Vector2(168.,h),2,Vector3(.211,.364,.518),.097 if z<-3. else .039)
	for i in 7:
		rng.seed=88214+293*i
		air(i,[44,19,13,257,201,263,78][i])
	preload("res://scripts/garden_boughs.gd").new().setup(self)
	atlas()
	for mat in palette:bind(mat)
	set_edition(false)

# Both sets of plates share the original camera and parallax anchors.
const DistantPiers=preload("res://prints/yard_grove.png")
var pier_ink:ShaderMaterial
const Bronze=preload("res://prints/yard_hart.png")
var stag_ink:ShaderMaterial
func grade_distance(enabled:bool):
	enhanced=enabled
	detail_root.visible=enabled
	var piers=DistantPiers if enabled else MEMORIAL[2][0]
	var hart=Bronze if enabled else MEMORIAL[3][0]
	if earlier:
		piers=EarlyBrightPiers if enabled else EarlyPiers
		hart=EarlyBrightBronze if enabled else EarlyBronze
	pier_ink.set_shader_parameter("book",piers)
	stag_ink.set_shader_parameter("book",hart)
	for row in foliage_batches:row[0].mesh=row[2] if enabled else row[1]
	for mat in palette:
		if mat.shader in [Stone,Panorama,Water,Air,Frond]:
			mat.set_shader_parameter("depth_grade",1.0 if enabled else 0.0)

func apply_look():
	var t=[Vector3(.549,.863,1.245),Vector3(1.064,.984,.925),Vector3(.72,1.114,.894)][hall.mood]*hall.sky_gain
	hall.edge_hue=[Color("99c2e1"),Color("ffb176"),Color("ffe7af")][hall.mood]
	hall.ember_color=Color("ffab55")
	hall.mist_tone=Color("778cab")
	hall.env.glow_intensity=.231*hall.bloom
	hall.env.tonemap_exposure=.917*hall.strength
	for m in palette:
		m.set_shader_parameter("glaze",t)
		m.set_shader_parameter("rain_mist",hall.fog)
	for m in wind:m.set_shader_parameter("grade",t)
	for m in surfaces:
		m.set_shader_parameter("wet",hall.puddles)
		m.set_shader_parameter("lum",hall.edge_hue)
		m.set_shader_parameter("light",hall.sky_gain)
		m.set_shader_parameter("patter",.553*hall.rain)

var ember_tip=Vector4.ZERO
var ember_guard=Vector3.ZERO
func sword_light(knight):
	ember_tip=Vector4.ZERO
	if not knight.visible or not knight.alive or knight.radiated_heat<=.001:return
	var tip=knight.tip()
	ember_tip=Vector4(tip.x,tip.y,tip.z,knight.radiated_heat)
	ember_guard=knight.paddle.global_position.lerp(tip,.221)

func tick_mat(m,t):
	m.set_shader_parameter("ember_tip",ember_tip)
	m.set_shader_parameter("ember_guard",ember_guard)
	m.set_shader_parameter("dusk_time",t)
	m.set_shader_parameter("vigil",hall.rite)
	m.set_shader_parameter("tapers",fuel)
	m.set_shader_parameter("shard_light",Vector4(hall.bounce.x,.97,.0,hall.bounce.z))

func step(t,player):
	if rotor:rotor.rotation.z=-t*.25
	for i in [6,8,9,13,14]:mats[i].set_shader_parameter("swirl",hall.gust)
	var eye=hall.camera.global_position
	light_mix(t,eye)
	for m in palette:tick_mat(m,t)
	for m in fires:m.set_shader_parameter("wind_pulse",hall.gust)
	for a in wind:
		a.set_shader_parameter("clock",t)
		a.set_shader_parameter("hero",player)
		a.set_shader_parameter("gust",hall.gust)
		a.set_shader_parameter("observer",eye)
