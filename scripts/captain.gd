extends "res://scripts/choir.gd"

const Sculpt=preload("res://scripts/oar_sculpt.gd")
const Motor=preload("res://scripts/oar_pose.gd")
const Spray=preload("res://scripts/whitecaps.gd")
const TidePaint=preload("res://shaders/undertow.gdshader")
var oath=preload("res://scripts/blacksteel.gd").new()
const STATURE=.90
# Distances in rig space. Keep the far foot back in depth even at a dead stop.
const LEAD_REST=.559
const TRAIL_REST=.406
const LEAD_DEPTH=-.232
const TRAIL_DEPTH=.208
const MARCH_SPEED=2.23
const HUNT_SPEED=3.72
var pursuing=false
const HEIGHT=1.691*STATURE
const VITAL=[117.,122.1]
const PLUNGE=5
# The quake scales from this base once. Sunder uses 40% of LIFE independently.
const IMPACT_DAMAGE=1.2*1.20*1.10
const THROW=6
const REPRISE=15
const TURN_SPEED=.70
var chains=0
var rushes=0
# Source of the running cut, separate from the selected move and its saved rates.
var momentum=-1
var bridge_cost=1.
var approach_gap=.0
var timed_chain=false
var link_strength=.5
var boot_anchor=[.0,.0]
var rite=preload("res://scripts/ember_oath.gd").new()
var dive=preload("res://scripts/returning_blade.gd").new()
const PIN_X=1.783
const SEQUENCE=[[6,8,5,9,15,0,2,4,8,9,5,8],[10,11,14,12,13,8,5,14,10,15,13,9,11,12,6,4,2,0,8]]
var take=preload("res://scripts/knight_take.gd").new()
var tremor=preload("res://scripts/stonewake.gd").new()
# Keep retired preset slots vacant so user timing stays mapped.
const ACTS=["断阵横斩","","逆焰挑斩","","踏火冲锋","震庭","落锋回斩","","破阵连斩","挑空裂地","拖剑奔袭","二连突进","逆刃追斩","掷剑追坠","断界斩","蓄势追刺"]
# Only the travel/recoil is trimmed. A full opening, a loaded stop,
# then a short release. Counterable preparations retain their full second.
const STRETCH=[.416,.528,.431,.962,.558]
const WIND=[.612,.679,1.,1.,.474]
const RECOVER=[.408,.595,.491,.549,.323]
const HURT=[1,0,2,1,1]
const FIRST=[.318,.554,.198,.151,.699]
const LAST=[.626,.862,.677,.898,.948]
const POUR=[.504,.778,.331,.838,.841]
var rig={}
var motor=Motor.new()
var paddle
var pelvis
var spray
var action_time=.5
var origin=.0
var previous=Vector3.ZERO
var prev_grip=Vector3.ZERO
var recent=Vector3.ZERO
var main_timer=.0
var recoil_age=9.
var splash=false
var next_crack=false
var combos=0
var launched=0
var pushed=0
var cuts=0
var last_mode=-1
var slip=false
var actual_turns=0
var released=false
var steel=.0
var radiated_heat=.0

func setup(x,id,large):
	base_x=x;stage=id;boss=large;flier=false;maximum=VITAL[0];hp=maximum
	name="Veyran"
	position=Vector3(x,HEIGHT,-.682)
	set_resolve(16)
	take.setup()
	mat=F.shader(TidePaint,{"oath_armour":true})
	root=F.joint(self,Vector3(0.,-HEIGHT,.0))
	root.scale=Vector3.ONE*STATURE
	pelvis=F.joint(root)
	body=F.joint(root)
	mask=F.joint(root)
	gem=F.joint(body,Vector3(0.,.715,.297))
	lamp=F.lamp(gem,Vector3.FORWARD*.09,Color("ff7340"),.0,2.4)
	rig=Sculpt.new(mat).dress(root,pelvis,body,mask)
	paddle=rig.Eidolon
	motor.setup(self,rig)
	oath.setup(self)
	spray=Spray.new()
	add_child(spray)
	spray.top_level=true
	spray.global_transform=Transform3D.IDENTITY
	spray.setup()
	add_child(tremor);tremor.setup()
	animate(.0,.016)

