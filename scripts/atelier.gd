extends Node3D
# The body stays in the shared world. Separate orthographic colour and depth
# views let us place individual shaded pixels back into the scene's Z buffer.
const F=preload("res://scripts/forge.gd")
const GRID=512
const SPAN=3.2
var colour
var distance_map
var paint
var page
var eye=[]

var lighting=.0

var floor_mats=[]
var cursor=0
var next=.0
var traces=[]
var keeps=[]
var departure=.0
var embers:MultiMeshInstance3D
var shedding:ShaderMaterial
const FALL_END=1.11
const BREAK_UP=1.13
const LAST_MOTE=BREAK_UP+1.34
func scatter_portrait():
	shedding=F.shader(preload("res://shaders/remnant.gdshader"),{"portrait":colour.get_texture()})
	var batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.mesh=QuadMesh.new()
	batch.mesh.size=Vector2.ONE
	# Stratified portrait samples. Invisible cells never spawn particles.
	var columns=86
	var rows=35
	batch.instance_count=columns*rows
	var r=RandomNumberGenerator.new()
	r.seed=91371
	for j in rows:
		for i in columns:
			var index=j*columns+i
			var uv=Vector2(.037+.926*(i+r.randf())/columns,.492+.496*(j+r.randf())/rows)
			batch.set_instance_transform(index,Transform3D.IDENTITY)
			batch.set_instance_custom_data(index,Color(uv.x,uv.y,r.randf(),r.randf()))
	embers=MultiMeshInstance3D.new()
	embers.name="DepartingLight"
	embers.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	embers.multimesh=batch
	embers.material_override=shedding
	embers.layers=2|16
	embers.extra_cull_margin=3.1
	embers.visible=false
	page.add_child(embers)
func set_departure(elapsed,heading,actor,hall):
	var age=maxf(.0,elapsed-FALL_END)
	departure=clampf(age/BREAK_UP,.0,1.)
	actor.visible=age<LAST_MOTE
	page.visible=actor.visible
	paint.set_shader_parameter("release_progress",departure)
	paint.set_shader_parameter("release_sign",float(heading))
	embers.visible=age>.0 and actor.visible
	# During breakup, reflect the eroded colour pass rather than an intact body.
	page.layers=18 if age>.0 else 2
	hall.mirror.cull_mask=17 if age>.0 else 5
	if embers.visible:
		shedding.set_shader_parameter("residue_time",age)
		shedding.set_shader_parameter("heading",float(heading))

func isolate(o):
	if o is GeometryInstance3D:o.layers=4
	for n in o.get_children():isolate(n)
func make_pass(resolution,mask):
	var sv=SubViewport.new()
	sv.name="Ink" if mask==4 else "CharacterDepth"
	sv.world_3d=get_viewport().world_3d
	sv.size=Vector2i(resolution,resolution)
	sv.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	sv.transparent_bg=true
	sv.disable_3d=false
	sv.msaa_3d=Viewport.MSAA_2X if mask==4 else Viewport.MSAA_DISABLED
	add_child(sv)
	var cam=Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=SPAN
	cam.near=.1
	cam.far=8.
	cam.cull_mask=mask
	cam.environment=Environment.new()
	cam.environment.background_mode=Environment.BG_COLOR
	cam.environment.background_color=Color(0.,0.,0.,0.)
	sv.add_child(cam)
	cam.current=true
	eye.append(cam)
	return sv
func setup(actor,hall):
	name="MoonPorcelain"
	isolate(actor)
	hall.camera.cull_mask=3
	hall.mirror.cull_mask=5
	floor_mats=hall.waters
	colour=make_pass(GRID*3,4)
	distance_map=make_pass(GRID*2,12)
	for mat in floor_mats:mat.set_shader_parameter("silhouette",colour.get_texture())
	paint=F.shader(preload("res://shaders/live_ink.gdshader"),{"beauty":colour.get_texture(),"relief":distance_map.get_texture()})
	var sq=QuadMesh.new()
	sq.size=Vector2.ONE*SPAN
	page=F.put(self,sq,paint)
	page.layers=2
	page.extra_cull_margin=.84
	scatter_portrait()
	make_echo()
