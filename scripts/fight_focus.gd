extends "res://scripts/foil.gd"
# This node owns the temporary eclipse pass and the high-contrast threat marks.
# All combat clocks, trajectories and collision tests remain with the simulation.
const Notes=preload("res://scripts/aria.gd")
const RED=Color(1.12,.072,.091)
const WARM=Color(1.67,.38,.081)
const HOT=Color(1.95,1.10,.49)
const PEARL=Color(1.7,1.64,1.43)
const BACKING=Color(.016,.005,.027)
var veil_mesh
var passes=[]
var on=false
var hero_rim

# Precompiled foreground variants share their GLSL with the standard
# effects. The original materials stay installed for all other skills.
func make_pass(obj,shader,priority,portrait):
	var old=obj.material_override
	var copy=ShaderMaterial.new()
	copy.shader=shader
	copy.render_priority=priority
	for field in old.shader.get_shader_uniform_list():
		var item=old.get_shader_parameter(field.name)
		if item!=null:copy.set_shader_parameter(field.name,item)
	copy.set_shader_parameter("fc_pose_tex",portrait)
	passes.append([obj,old,copy,priority])
func attach(g):
	var hero=g.atelier.colour.get_texture()
	make_pass(g.dream.moon_disk,preload("res://shaders/front_eclipse_dial.gdshader"),64,hero)
	make_pass(g.dream.flock,preload("res://shaders/front_swallowtail.gdshader"),67,hero)
	make_pass(g.dream.silk,preload("res://shaders/front_brocade.gdshader"),71,hero)
	make_pass(g.dream,preload("res://shaders/front_lucent.gdshader"),75,hero)
	make_pass(g.dream.prop,preload("res://shaders/front_lace.gdshader"),77,hero)
	veil_mesh=MeshInstance3D.new()
	var card=QuadMesh.new()
	card.size=Vector2(2.,2.)
	veil_mesh.mesh=card
	veil_mesh.layers=2
	veil_mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	veil_mesh.extra_cull_margin=128.
	var veil=ShaderMaterial.new()
	veil.shader=preload("res://shaders/eclipse_veil.gdshader")
	veil.render_priority=54
	veil_mesh.material_override=veil
	veil_mesh.visible=false
	add_child(veil_mesh)
	hero_rim=MeshInstance3D.new()
	hero_rim.mesh=card
	hero_rim.layers=2
	hero_rim.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hero_rim.extra_cull_margin=128.
	hero_rim.visible=false
	var ink=ShaderMaterial.new()
	ink.shader=preload("res://shaders/hero_rim.gdshader")
	ink.render_priority=84
	ink.set_shader_parameter("fc_pose_tex",hero)
	hero_rim.material_override=ink
	add_child(hero_rim)
	material_override=ShaderMaterial.new()
	material_override.shader=preload("res://shaders/tell.gdshader")
	material_override.render_priority=92
	layers=2
	extra_cull_margin=128.
func prepare(g):
	var seconds=g.aria.view_time(g)
	var use_front=not g.finished and seconds>=2.08 and seconds<Notes.DURATION and not g.editing and g.score.cue==""
	if use_front!=on:
		on=use_front
		for p in passes:
			p[0].material_override=p[2] if on else p[1]
func envelope(x,a,b,c,d):
	return smoothstep(a,b,x)*(1.-smoothstep(c,d,x))

func light_choir(g,e,playing,mood,held):
	var local=e.visible and e.alive and playing
	var close=(1.-smoothstep(1.39 if e.boss else .956,3.4 if e.boss else 2.39,absf(g.x-e.position.x))) if local else .0
	close*=1.-smoothstep(1.374,3.,absf(g.y+.897-e.position.y))
	var cast=signal_power(e) if local and not held and (g.chapter or not e.boss) else .0
	var a=e.gem.global_position
	var b=a
	var counter=local and not held and e.can_counter()
	if g.chapter:
		a=e.focus(0);b=e.focus(1)
		if e.boss:
			a=e.focus(0 if e.dir<0 else 1)
			b=e.paddle.to_global(Vector3.UP*.66)
	elif cast>.0 and e.mode==1:
		a=e.focus(0);b=e.focus(1)
	elif cast>.0 and e.mode==0:
		b=e.mask.global_position
	elif cast>.0 and e.mode in [2,3,4]:
		a=e.focus(0);b=e.focus(1)
	e.mat.set_shader_parameter("answer_time",e.cadence() if counter and not (g.chapter and e.mode==14) else -1.)
	if counter:e.mat.set_shader_parameter("answer_core",e.mode==0)
	e.mat.set_shader_parameter("fx_pivot",e.position)
	e.mat.set_shader_parameter("fx_focus_a",a)
	e.mat.set_shader_parameter("fx_focus_b",b)
	e.mat.set_shader_parameter("fx_moon",mood)
	e.mat.set_shader_parameter("fx_near",close)
	e.mat.set_shader_parameter("fx_cast",cast)
	return close

