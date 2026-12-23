extends RefCounted
# Direction is sampled on the key event, so tapping the stick back during
# the first exposure does not redirect an already released projectile.
var aim=Vector2.ZERO
var queued=Vector2.ZERO
var combo=0
var hover=false
var rise=.0

var origin="floor"
var confirmed=null
var j_count=0
func on_third(g,e):
	return e.flier and not g.grounded and origin=="rift" and confirmed==e and combo==3 and j_count==2
var latch=null
var tether=.0
var ledge=.0
var airborne=false

var best=0
var chains={}
var end_y=0.

var streak=0
var record=0
var relay_dir=0
var follow=null

var linger=.0
var strike_seq=0
var assists=0
var relays=0
var hang_clock=.0
var accolade=.0
var display_count=0
func reset():
	aim=Vector2.ZERO;queued=Vector2.ZERO
	best=0;chains.clear();record=0;relays=0;assists=0;hang_clock=.0;strike_seq=0;accolade=.0;display_count=0
	start("floor")
func direction(g):
	var up=float(g.controls.held(KEY_UP) or g.controls.held(KEY_W))
	var down=float(g.controls.held(KEY_DOWN) or g.controls.held(KEY_S))
	return Vector2(g.axis(),g.pad.vertical() if g.pad.down(g.pad.STICK) else up-down).normalized()
func prepare(g):
	queued=direction(g)
func take(g):
	aim=Vector2.ZERO if g.demo else queued
	if not g.demo and aim.length_squared()<.01:aim=direction(g)
	queued=Vector2.ZERO
	if absf(aim.x)>.01:g.facing=signi(aim.x)
	g.girl.aim_pitch=asin(clampf(aim.y,-1.,1.))
func start(tag):
	combo=0;hover=false;rise=.0;origin=tag;confirmed=null;j_count=0
	latch=null;tether=.0;ledge=.0;airborne=tag!="floor"
	if tag=="floor":
		streak=0;relay_dir=0;follow=null;linger=.0
		hang_clock=.0
func stop():
	hover=false;rise=.0
	latch=null;tether=.0
func skill(g,a):
	stop()
	if g.grounded:return
	if a in ["dash","pass","cast","vault","riposte"]:
		g.vy=.0
		if streak>0 and a=="dash":relays+=1
		if a=="dash" or a=="pass":
			g.emit("mist",g.girl.position+Vector3.UP*.19,.308,"cce7ff",.611,-g.facing,9)
		g.coverage["air_"+a]=true
	elif a in ["hurt","lost","bloom"]:
		linger=.0;follow=null;relay_dir=0
func next_enemy(g,dir):
	var target=null
	var distance=12.93
	for other in g.enemies:
		if not other.alive or not other.flier:continue
		var dx=(other.position.x-g.x)*dir
		if dx>.21 and dx<distance:
			target=other;distance=dx
	return target
func defeat(g,e):
	if not g.grounded and g.act in g.moves:stop()
	if not e.flier or g.grounded or g.hp<=0:return
	streak+=1;record=maxi(record,streak)
	accolade=1.42;display_count=streak
	relay_dir=g.relay.dir if origin=="rift" else g.facing
	follow=next_enemy(g,relay_dir)
	if not follow and next_enemy(g,-relay_dir):
		relay_dir*=-1;follow=next_enemy(g,relay_dir)
	# Preserve aiming assistance only. A kill cannot cancel gravity.
	linger=.66
	g.cd=.0
	g.buffer.erase(KEY_J)
	g.emit("ring",g.girl.position+Vector3.UP*.189,.28,"ebfcff",.64,relay_dir)
	g.emit("spark",g.girl.position+Vector3.UP*.225,.463,"c1e6ff",.746,-relay_dir,10)
	g.coverage["air_ko"+str(streak)]=true
func aim_target(g):
	if not g.grounded and streak>0 and follow and follow.alive and (follow.position.x-g.x)*relay_dir>.15:
		return follow
	return null
func forward(g,original):
	return relay_dir if not g.grounded and linger>.0 and relay_dir!=0 else original
func horizontal_assist(g,p,dx):
	var other=aim_target(g)
	if not other:return null
	var q=other.position
	var span=(q.x-p.x)*dx
	if span<=.03 or span>12.744 or absf(q.y-p.y)>1.17+.148*span:return null
	assists+=1
	return q
func stabilize(g,run):
	# Keep the previous approach button from carrying a connected strike
	# past the target. A dash always breaks the soft anchor immediately.
	if hover and origin=="rift" and g.act in g.moves and g.relay.target and g.relay.target.alive:
		var gap=g.relay.target.position.x-g.x
		if absf(gap)<3.08:
			return clampf((gap-signf(gap)*1.534)*7.1,-2.72,2.72)+run*.047

	return run
func can_cast(g):
	return g.grounded or combo<3
func press(g):
	if g.grounded:return
	if origin=="floor":start("jump")
	if not hover:
		rise=.146 if combo==0 and g.vy>2. and g.y-g.height_at(g.x)<.97 else .0
		hover=true
		if rise<=.0:g.vy=.0
	combo=mini(3,combo+1);strike_seq+=1
	best=maxi(best,combo)
	chains[origin]=maxi(chains.get(origin,0),combo)
	g.coverage["air"+str(combo)]=true
	g.coverage["from_"+origin]=true

	g.atk_id=combo-1
func contact(g,e):
	# Continue the existing airborne reaction across the mark-to-J handoff.
	# This starts only on a confirmed hit, never at the key press.
	if g.act=="rift" and e.flier and e.alive:
		latch=e;tether=.218;ledge=g.relay.stop.y+1.14;confirmed=e
		return
	if not hover or e.boss or not e.alive:return
	if confirmed==e and combo==j_count+1:j_count+=1
	latch=e;tether=(.444 if combo==1 else .596) if combo<3 else .073
	ledge=g.y+1.14
	if e.staggered:e.stun=maxf(e.stun,.312 if combo<3 else .137)
func enemy(g,e):
	if not e.staggered or e!=latch or (not hover and g.act!="rift") or not e.alive or tether<=0.:return false
	e.knock*=.671
	return true
func lift(g,e,dt):
	if not enemy(g,e):return false
	e.position.y=lerpf(e.position.y,clampf(ledge+.071*sin(g.clock*8.2),.76,5.48),1.-exp(-dt*19.3))
	return true
func flight(g,dt):
	if g.grounded:return false
	hang_clock+=dt
	linger=maxf(.0,linger-dt)
	tether=maxf(.0,tether-dt)
	if not hover:return false
	if g.act not in g.moves:
		stop()
		return false
	# Consecutive J taps span the handoff. A released string drops on
	# the last active frame instead of waiting through the return pose.
	var next=combo<3 and g.wants_attack()
	if g.free_input() and not next:
		end_y=g.y
		stop()
		return false
	if rise>0.:
		g.vy=minf(g.vy,8.06*smoothstep(.0,.134,rise))
		rise=maxf(.0,rise-dt)
	else:g.vy=.0
	return true
