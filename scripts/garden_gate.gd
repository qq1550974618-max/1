extends Node
# A cleared side-scrolling exit, always on the last walkable slab.
# There is no world-space prop or interaction. Backtracking is still free.
const EDGE=66.53
const CROSS=.185
const ARRIVAL=.286
var active=false
var arrived_on_foot=false
var fade_in=.0
var crossing=-1.
var last_x=.0
const F=preload("res://scripts/forge.gd")
var guide
var thread
var lit=.0

func _ready():
	var quad=QuadMesh.new()
	quad.size=Vector2(3.94,2.18)
	thread=F.shader(preload("res://shaders/waylight.gdshader"))
	thread.render_priority=7
	guide=F.put(self,quad,thread)
	guide.name="DepartingLight"
	guide.layers=2
	guide.visible=false

func light_exit(g,dt):
	if g.chapter or not g.cleared or g.score.locked() or g.finished or g.hp<=.0:
		guide.visible=false
		return
	var cam=g.hall.camera.global_position
	lit=minf(1.,lit+dt*3.65)
	guide.visible=true
	# Lead from the current screen edge, then settle over the last slab.
	var x=minf(EDGE+.126,cam.x+.424*cam.z)
	guide.global_position=Vector3(x,1.016,-.127)
	thread.set_shader_parameter("seconds",g.clock)
	thread.set_shader_parameter("shown",smoothstep(.0,1.,lit)*(1.-smoothstep(.0,CROSS,crossing)))

func reset(g):
	lit=.0
	if guide:guide.visible=false
	active=false;arrived_on_foot=false;last_x=g.x
	crossing=-1.;fade_in=.0
	if g.post:g.post.set_shader_parameter("crossfade",.0)

func update_gate(g,dt):
	if fade_in>.0:
		fade_in=maxf(.0,fade_in-dt)
		g.post.set_shader_parameter("crossfade",smoothstep(.0,ARRIVAL,fade_in))
	if g.chapter!=0 or not g.cleared:return
	if not active:
		active=true;last_x=g.x
	var advancing=g.x>last_x+.00001 or (g.axis()>.0 and g.x>=g.WALK_RIGHT-.01)
	last_x=g.x
	if crossing<.0:
		if not advancing or g.x<EDGE or g.finished or g.score.locked() or g.hp<=0 or g.act=="lost":return
		# Walking on a held input must not clear a visible victory card.
		if not g.photo and not g.records.result.is_empty() and not g.records.dismissed:return
		crossing=.0
		g.buffer.clear()
	crossing+=dt
	g.post.set_shader_parameter("crossfade",smoothstep(.0,CROSS,crossing))
	if crossing<CROSS:return
	var walk=g.slow_walk
	var speed=maxf(.0,g.vx) if g.axis()>.0 else .0
	g.travel(1)
	arrived_on_foot=true
	g.start_hint=.0
	g.slow_walk=walk
	g.facing=1
	g.vx=minf(speed,g.Lise.PACE if walk else g.Lise.SPEED)
	fade_in=ARRIVAL
	g.post.set_shader_parameter("crossfade",1.)