func sync(g):
	if g.enemies.is_empty():return
	var enemy=g.enemies[-1]
	var s=g.aria.view_time(g)
	var allowed=g.hp>.0 and not (g.editing or g.score.cue!="" or g.finished)
	var playing=allowed
	var ocean=g.sea.night() if allowed else .0
	var moon=envelope(s,2.147,2.56,5.074,5.861) if playing and on else .0
	var fighting=playing and enemy.alive and enemy.visible and absf(g.x-enemy.position.x)<9.6
	var warning=enemy.state in ["wind","chant","dive","sweep","fall"] or g.waves.any(func(flight):return flight[3]==1)
	var held=(g.act=="bloom" and g.elapsed<Notes.FINISH) or (g.act=="canticle" and ocean>.0)
	var restore=smoothstep(Notes.FINISH,Notes.FINISH+.32,s) if warning else smoothstep(4.84,5.31,s)
	var mood=maxf(moon*(1.-restore),ocean*.63)
	var protect=.0
	for unit in g.enemies:protect=maxf(protect,light_choir(g,unit,playing,mood,held))
	var keep=maxf(maxf(maxf(.766*protect,.93*moon),.051 if fighting else .0),ocean*.84)
	# Restore the live pose when the bob crosses the player. The short arc
	# stays on layer 92, above both the bell and the protected silhouette.
	var reveal=.0
	if playing and not held and enemy.alive and enemy.state=="chant" and enemy.mode==5 and g.bells.reflected<.0:
		var center_y=(g.girl.global_position.y if g.girl is Node3D else .0)+.83
		var bell_x=absf(g.x-g.bells.jewel.x)
		var bell_y=absf(center_y-g.bells.jewel.y)
		reveal=(1.-smoothstep(.91,1.46,bell_x))*(1.-smoothstep(1.29,1.92,bell_y))
		reveal*=smoothstep(.063,.49,enemy.timer)*(1.-smoothstep(2.761,3.165,enemy.timer))
		keep=maxf(keep,smoothstep(.0,.57,reveal))
	hero_rim.visible=playing and keep>.001 and g.mask_ok and g.girl.dissolve<.996
	if hero_rim.visible:
		var rim=hero_rim.material_override
		rim.set_shader_parameter("fc_uv",g.pose_uv)
		rim.set_shader_parameter("ink_strength",keep*(1.-g.girl.dissolve))
		rim.set_shader_parameter("fc_restore",reveal)
		hero_rim.position=g.hall.camera.global_position-g.hall.camera.global_basis.z*2.
	veil_mesh.visible=moon>.0001 or ocean>.0001
	if veil_mesh.visible:
		var cam=g.hall.camera
		veil_mesh.position=cam.global_position-cam.global_basis.z*2.
		var aim=g.sea.aim if ocean>.0 else g.aria.mark
		veil_mesh.material_override.render_priority=-7 if ocean>.0 else 54
		veil_mesh.material_override.set_shader_parameter("sea_strength",ocean)
		var dist=maxf(2.,(cam.global_position-aim).dot(cam.global_basis.z)+(1.21 if ocean>.0 else 2.44))
		veil_mesh.material_override.set_shader_parameter("depth",dist)
		veil_mesh.material_override.set_shader_parameter("shade",moon)
	if on:
		var body=.989*(1.-g.girl.dissolve) if g.mask_ok else .0
		for i in passes.size():
			var mat=passes[i][2]
			mat.set_shader_parameter("fc_uv",g.pose_uv)
			mat.set_shader_parameter("fc_protect",body*(.21 if passes[i][3]==77 else .849 if passes[i][3]==75 else .975))
			var alpha={64:.88,67:.916,71:.959,75:.889,77:.994}[passes[i][3]]
			if warning and not held and playing:alpha*=1.-.54*smoothstep(4.81,5.28,s)
			mat.set_shader_parameter("fc_opacity_scale",alpha)
	start()
	if g.chapter and playing and enemy.born>.0 and enemy.alive and enemy.visible and not held:
		telegraph(g,enemy)
	end()

