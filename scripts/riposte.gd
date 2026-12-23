extends RefCounted

# Source keys stay in the artist's original time. Only the lift and the
# optional follow-through are retimed, independently of travel and hit stop.
const LIFT_RATE=1.30
const RETURN_RATE=.50
const LIFT_END=.315
const RELAX=.603
const BEGIN=LIFT_END/LIFT_RATE
const SAVED=LIFT_END-BEGIN
const TRAVEL_END=.527-SAVED
const STRIKE=.546-SAVED
const RELEASE=RELAX-SAVED
const LENGTH=RELEASE+(1.42-RELAX)/RETURN_RATE

static func strike_clock(t):
	return t*LIFT_RATE if t<BEGIN else t+SAVED
static func clip_time(t):
	return strike_clock(t) if t<=RELEASE else RELAX+(t-RELEASE)*RETURN_RATE
const REACH=4.29
const CD=2.4
const WINDOW=1.
const STUN=2.
const HIT_STOP=.083
const COUNTER_STOP=.180
const HIT_SLOW=.195
const COUNTER_SLOW=.666
var landed=false
var focus_age=9.
var dilation=.0
var floor_speed=1.
const MOVES=[0,2,3]
var cooldown=.0
var intent=0
var side=1
var origin=.0
var reach=.0
var success=false
var count=0
var age=5.
var seen=null
var serial=-1
var pressed=false
var palm=Vector3.ZERO
var socket=Vector3.ZERO
var center=Vector3.ZERO
var wind_origin=.0
var thrust_dir=1
var riposte_time=4.
var high=false
var attempted=false
var ribbon_age=9.
var source=Vector3.ZERO
var head=Vector3.ZERO
var flare=Vector3.ZERO
var impact_age=9.

func reset():
	landed=false;focus_age=9.;dilation=.0;floor_speed=1.
	ribbon_age=9.;impact_age=9.;cooldown=.0;intent=0;success=false;count=0;age=5.;riposte_time=4.
	cancel()
func cancel():
	seen=null;pressed=false;serial=-1
func can_press(g,e,s):
	if not e.alive or not g.prelude.ready(e) or not e.can_counter():return false
	var gap=(e.position.x-g.x)*s
	return gap>.0 and gap<=REACH+1.03 and s*e.dir<.0 and absf(e.position.y-g.y-1.43)<(1.64 if e.mode==2 else 1.26)
func request(g,move):
	cancel()
	pressed=true
	intent=move
	thrust_dir=intent if intent else g.facing
	var e=g.enemies[-1]
	if can_press(g,e,thrust_dir) and g.act not in ["lost","hurt"]:
		seen=e;serial=e.turn;wind_origin=g.x
func reserve(g,e):
	if seen!=e:return false
	if not is_instance_valid(seen) or e.turn!=serial or not e.can_counter() or g.hp<=0 or not g.prelude.ready(e) or (g.act!="riposte" and not g.buffer.has(KEY_I)):
		cancel();return false
	if (e.position.x-wind_origin)*thrust_dir<=.0 or (e.position.x-wind_origin)*thrust_dir>REACH+1.06 or thrust_dir*e.dir>=.0 or absf(e.position.y-g.y-1.43)>(1.66 if e.mode==2 else 1.38):
		cancel();return false
	if g.act=="riposte" and (g.facing!=thrust_dir or g.elapsed>.591-SAVED):
		cancel();return false
	return true
func begin(g):
	if not pressed:request(g,g.facing)
	cooldown=CD
	side=g.facing;intent=0;success=false;attempted=false;landed=false
	ribbon_age=.0;impact_age=9.;source=Vector3(g.x,g.y,.0);head=source
	origin=g.x;high=not g.grounded;reach=REACH
	g.link=.0;g.vx=.0;g.vy=.0;g.link_dash=false
	if thrust_dir!=side:cancel()
	var e=g.enemies[-1]
	var dx=(e.position.x-origin)*side
	if e.alive and g.prelude.ready(e) and dx>.0 and (seen==e or absf(e.position.y-g.y-1.31)<1.48):
		# A raised strike can still be reserved above the regular approach limit.
		# Keep the same hand-to-chest distance until the incoming weapon descends.
		reach=clampf(dx-.87,.0,REACH)
	# Reserve the boss socket on a counter. Otherwise stop where the
	# lifting palm can meet the nearest opponent at this height.
	if seen==null:
		for unit in g.enemies:
			if unit.boss or not unit.alive or not unit.visible:continue
			var ahead=(unit.position.x-origin)*side
			if ahead<=.0 or ahead>reach+.89:continue
			if absf(unit.position.y-g.y-1.30)>.91:continue
			reach=clampf(ahead-.864,.0,reach)
	g.girl.dance.staged.counter_reach=reach
func travel(g,t,dt):
	if t-dt>=TRAVEL_END:return .0
	if t>=BEGIN and t-dt<BEGIN:
		g.sound("needle",-7.5,1.,"start")
		if not high:
			g.hall.ripple(origin)
			g.emit("drop",Vector3(origin-.19*side,g.y+.03,.06),.282,"c4edfc",.73,-side,10)
	var travel=g.girl.dance.staged.sheet.curve(strike_clock(t),[[.0,.0],[LIFT_END,.0],[.367,.0964],[.409,.294],[.457,.619],[.496,.873],[.527,1.]])[0]
	return origin+side*reach*travel-g.x