func focus(i=0):
	return motor.hand[clampi(i,0,1)].global_position
func tip():return paddle.to_global(Vector3(.0,3.29,.0))
# Monotone travel with a slow shoulder on either side of the strike.
# Feet, hips, lit surface, sweep and hit test all use the same coordinate.
func drive(s,center,span,k):
	var v=(s-center)/span
	if absf(v)>=1.:return s
	var u=1.-v*v
	return s+k*(s-center)*u*u
func motion_at(s):
	match mode:
		0:return drive(s,.454,.426,.367)
		2:return drive(s,.473,.426,.439)
		4:return drive(s,.533,.46,.437)
	return s
func attack_phase():return motion_at(clampf(timer/action_time,.0,1.))
func cue_time(progress):
	if mode==PLUNGE:return progress*action_time
	var a=.0;var b=1.
	for j in 14:
		var t=(a+b)*.5
		if motion_at(t)<progress:a=t
		else:b=t
	return (a+b)*.5*action_time

func advice(g):
	if mode>=8 and state in ["wind","cleave"]:return oath.advice(self)
	if g.girl.dance.staged.displaced>0:
		return "Shift  /  空格   ·   落地受身" if g.girl.dance.staged.displaced!=1 else "Shift  /  空格   ·   解除击退"
	if mode==THROW and state in ["wind","cleave"]:
		return "落锋回斩   ·   跳过冲击波，落地闪过回旋"
	if mode==PLUNGE and state in ["wind","cleave"]:
		return "地面爆裂    ·    正面 I 反制  /  K 两次跳起" if can_counter() and g.riposte.cooldown<=.0 else "避开地面    ·    K 两次跳起"
	if state=="wind" and can_counter() and g.riposte.cooldown<=.0:return "迎向发光手臂   ·   I  潜身挑击"
	if state in ["cleave","wind"]:return ACTS[mode]+"    ·    "+{0:"穿过剑锋",2:"错身躲开上挑",4:"闪过肩撞    ·    留意接剑"}.get(mode,"")
	return "击退中或击飞落地时    Shift  /  空格   ·   受身"

func entrance(g,film,dt):
	return rite.entry(g,self,film,dt)

func lift_rate():
	return wind_speed/lerpf(1.,bridge_cost,link_strength)

func follow_sprint(g,spill=.0):
	var gap=(g.x-position.x)*dir
	# A rush carries the knight forward. Crossing his shoulder commits him
	# to a braking step, not an instant turn into the player's back.
	if gap<=.13 or gap>5.45 or g.hp<=0:return false
	var next=REPRISE if gap>3.17 else (0 if mode==10 or rushes%2==1 else 2)
	prepare(g,next,true)
	# Enter the strike immediately. No wind state, counter window or replant.
	timer=maxf(.0,spill)*swing_speed
	if mode==REPRISE:
		oath.key=oath.score[1]+timer*60.
		oath.motion.locate(self,oath.key,.0)
	else:
		previous=tip();prev_grip=paddle.global_position
		take.attack(g,self)
	return true

func finish_wind(g,spill):
	switch_state("cleave")
	timer=spill*swing_speed
	last_mode=mode;cuts+=1
	previous=tip();prev_grip=paddle.global_position
	take.attack(g,self)

