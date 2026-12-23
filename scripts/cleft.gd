extends Node3D
const F=preload("res://scripts/forge.gd")
var veil=MeshInstance3D.new()
var shards=MultiMeshInstance3D.new()
var slash=preload("res://scripts/redwake.gd").new()
var ash
var paint
var start=Vector3.ZERO
var side=1.

func setup():
	add_child(slash)
	slash.setup()
	add_child(veil)
	add_child(shards)
	var paper=QuadMesh.new()
	paper.size=Vector2(50.,22.)
	veil.mesh=paper
	paint=F.shader(preload("res://shaders/cleft.gdshader"),{"grain":preload("res://prints/grain.png")})
	veil.material_override=paint
	paint.render_priority=-2
	veil.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var solid=PrismMesh.new()
	solid.size=Vector3.ONE
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=solid
	mm.instance_count=109
	var r=RandomNumberGenerator.new()
	r.seed=728334
	for j in mm.instance_count:
		var size=r.randf_range(.027,.108)*(1.6 if j%5==2 else .82)
		var block=Basis.IDENTITY.scaled(Vector3(size,r.randf_range(.76,2.14)*size,1.13*size))
		mm.set_instance_transform(j,Transform3D(block,Vector3.ZERO))
		mm.set_instance_custom_data(j,Color(.7+16.6*r.randf(),r.randf(),r.randf(),r.randf()))
	shards.multimesh=mm
	shards.custom_aabb=AABB(Vector3(-27.,-4.,-4.),Vector3(54.,11.,8.))
	shards.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ash=F.shader(preload("res://shaders/cinder.gdshader"))
	shards.material_override=ash
	clear()

func clear():
	slash.clear()
	veil.visible=false
	shards.visible=false

func load_blade(e,grip,tip,q):
	side=e.dir
	start=Vector3(e.position.x,1.477,-1.61)
	veil.position=start
	veil.visible=true
	var spring=grip.lerp(tip,.24)
	paint.set_shader_parameter("sign_x",side)
	paint.set_shader_parameter("pivot",Vector2((spring.x-start.x)*side,spring.y-start.y))
	paint.set_shader_parameter("gait",q)

func loose(e):
	side=e.dir
	start=Vector3(e.position.x,e.HEIGHT,-1.61)
	veil.position=start
	shards.position=Vector3(start.x,.0,.0)
	paint.set_shader_parameter("sign_x",side)
	ash.set_shader_parameter("side",side)
	slash.begin(start,side)
	show_tear(.0)

func show_tear(time):
	veil.visible=false
	slash.advance(time)
	shards.visible=time<.811
	ash.set_shader_parameter("age",time)