func sweep(g):
	ribbon_age=strike_clock(g.elapsed)
	var hp=g.girl.grip
	if g.elapsed<STRIKE:head=hp
	if g.elapsed<STRIKE or attempted:return
	head=hp
	flare=hp+Vector3(side*.299,.13,.1);impact_age=.0
	g.trail.motes.burst(flare,1,Vector3(side,.91,.0),14,.752,.581,.036)
	if not high:g.hall.ripple(g.x+.326*side)
	attempted=true
	palm=g.girl.grip
	for e in g.enemies:
		if not e.alive or not g.prelude.ready(e) or e in g.struck:continue
		var span=(e.position.x-origin)*side
		if span<=.0 or span>REACH+1.06:continue
		var target=e.position+Vector3(-side*(.28 if e.boss else .07),-.11,.0)
		if e.boss and e.mode in [2,3]:
			var arm=e.focus(0)
			if arm.distance_to(palm)>e.focus(1).distance_to(palm):arm=e.focus(1)
			target.x=clampf(arm.x,e.position.x-.73,e.position.x+.73)
			target.y=clampf(arm.y,e.position.y-.54,e.position.y-(.35 if e.mode==2 else .13))
			if e.mode==2:target.x=lerpf(target.x,e.position.x-side*.38,.55)
		# Compare the actual palm to the attack socket in the combat plane.
		# Large targets use a swept forearm volume, not all ground passed through.
		var d=Vector2((target.x-palm.x)*side,target.y-palm.y)
		if d.x<(-1.16 if e.boss else -.52) or d.x>(.92 if e.boss else .68) or absf(d.y)>(1.14 if e.boss else 1.055 if e.flier else .84):continue
		var perfect=e==seen and reserve(g,e)
		var contact=palm.lerp(target,.17);contact.z=.30
		g.struck.append(e);g.spent=true
		if perfect:
			socket=target;socket.z=.18
		g.strike(e,9 if perfect else 3,side*(3.45 if perfect else 1.33),perfect,contact,4,false,"counter" if perfect else "riposte")
		if not perfect and not landed and not g.score.locked():confirm(g,contact,false)
	cancel()

# Start the response at the accepted collision, before a fatal strike can
# request a new phase. Its clock survives hit stop and recovery cancels.
const RESPONSE=.50
func responding():
	return success and riposte_time<RESPONSE

func accept(g,e,at):
	success=true;count+=1;age=.0;riposte_time=.0
	g.coverage["riposte_ok"]=true
	g.inv=maxf(g.inv,.30)
	g.elapsed=STRIKE
	confirm(g,at,true)
	g.hall.gust=Vector4(at.x,at.y,1.63,side)
	g.hall.ripple(e.position.x)
	g.trail.motes.burst(at,4,Vector3(side,.79,.0),19,.91,.76,.046)

# Use the first real collision, including a non-countering palm strike.
# An accepted counter supersedes any simultaneous hit on a smaller target.
func confirm(g,at,perfect):
	landed=true
	focus_age=.0
	center=at
	dilation=COUNTER_SLOW if perfect else HIT_SLOW
	floor_speed=.105 if perfect else .436
	g.stop=maxf(g.stop,COUNTER_STOP if perfect else HIT_STOP)
	g.center=g.ui.project(at)/Vector2(1920,1080)
	g.burst=maxf(g.burst,.78 if perfect else .382)
	g.pulse.position=at+Vector3.BACK*.34
	g.pulse.light_color=Color("ffddb4" if perfect else "b2edff")
	g.pulse.light_energy=4.78 if perfect else 2.51
	g.hall.bounce=Vector3(at.x,at.y,1.36 if perfect else .68)
	if perfect:
		g.shake=maxf(g.shake,.052)
		g.flash=maxf(g.flash,.134)
		g.emit("shard",at,.43,"ffdfa4",1.18,side,9)
		g.emit("spark",at,.297,"e7fcff",.877,-side,12)
	else:
		g.shake=maxf(g.shake,.031)
		g.blows.duck=maxf(g.blows.duck,2.4)

func scale_time():
	if focus_age>=dilation:return 1.
	var u=focus_age/dilation
	return lerpf(floor_speed,1.,smoothstep(.251 if success else .172,1.,u))

func frame(g,dt):
	if g.paused or g.editing:return
	riposte_time+=minf(.062,dt)
	# Advance on unscaled time after the frozen contact. Pauses and hit
	# stop do not consume the slow-motion tail or the player's input buffer.
	if (g.score.locked() and not responding()) or g.act in ["bloom","hurt","lost"]:focus_age=9.
	elif g.stop<=.0:focus_age+=dt
	if g.act!="riposte":ribbon_age+=dt
	impact_age+=dt
func camera(g,cam):
	if g.editing or g.act in ["bloom","canticle"] or g.score.cue!="":return
	if landed and not success and focus_age<.324:
		var age2=impact_age
		var press=smoothstep(.0,.049,age2)*(1.-smoothstep(.085,.393,age2))
		cam.position.x=lerpf(cam.position.x,center.x,.157*press)
		cam.position.z*=1.-.066*press
	if not success or riposte_time>.88:return
	var t=riposte_time
	var lock=smoothstep(.0,.060,t)*(1.-smoothstep(.21,.88,t))
	cam.position.x=lerpf(cam.position.x,center.x,.44*lock)
	cam.position.z*=1.-.146*lock
	cam.position.y-=.162*lock
	# A sharp movement opposite the blade, then a shorter rebound on release.
	# Real time, so the camera still moves while the actors are frozen.
	var kick=sin(77.*t)*exp(-14.*t)
	var recoil=maxf(.0,t-COUNTER_STOP)
	var back=sin(54.*recoil)*exp(-14.*recoil)
	cam.position+=Vector3(-side*.254,.112,.172)*kick+Vector3(side*.163,-.048,.108)*back