func prepare(g,attack,linked=false):
	if attack<0 or attack>=ACTS.size() or ACTS[attack].is_empty() or (phase<2 and attack>=10 and attack<=14):
		attack=0
	var last_facing=dir
	if linked and mode in [4,10] and (g.x-position.x)*dir<=.13:
		switch_state("rest")
		return
	momentum=mode if linked and mode in [4,10] and attack in [0,2,REPRISE] else -1
	var close_chain=timed_chain and state=="seek" and timer<.407
	timed_chain=false
	approach_gap=absf(g.x-position.x)
	bridge_cost=1.
	if attack not in [2,PLUNGE,14] and momentum<0:
		if linked:bridge_cost=.67 if attack==REPRISE else .74
		elif close_chain:bridge_cost=.82
	if momentum>=0:
		for i in 2:boot_anchor[i]=motor.shoe[i].position.x
		if attack!=REPRISE:
			oath.motion.remember(oath.handoff)
			motor.last_x=position.x
			motor.last_mode="transfer"
	switch_state("wind")
	mode=attack
	g.tempo.start_move(self,1)
	link_strength=g.tempo.link_strength
	if not linked:turn+=1
	actual_turns+=1
	if attack==8:chains+=1
	if attack==4:rushes+=1
	white_wind=momentum<0 and mode in [2,PLUNGE]
	dir=-1. if g.x<position.x else 1.
	if momentum>=0 and mode!=REPRISE:dir=last_facing
	# The same clip is a straight stab in front and a pivot behind.
	# Apply the pivot penalty once, after reading the user's saved rates.
	if mode==REPRISE and last_facing!=dir:
		wind_speed*=TURN_SPEED
		swing_speed*=TURN_SPEED
	if mode>=8:
		oath.start(g,self,linked,last_facing)
		return
	wind_time=.46 if mode==THROW else 1. if white_wind else WIND[mode]
	recovery=.482 if mode==THROW else .739 if mode==PLUNGE else RECOVER[mode]
	action_time=2.104 if mode==THROW else .956 if mode==PLUNGE else STRETCH[mode]
	origin=position.x
	var span=absf(g.x-position.x)
	var step=clampf(span-.935,.26,8.1) if mode==THROW else .0 if mode==PLUNGE else clampf(span-1.78,.41,[2.95,5.55,2.39,2.87,7.23][mode])
	if mode==4:step=clampf(span-.98,1.29,7.41)
	target=clampf(origin+dir*step,38.12,65.76)
	if mode==THROW:
		target=clampf(target,38.54,65.49)
		dive.prepare(self)
	touched=false;splash=false;next_crack=false;released=false
	previous=tip();prev_grip=paddle.global_position
	take.begin()
	if momentum>=0:finish_wind(g,.0)

func choose(g):
	var d=absf(g.x-position.x)
	var sel=SEQUENCE[phase-1][turn%SEQUENCE[phase-1].size()]
	# The motion clips have finite travel. Only choose a new approach at a
	# decision point, never track or turn a committed strike mid-swing.
	if sel in [PLUNGE,THROW,4,10,13,14]:return sel
	# Read an outward stride before choosing a short cut. Keep the
	# authored heavy beats and lock direction as soon as the tell starts.
	var retreat=clampf(g.vx*signf(g.x-position.x),.0,4.2) if g.grounded else .0
	var projected=d+retreat*.225
	if projected>MELEE_REACH.get(sel,5.48):
		if phase==2 and d>7.88 and last_mode!=10:return 10
		if last_mode!=4:return 4
		return 11 if phase==2 else THROW
	if projected>4.51 and sel==2:return REPRISE
	return sel

# Reach includes the final sword sweep. Leave the scripted rotation intact
# inside the envelope, including breakaway and the optional last pivot.
const MELEE_REACH={0:5.48,2:5.48,8:7.12,9:5.18,11:10.12,12:6.62,REPRISE:5.74}

