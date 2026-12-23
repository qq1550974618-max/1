extends Node3D
# The whole raised stone dais conducts the impact. Geometry is fixed to the
# courtyard rather than following either the camera or the knight's hand.
const F=preload("res://scripts/forge.gd")
const TERRACE=preload("res://scripts/courtyard.gd")
const COAL=preload("res://shaders/stonewake.gdshader")
# Collision runs in gameplay seconds, independent of the boss attack slider.
const SPAN=.4
const QUAKE_POWER=1.25*1.25 # Scales the ordinary strike once. At 1.584 this deals 2.475.
var ash
var stones
var energy
var struck=false
var age=8.
var popped=false
var seed_x=.0
var count=0
var falls=0
var left
var right

# One short fan from the point of contact. Secondary vents remain low
# enough to read the forward leg and the recovery through the impact.
const CAST=[
	[.08,2.56,.081,.0,-.45],[.19,1.84,.037,.016,.49],
	[.47,2.22,.069,.0,-.17],[.61,1.28,.026,.034,.7],
	[.86,1.91,.049,.01,.23],[.94,1.39,.024,.018,-.86],
	[1.32,1.38,.029,.013,.41],[1.70,.876,.027,.007,-.23],
	[2.07,1.18,.034,.017,.54],[2.55,1.47,.058,.0,-.26],
	[2.97,2.02,.054,.0,.29],[3.07,1.161,.037,.044,-.145]
]
var shards=ImmediateMesh.new()
var tongues=MeshInstance3D.new()
var towards=1.
func add_flare():
	var ember=StandardMaterial3D.new()
	ember.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	ember.vertex_color_use_as_albedo=true
	ember.cull_mode=BaseMaterial3D.CULL_DISABLED
	ember.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	ember.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	ember.render_priority=2
	tongues.material_override=ember
	tongues.mesh=shards
	tongues.layers=2
	tongues.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tongues.custom_aabb=AABB(Vector3(-3.,-.42,-2.),Vector3(6.,3.72,4.))
	add_child(tongues)
func ray_vertex(v,c):
	shards.surface_set_color(c)
	shards.surface_add_vertex(v)
func flash(t):
	shards.clear_surfaces()
	if t>=.272:return
	shards.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for key in CAST:
		var u=clampf((t-key[3])/(.171+.022*key[1]),.0,1.)
		var size=key[2]*(1.-smoothstep(.22,.97,u))
		var dir=Vector3(towards*cos(key[0]),sin(key[0]),key[4]).normalized()
		var normal=Vector3(-dir.y,dir.x,0.).normalized()*size
		var tail=dir*key[1]*u*u
		var head=dir*key[1]*(1.-pow(1.-u,4.))
		var shoulder=tail.lerp(head,.19)
		var strength=smoothstep(.0,.088,u)*(1.-smoothstep(.237,.965,u))
		var gold=Color(1.,.416,.058,strength)
		var white=Color(1.,.903,.473,.967*strength)
		var tip=Color(1.,.607,.22,.742*strength)
		ray_vertex(tail,white)
		ray_vertex(shoulder+normal,gold)
		ray_vertex(head,tip)
		ray_vertex(tail,white)
		ray_vertex(shoulder-normal,gold)
		ray_vertex(head,tip)
	shards.surface_end()

func setup():
	add_flare()
	top_level=true
	global_transform=Transform3D.IDENTITY
	left=TERRACE.SPANS[-1][0]
	right=TERRACE.SPANS[-1][1]
	var surface=PlaneMesh.new()
	surface.size=Vector2(right-left,2.39)
	energy=F.shader(COAL,{"grain":preload("res://prints/grain.png")})
	ash=F.put(self,surface,energy,Vector3(.5*(right+left),.027,-.157))
	ash.layers=2
	# Splinters have thickness. Each has its own lift, spin, take-off and landing.
	var mesh=PrismMesh.new()
	mesh.size=Vector3.ONE
	mesh.left_to_right=.263
	var batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_colors=true
	batch.mesh=mesh
	batch.instance_count=186
	var slate=StandardMaterial3D.new()
	slate.vertex_color_use_as_albedo=true
	slate.roughness=.849
	stones=MultiMeshInstance3D.new()
	stones.multimesh=batch
	stones.material_override=slate
	stones.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stones.custom_aabb=AABB(Vector3(left-2.,-.6,-3.),Vector3(right-left+4.,5.,6.))
	add_child(stones)
	for i in batch.instance_count:
		batch.set_instance_color(i,Color("f79c57") if i%6==0 else Color("66545a") if i%3==0 else Color("342f31"))
	hide()