func follow(actor,cam,hall):
	var dance=actor.gesture=="bloom"
	var focus=.0
	paint.set_shader_parameter("moonlight",hall.eclipse)
	var close=1.-smoothstep(2.321,4.436,cam.global_position.z) if not dance else focus
	paint.set_shader_parameter("unravel",actor.dissolve)
	paint.set_shader_parameter("reverse",1. if actor.acting_phase>.5 else .0)
	paint.set_shader_parameter("hymn",actor.window(actor.acting_phase,.13,.26,.65,.84) if dance else .0)
	var span=lerpf(SPAN,1.447,close)
	var lift=actor.float_height
	var origin=actor.global_position+Vector3.UP*(1.2+.225*close+lift*.876)
	var tilt=clampf(atan2(cam.global_position.y-origin.y,cam.global_position.z),-.046,.129)
	var yaw=clampf(atan2(cam.global_position.x-origin.x,cam.global_position.z),-.139,.139)
	var frame=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,-tilt)
	if dance:
		var direction=(cam.global_position-origin).normalized()
		frame=Basis.looking_at(-direction,Vector3.UP)
	actor.clear_walk_hands(frame.z)
	for c in eye:
		c.size=span
		c.global_transform=Transform3D(frame,origin+frame.z*4.)
	page.global_transform=Transform3D(frame.scaled(Vector3.ONE*(span/SPAN)),origin)
	var feet=actor.foot_points
	for mat in floor_mats:
		var away=Vector3(0.,-12.,0.)*smoothstep(.56,.95,departure)
		mat.set_shader_parameter("sole_a",feet[0]+away)
		mat.set_shader_parameter("sole_b",feet[1]+away)
	if hall.inside:
		hall.court.bind(paint)
		hall.court.tick_mat(paint,hall.clock)
	paint.set_shader_parameter("ash_yard",hall.inside)
	var fire=hall.nearby(origin.x)
	var heat=clampf(maxf(.0,fire.y)*hall.warmth*.83+.04,.0,1.)
	paint.set_shader_parameter("sky",lerpf(heat,.74,.59*hall.eclipse))
	paint.set_shader_parameter("toward",clampf(fire.x+lighting,-1.,1.))
	var delta=hall.bounce.x-origin.x
	paint.set_shader_parameter("glint",Vector3(clampf(delta,-1.,1.),hall.bounce.y,hall.bounce.z*exp(-.79*absf(delta))))

func make_echo():
	var sq=QuadMesh.new()
	sq.size=Vector2.ONE*SPAN
	for i in 9:
		var snap=SubViewport.new()
		snap.size=Vector2i(GRID,GRID)
		snap.disable_3d=true
		snap.transparent_bg=true
		snap.render_target_update_mode=SubViewport.UPDATE_DISABLED
		add_child(snap)
		var blit=TextureRect.new()
		blit.texture=colour.get_texture()
		blit.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		blit.size=Vector2(GRID,GRID)
		snap.add_child(blit)
		var m=F.shader(preload("res://shaders/echo.gdshader"),{"plate":snap.get_texture(),"noise_field":preload("res://prints/grain.png"),"still_life":i>=6})
		var shade=F.put(self,sq,m)
		shade.layers=2
		shade.visible=false
		shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if i<6:traces.append([snap,shade,m,.0,.2])
		else:keeps.append([snap,shade,m])
func imprint(i,p):
	var slot=keeps[i]
	slot[0].render_target_update_mode=SubViewport.UPDATE_ONCE
	slot[1].global_transform=page.global_transform
	slot[1].position.z=-.21
	slot[1].position.x+=p.x-get_parent().x
	slot[2].set_shader_parameter("hue",Color("ff513c"))
	slot[2].set_shader_parameter("mixing",.978)
func recall(i,power):
	if i>=keeps.size():return
	var slot=keeps[i]
	slot[1].visible=power>.003
	if slot[1].visible:slot[2].set_shader_parameter("opacity",power*.586)
func flush():
	for slot in keeps:slot[1].visible=false
	for q in traces:
		q[1].visible=false
		q[3]=.0
	next=.0
func ghost(dt,action,n):
	if dt<=0.:return
	var dash=action=="dash"
	var spin=false
	var recording=(dash and n>.092 and n<.156) or (spin and n>.33 and n<.631) or (action=="vault" and n>.278 and n<.656) or (action=="warp" and n>.034 and n<.197) or (action=="rift" and n>.081 and n<.532) or (action=="soar" and (n>.144 and n<.431 or n>.651 and n<.799))
	next-=dt
	for q in traces:
		q[3]-=dt
		q[1].visible=q[3]>.0
		if q[1].visible:q[2].set_shader_parameter("opacity",clampf(q[3]/q[4],.0,1.))
	if recording and next<=.0:
		# A turn around a fixed pivot does not leave a stack of solid figures.
		var recent=traces[cursor]
		if recent[3]>.0 and recent[1].global_position.distance_squared_to(page.global_position)<.267:
			next=.017
			return
		next=.058 if dash else .074
		cursor=(cursor+1)%traces.size()
		var a=traces[cursor]
		a[0].render_target_update_mode=SubViewport.UPDATE_ONCE
		a[1].global_transform=page.global_transform
		a[1].position.z-=.216
		a[2].set_shader_parameter("hue",Color("c9f2ff") if dash else Color("e1f9ff"))
		a[2].set_shader_parameter("mixing",.647 if dash else .473)
		a[4]=.179 if dash else .216
		a[3]=a[4]
		a[1].visible=true
		a[2].set_shader_parameter("opacity",1.)
	if not recording:next=.0