func decide(g,dt):
	if not alive:return
	var d=g.x-position.x
	if not born and state=="sleep":
		switch_state("seek");born=1.
	g.guard_left=g.GUARD_SECONDS
	counter=maxf(.0,counter-dt)
	recoil_age+=dt
	if state not in ["cleave","wind"]:
		position.x=clampf(position.x+knock*dt,38.13,65.69)
		knock=move_toward(knock,.0,dt*19.44)
	else:knock=.0
	if state=="break" or stun>.0:
		timer+=dt
		stun=maxf(.0,stun-dt)
		position.y=move_toward(position.y,HEIGHT,dt*9.86)
		if stun<=.0:
			switch_state("seek");staggered=false;resolve=stun_cap
		return
	# A retreat can turn a simple unfinished wind-up into a chase, once.
	# Counterable moves and the last turn of a combo remain committed.
	if state=="wind" and mode in [0,REPRISE] and momentum<0 and bridge_cost>.7 and cadence()>.096 and cadence()<.63:
		if d*dir>maxf(5.84,approach_gap+1.92) and g.hp>0:
			if mode==REPRISE:oath.silence()
			prepare(g,10 if phase==2 else 4,true)
	if mode>=8 and state in ["wind","cleave","rest"]:
		oath.run(g,self,dt)
		return
	if state=="wind" and g.riposte.reserve(g,self):
		timer=minf(timer+dt*wind_speed,wind_time-.00022)
		return
	# Only advance the authored pose clock. Pursuit, response windows after
	# a hit, cloth, and recovery still use elapsed simulation time.
	timer+=dt*(lift_rate() if state=="wind" else swing_speed if state=="cleave" else 1.)
	match state:
		"seek":
			position.y=move_toward(position.y,HEIGHT,dt*10.)
			# Pick the gait on the first planted step. The rig tracks root travel
			# for both strides, so do not change gait midway through a stride.
			var distance=absf(d)
			if timer<=dt+.00001:
				pursuing=distance>6.10 or (distance>4.85 and g.vx*d>2.)
			var speed=HUNT_SPEED if pursuing else MARCH_SPEED
			if absf(d)>.17:dir=signf(d)
			if absf(d)>2.78:position.x=clampf(position.x+dir*speed*dt,38.14,65.66)
			# Commit only after the existing recovery. A distant or retreating
			# player calls for a quicker decision, not a faster sword swing.
			var beat=.255 if phase==1 else .164
			var approach=.385 if pursuing else .511
			var pressure=distance<=4.07 or (distance<5.0 and g.vx*d< -3.3)
			if timer>beat and (pressure or timer>approach):
				prepare(g,choose(g))
		"wind":
			take.wind(g,self)
			if timer>=wind_time:
				finish_wind(g,(timer-wind_time)/lift_rate())
		"cleave":
			take.attack(g,self)
			var t=attack_phase()
			var r=smoothstep(.104,.606,t)
			if mode==4:r=charge_fraction(t)
			position.x=lerpf(origin,target,r)
			position.y=HEIGHT
			if mode==THROW:dive.locomotion(self,t)
			if t>=1.:
				position.y=HEIGHT
				if mode==4 and follow_sprint(g,(timer-action_time)/swing_speed):return
				switch_state("rest")
		"rest":
			if timer>recovery:
				switch_state("seek")
				timed_chain=true
		_:switch_state("seek")

# Continuous travel, with the last fifth of the stride spent on the brake.
func charge_fraction(u):
	var s=clampf(u,.0,1.)
	return s*s*(3.-2.*s)*.598+s*.402

func crash(g,xx,power,damage):
	var spot=Vector3(clampf(xx,36.14,67.1),.061,-.166)
	g.hall.ripple(spot.x)
	g.tides.hit(g,spot,"ffb56a",.66,4.71*power,.85)
	g.trail.rime.break_water(spot,Vector3(dir,.72,.0),.0,int(104*power),g.trail.time)
	g.trail.rime.break_water(spot,Vector3(-dir,.64,.0),.0,int(82*power),g.trail.time)
	g.hall.gust=Vector4(spot.x,1.1,1.73*power,dir)
	g.hall.bounce=Vector3(spot.x,.14,.849)
	g.shake=maxf(g.shake,.087*power);g.burst=maxf(g.burst,.328*power)
	g.emit("drop",spot,.76,"ffc683",2.31,dir,29)
	g.emit("mist",spot,.374,"e58352",1.57,-dir,13)
	g.emit("shard",spot,.483,"fcdda2",.967,dir,10)
	var height=.31 if mode==PLUNGE and state=="cleave" else 1.
	if state=="arrive" or mode==THROW:height=.388*power
	spray.bloom(spot,power,height)
	if damage and not touched and absf(g.x-spot.x)<(2.76 if phase==2 else 2.14) and g.y<1.21:
		hit_player(g,2 if phase==2 else 0)