func clear():
	shards.clear_surfaces()
	hide()
	age=8.
	popped=false
	struck=false

func debris(t):
	var batch=stones.multimesh
	for j in batch.instance_count:
		var u=float(j)/batch.instance_count
		var x=lerpf(left,right,u)
		var local=t-.086*(.5+.5*sin(j*71.))-.031*minf(1.,absf(x-seed_x)*.13)
		var life=.517+.249*sin(6.74*j)
		if local<=0. or local>life:
			batch.set_instance_transform(j,Transform3D(Basis.IDENTITY,Vector3(.0,-10.,.0)))
			continue
		var r=local/life
		var size=(.081+.045*cos(j*2.57))*(1.-smoothstep(.67,1.,r))
		var spin=Basis.from_euler(Vector3(2.14*j+r*5.72,j*3.7-9.44*r,j*.516+r*4.1))
		var vector=Vector3(x+local*(sin(j*7.38)+signf(x-seed_x)*1.72),14.1*local*(life-local)+.03,sin(j*13.91)*.841+local*cos(j*15.))
		batch.set_instance_transform(j,Transform3D(spin.scaled_local(Vector3(1.08,.68,1.53)*maxf(size,.001)),vector))

func erupt(g,e,at):
	count+=1
	seed_x=at.x
	towards=e.dir
	tongues.position=Vector3(at.x,.055,at.z+.152)
	age=.0
	struck=false
	popped=true
	e.splash=true
	e.crash(g,seed_x,1.272,false)
	e.take.once(g,"plunge")
	# One impact mix for the whole arena, never one per fragment or vent.
	for i in 23:
		var x=left+.73+i*1.533+.202*sin(i*74.47)
		if absf(x-g.camx)>16.6 and absf(x-g.x)>1.22:continue
		var pos=Vector3(x,.04,-.21+.609*sin(i*43.6))
		var s=signf(x-seed_x)
		var size=.644+.377*sin(1.311*i)
		g.emit("mist",pos,.433+.041*(i%4),"d18859",size*1.55,s,9)
		g.emit("drop",pos,.484+.046*(i%6),"ffac69",size*1.382,s,9)
		g.emit("shard",pos,.468,"ffcf75",.467+size*.58,s,5)
		g.trail.rime.break_water(pos,Vector3(s*.69,1.67+.66*cos(3.8*i),.0),.0,15,g.trail.time)
		if i%3==0:g.hall.ripple(x)
	g.shake=maxf(.15,g.shake)
	g.hall.ripple(g.x)
	g.hall.ripple(at.x)
	show()

func step(g,e,dt):
	if g.score.locked() or not e.alive:
		clear()
		return
	var warning=e.mode==e.PLUNGE and e.state=="wind"
	var committed=e.mode==e.PLUNGE and e.state=="cleave"
	if warning:
		age=8.
		seed_x=e.position.x+e.dir*e.PIN_X*e.STATURE
		popped=false
		struck=false
	elif popped:
		age+=dt
	if committed and not popped and not e.splash and (e.tip().y<=.053 or e.attack_phase()>.222):
		erupt(g,e,e.tip())
	if not warning and not committed and age>1.054:
		if visible:clear()
		return
	show()
	stones.visible=age<.919
	if stones.visible:debris(age)
	if age<.272 or shards.get_surface_count()>0:flash(age)
	energy.set_shader_parameter("hit_age",age if popped else -1.)
	energy.set_shader_parameter("origin",seed_x)
	energy.set_shader_parameter("charge",smoothstep(.154,.957,e.cadence()) if warning else 1.)
	if not popped or age+.000001>=SPAN or struck or not g.grounded or g.hp<=0 or g.x<left or g.x>right:return
	# Grounded evasions cannot clear an erupting floor. Keep cinematic and
	# post-damage invulnerability, and do not consume the hit during a jump.
	if g.inv>.0 and g.act not in ["dash","pass","vault"]:return
	g.inv=.0
	struck=true
	falls+=1
	g.emit("drop",Vector3(g.x,.053,.0),.572,"ffd98c",1.83,1.,20)
	var push_dir=signf(g.x-seed_x)
	e.hit_player(g,2,push_dir if push_dir else e.dir,e.IMPACT_DAMAGE*QUAKE_POWER)