func signal_power(e):
	if e.state=="wind":return smoothstep(.05,.74,e.cadence())
	if e.state=="recover":return 1.-smoothstep(.0,.243,e.timer)
	if e.state=="chant":return smoothstep(.0,.51,e.timer)*(1.-smoothstep(2.74 if e.mode==5 else 3.27,3.18 if e.mode==5 else 3.816,e.timer))
	if e.state in ["sweep","fall","dive"]:return 1.
	return .0

func edge(a,b,r,hue,power):
	if power<=.001 or a.distance_squared_to(b)<.000001:return
	thread(a,b,r*1.77,BACKING,power*.87,1.,1.)
	thread(a,b,r,hue,power,1.,1.)
func arrow(p,axis,size,hue,alpha):
	var along=axis.normalized()
	var across=Vector3(-along.y,along.x,.0)
	for side in [-1.,1.]:
		var q=p-along*size+across*side*size*.59
		edge(q,p,size*.154,hue,alpha)
func pin(center,r,enter,k):
	if k<.01:return
	# Ends stay fixed to the hit interval. The two short bars meet in time.
	var base_pt=center+Vector3.UP*.041
	var heat=smoothstep(.19,.99,enter)
	var hue=RED.lerp(HOT,.67*heat)
	edge(base_pt-Vector3.RIGHT*r,base_pt+Vector3.RIGHT*r,.035,RED,.77*k)
	for side in [-1.,1.]:
		var dx=Vector3.RIGHT*side
		var p=base_pt+dx*r
		var h=p+Vector3.UP*.205
		edge(p,h,.037,hue,k)
		edge(h,h-dx*.079+Vector3.UP*.073,.026,hue,k)
		var moving=base_pt+dx*r*(1.-enter)+Vector3.UP*.034
		if enter>.005:edge(p+Vector3.UP*.034,moving,.023,HOT,.97*k)
		gem(moving,.044,.075,PEARL,k)
	var tick=base_pt+Vector3.UP*(.295+.524*(1.-enter))
	arrow(tick,Vector3.DOWN,.135+.034*heat,hue,k)
	glow(base_pt,r*.971,.115,RED,.26*k)
func telegraph(g,e):
	if not g.chapter:return
	if e.mode==e.PLUNGE or e.mode>=8:return
	if e.mode==e.THROW:
		var focus=Vector3(e.dive.mark,.047,.232)
		# Warm outward chevrons mark the travelling fronts separately from
		# the downward mark where the blade will land.
		var approach=e.cadence()*.37 if e.state=="wind" else .37+.63*clampf(e.attack_phase()/e.dive.PIERCING,.0,1.)
		var warning=smoothstep(.19,.44,approach)*(1.-smoothstep(.86,1.,approach))
		if e.state in ["wind","cleave"] and warning>.001:
			for side in [-1.,1.]:
				var axis=Vector3.RIGHT*side
				var foot=focus+Vector3.UP*.105
				for j in 3:
					var dist=lerpf(e.dive.RADIUS+.466,e.dive.WAKE_EDGE,j*.5)
					arrow(foot+axis*dist,axis,.169,HOT,warning*(.65+.29*cos(approach*17.-j*2.)))
		if e.state=="wind":
			pin(focus,e.dive.RADIUS,e.cadence()*.37,smoothstep(.0,.47,e.cadence()))
		elif e.state=="cleave":
			var u=e.attack_phase()
			pin(focus,e.dive.RADIUS,.37+.63*smoothstep(.0,e.dive.PIERCING,u),1.-smoothstep(.386,.44,u))
		return
	if e.state=="wind":
		var x0=e.position.x
		var hr=e.cadence()
		var hot=smoothstep(.0,.352,hr)
		var reach=e.target+e.dir*[3.5,3.68,3.28,3.36,3.62][e.mode]
		if e.mode in [1,4]:
			pin(Vector3(reach,.039,.21),2.76 if e.phase==2 else 2.14,hr,hot)
		else:
			var lo=Vector3(x0,.037,.214)
			var hi=Vector3(reach,.037,.214)
			edge(lo,hi,.029,RED,.62*hot)
			var rising=lo.lerp(hi,smoothstep(.0,1.,hr))
			edge(lo,rising,.027,HOT,.93*hot)
			arrow(rising,Vector3.RIGHT*e.dir,.246,HOT,.89*hot)
			if e.mode==3:edge(lo,lo-Vector3.RIGHT*e.dir*2.78,.023,RED,.43*hot)
	return
