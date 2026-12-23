extends RefCounted
# Impact ownership is independent from the normal 0.31 s hurt clip.
# No dodge is spent until the feet reach the floor.
const PUSH=1
const LIFT=2
const FALLEN=3
const PUSH_TIME=.493
const UP=9.28
const GRAVITY=23.97
const RISE_TIME=.738
var state=0
var age=.0
var air_time=.0
var side=1.
var landings=0
var rolls=0
var buffered=.0

func reset(g):
	state=0;age=.0;buffered=.0
	g.girl.dance.staged.displaced=0
	g.girl.dance.staged.displace_phase=.0
func begin(g,kind,turn):
	state=kind
	age=.0
	side=signf(turn) if turn!=.0 else -g.facing
	g.facing=-int(side)
	g.air_link.start("floor")
	g.vx=side*(11.63 if kind==PUSH else 5.56)
	g.vy=UP if kind==LIFT else minf(.0,g.vy)
	g.buffer.clear()
	g.riposte.cancel()
	g.grace=.0
	g.link=.0
	g.foot_reset()
	if kind==LIFT:
		g.grounded=false
		var h=maxf(.0,g.y-maxf(.0,g.height_at(g.x)))
		air_time=(UP+sqrt(UP*UP+2.*GRAVITY*h))/GRAVITY
		g.inv=maxf(g.inv,air_time+.362)
	g.girl.dance.staged.displaced=kind
	g.girl.dance.staged.displace_phase=.0
func roll(g):
	var move=signi(int(g.axis()))
	g.buffer.erase(KEY_SHIFT)
	g.cd=.0;g.vx=.0;g.vy=.0
	g.facing=move if move else int(side)
	# At the very end of the terrace, a neutral recovery always rolls back inbounds.
	if not move and (g.x>g.WALK_RIGHT-.89 and side>0 or g.x<g.walk_limit()+.89 and side<0):g.facing=-int(side)
	g.hall.ripple(g.x)
	g.emit("drop",g.girl.position,.318,"ddffec",1.23,-g.facing,7)
	rolls+=1
	reset(g)
	g.action("dash")

func tick(g,dt):
	if not state:return false
	if g.act!="hurt" or g.hp<=0:
		reset(g)
		return false
	if g.buffer.has(KEY_SHIFT) and state!=LIFT:
		roll(g)
		return false
	age+=dt
	g.elapsed=age
	var old_x=g.x
	g.x=clampf(g.x+g.vx*dt,g.walk_limit(),g.WALK_RIGHT)
	var ground=g.height_at(g.x)
	g.vx=move_toward(g.vx,.0,(22.82 if state==PUSH else 27.54 if state==FALLEN else 3.92)*dt)
	if state!=FALLEN:
		g.y+=g.vy*dt-.5*GRAVITY*dt*dt
		g.vy-=GRAVITY*dt
		g.grounded=false
		if ground>=.0 and g.y<=ground and g.vy<=.0:
			g.grounded=true;g.y=ground;g.vy=.0;g.jumps=0
			if state==LIFT:
				landings+=1
				g.hall.ripple(g.x)
				g.sound("settle",-3.,.77,"settle")
				g.emit("drop",Vector3(g.x,ground,.0),.448,"b8ebed",1.371,side,14)
				g.shake=maxf(g.shake,.059)
				if g.buffer.has(KEY_SHIFT):
					g.girl.position=Vector3(g.x,g.y,0.)
					roll(g)
					return false
				g.vx=side*2.12
				g.landing=45.
				age=.0;state=FALLEN
		if g.y< -1.12:
			g.x=maxf(g.walk_limit(),g.checkpoint);g.y=maxf(.0,g.height_at(g.x));g.vx=.0;g.vy=.0;g.grounded=true
			g.inv=maxf(g.inv,.573);state=FALLEN;age=.0
	var span=air_time if state==LIFT else PUSH_TIME if state==PUSH else RISE_TIME
	for k in g.buffer.keys():
		g.buffer[k]-=dt
		if g.buffer[k]<=.0:g.buffer.erase(k)
	var u=clampf(age/span,.0,1.)
	g.girl.position=Vector3(g.x,g.y,.0)
	g.girl.flash=move_toward(g.girl.flash,.0,dt*5.)
	g.girl.dance.staged.displaced=state
	g.girl.dance.staged.displace_phase=u
	g.girl.recovery_stride=false
	g.girl.pose(dt,g.x-old_x,g.facing,"hurt",u,.0 if g.grounded else 1.,g.vy,g.landing,.0,g.inspect,g.slow_walk)
	if state!=LIFT and age>=span:
		g.act="";g.elapsed=.0;g.vx=.0;g.foot_reset()
		reset(g)
	return true