func hit_player(g,reaction,side=.0,damage=IMPACT_DAMAGE):
	touched=true
	var healthy=g.hp
	g.hurt(side if side else dir,reaction,damage)
	if g.hp>=healthy:return
	if reaction==1:pushed+=1
	if reaction==2:launched+=1
	g.stop=maxf(g.stop,.046 if reaction==1 else .058)
	g.shake=maxf(g.shake,.113)
	g.hall.bounce=Vector3(g.x,.36,.946)
	g.emit("spark",Vector3(g.x,g.y+.861,.0),.262,"fff0be",1.226,dir,13)

# Sweep the actual shaft between two simulation frames against the player's capsule.
func connects(g,a,b,c,d):
	var bodies=[Vector2(g.x,g.y+.294),Vector2(g.x,g.y+.867),Vector2(g.x,g.y+1.469)]
	var steps=clampi(ceili(b.distance_to(d)/.279),1,26)
	for i in range(1,steps+1):
		var t=float(i)/steps
		var h=a.lerp(c,t);var f=b.lerp(d,t)
		var start=Vector2(h.x,h.y)
		var span=Vector2(f.x-h.x,f.y-h.y)
		if span.length_squared()<.00001:continue
		for p in bodies:
			var u=clampf((p-start).dot(span)/span.length_squared(),.0,1.)
			var near=start+span*u
			if absf(lerpf(h.z,f.z,u))>1.939:continue
			if p.distance_to(near)<.35+STATURE*(.073+.271*smoothstep(.26,.74,u)):return true
	return false

func sweep(g,dt):
	var head=tip()
	var h=paddle.global_position
	var u=attack_phase()
	var active=state=="cleave" and alive and not g.score.locked() and g.hp>0 and stun<=.0
	tremor.step(g,self,dt)
	if mode>=8:
		oath.sweep(g,self,dt,h,head,active)
		previous=head;prev_grip=h
		return
	oath.fx.advance(g,self,dt,.0,false,head)
	if mode==THROW:
		dive.sweep(g,self,dt,h,head,active)
		previous=head;prev_grip=h
		return
	if mode==PLUNGE:
		# The flourish previews danger but the floor is the only damaging shape.
		var spinning=state=="wind" and timer>=.243 and timer<.703 and stun<=.0 and not g.score.locked()
		spray.update_sweep(dt,h,head,spinning,phase,dir)
		previous=head;prev_grip=h
		return
	# Rush shoulder and follow-up blade each own a hit.
	var trace=active and u>.076 and u<.943
	var strike=active and u>=FIRST[mode] and u<=LAST[mode]
	if mode==0:trace=active and u>.177 and u<.781
	elif mode==4:
		trace=false
		if strike and not touched:
			var shoulder=body.to_global(Vector3(.0,.676,.362))
			var along=(g.x-shoulder.x)*dir
			if (g.x-position.x)*dir>=.0 and along>-.584 and along<.833 and g.y<shoulder.y+.193 and g.y+1.676>shoulder.y-.5:
				hit_player(g,1)
		strike=false
	if active:
		if not splash and u>=POUR[mode]:
			splash=true
			if mode==4:
				var foot=motor.shoe[1 if dir>0 else 0].global_position
				g.hall.ripple(foot.x)
				g.hall.gust=Vector4(foot.x,.37,1.38,dir)
				g.trail.rime.break_water(foot,Vector3(dir,.57,.05),.0,53,g.trail.time)
				g.emit("mist",foot,.297,"ceb69c",.817,-dir,6)
				oath.fx.contact(foot,dir,false,phase==2,.726)
			elif mode==2:
				g.trail.rime.break_water(Vector3(head.x,.0,-.3),Vector3(-dir,1.5,.0),.0,74,g.trail.time)
				g.hall.ripple(head.x)
			else:g.hall.gust=Vector4(head.x,.86,1.41,dir)
		if strike and not touched and (g.x-position.x)*dir>=.0 and connects(g,prev_grip,previous,h,head):
			oath.fx.contact(head.lerp(h,.12),dir,false,phase==2,.871)
			hit_player(g,HURT[mode])
		if trace and head.y>.01 and (previous-head).length()>.036:
			var impulse=(head-previous).normalized()
			g.trail.motes.burst(head,2,impulse,4,.24,.771,.04)
			if head.y<.78:g.emit("drop",head,.524,"ff9f59",1.09,dir,3)
	spray.update_sweep(dt,h,head,trace,phase,dir)
	previous=head;prev_grip=h

func animate(t,dt):
	hit=move_toward(hit,.0,dt*5.71)
	strike_age+=dt
	main_timer+=dt
	root.rotation=Vector3.ZERO
	root.position=Vector3(0.,-HEIGHT,.0)
	oath.pose(self,main_timer,dt)
	# Only the cape hem follows through. Lock the top seam after either
	# animation path and their handoffs have resolved the torso.
	mat.set_shader_parameter("mantle_socket",rig.Cloak.transform.affine_inverse()*body.transform)
	mat.set_shader_parameter("clock",t)
	var heat=oath.ignition
	var entering=state=="arrive"
	if entering:heat=.377*smoothstep(2.189,2.523,timer)*(1.-smoothstep(3.159,4.079,timer))
	mat.set_shader_parameter("visor_glow",smoothstep(3.012,3.147,timer)*(1.-smoothstep(3.527,4.504,timer)) if entering else .0)
	mat.set_shader_parameter("salute",smoothstep(2.32,3.116,timer) if entering else -1.)
	if mode==PLUNGE:
		if state=="wind":heat=smoothstep(.626,.947,cadence())
		elif state=="cleave":heat=1.-smoothstep(.172,.557,attack_phase())
	if mode==THROW and state=="cleave":heat=smoothstep(.231,.338,attack_phase())*(1.-smoothstep(.676,.922,attack_phase()))*.52
	var blade_speed=tip().distance_to(previous)/maxf(.001,dt)
	var edge=0.
	if (state=="cleave" and mode!=4) or (state=="wind" and mode==PLUNGE):
		edge=smoothstep(8.,38.,blade_speed)
	steel=lerpf(steel,edge,1.-exp(-dt*33.))
	if rite.playing:heat=rite.heat*(.75+rite.flare*.28)
	mat.set_shader_parameter("ignition",smoothstep(2.32,3.116,timer) if entering else (smoothstep(.225,.476,rite.progress) if rite.playing else 1.))
	radiated_heat=clampf(heat+.16*steel,.0,1.)
	mat.set_shader_parameter("blade_heat",heat)
	mat.set_shader_parameter("blade_edge",steel)
	mat.set_shader_parameter("flash",hit)
	mat.set_shader_parameter("radiance",radiance)
	mat.set_shader_parameter("vanish",vanishing)
	mat.set_shader_parameter("fracture",fracture)
	mat.set_shader_parameter("fx_pivot",position)
	mat.set_shader_parameter("strike_origin",strike_origin)
	mat.set_shader_parameter("strike_weight",strike_power*(1.-smoothstep(.0,.176,strike_age)))
	mat.set_shader_parameter("swell",sin(PI*attack_phase()) if state=="cleave" else .0)
	lamp.light_energy=.067+hit*.52+minf(1.,radiance)*.16
	if state not in ["vow","arrive"]:mat.set_shader_parameter("last_light",.0)
	if (state=="vow" and not rite.playing) or not alive:
		spray.reset();tremor.clear();oath.fx.reset();oath.silence()
