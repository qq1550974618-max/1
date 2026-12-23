extends RefCounted
# Boss encounter director. It owns only the clocks and shots. The two
# portraits are the same active rig seen during the actual fight.
var cue=""
var pending=""
var at=.0
var duration=1.
var anchor=Vector3.ZERO
var destination=Vector3.ZERO
var time=.0
var chime=0
var settled=false
var release=.0
var distance=.0
var impact_age=9.
var fracture_clock=9.
var fracture_point=Vector3.ZERO
var fracture_side=1.
var origin=.0
var foe_origin=.0
var mark=.0
var phase=.0
var glow=.0
var reverse=.0
func reset():
	fracture_clock=9.
	impact_age=9.
	cue="";pending="";at=.0;phase=.0;duration=1.;release=.0
	time=.0;chime=0;settled=false;glow=.0;reverse=.0
func locked():
	return pending!="" or cue!=""
func request(g,e):
	if locked():return
	g.end_mending()
	pending="ascend" if e.phase==1 else "requiem"
	e.switch_state("vow")
	e.knock=.0;e.counter=.0;e.ward=0;e.alarm=.0;e.stun=.0;e.hit=1.
	g.buffer.clear();g.waves.clear();g.inv=5.;g.link=.0;g.spell=.0
	g.stop=maxf(g.stop,.087)
	if pending=="requiem":
		impact_age=.0
		if g.chapter:
			g.end_court_music()
			fracture_clock=.0
			fracture_point=e.gem.global_position
			fracture_side=signf(e.position.x-g.x) if absf(e.position.x-g.x)>.06 else -e.dir
			g.hall.ripple(e.position.x)
			g.burst=maxf(g.burst,.66)
		g.stop=maxf(g.stop,.124)
		g.shake=maxf(g.shake,.115)
		g.shock=maxf(g.shock,.312)
		g.flash=maxf(g.flash,.093)
		var core=e.gem.global_position
		g.hall.bounce=Vector3(core.x,core.y,1.21)
		g.emit("spark",core,.534,"ffc187" if g.chapter else "c1edff",2.86,-e.dir,26)
func begin(g,e):
	cue=pending
	pending=""
	phase=.0;at=.0;chime=0;glow=.0
	var up=cue=="ascend"
	duration=3.98 if up else 4.48
	g.stop=.0;g.slow=.0;g.vx=.0;g.vy=.0;g.act="";g.elapsed=.0;g.girl.gesture=""
	g.inv=duration+.74;g.buffer.clear();g.waves.clear();g.trail.clear_all()
	g.combat=1.;g.artfx.elapsed=20.;g.red=.0;g.kicklight.light_energy=.0
	anchor=e.position
	if not up and g.chapter:
		e.rite.final_from=e.motor.last_frame.duplicate()
		e.rite.final_pose=.0
	if up:
		var s=1. if g.x<anchor.x else -1.
		if absf(g.x-anchor.x)<.06:s=-e.dir
		var x=clampf(anchor.x,42.831,g.WALK_RIGHT-2.66)
		destination=Vector3(x,e.HEIGHT if g.chapter else 1.883,-.77)
		origin=g.x
		distance=clampf(x-3.814*s,39.724,g.WALK_RIGHT-.634)
		if absf(distance-x)<2.19:distance=clampf(x-3.61*s,39.264,g.WALK_RIGHT-.184)
		g.facing=int(s)
		e.dir=-s
	foe_origin=e.root.rotation.y
	e.hit=.0
	g.life=.0
	if up:g.sound("bell",-6.,.54,"stage")
	if g.sfx.has(cue if not up else "vow"):g.sound("vow" if up else cue,-2. if up else -13.)
	if g.qa or g.bench or g.film:print("CUE ",cue," frame ",g.f," actor ",g.x," foe ",anchor.x)
func beat(g,e,t,edge,index,action):
	if t<edge or chime>=index:return
	chime=index
	var heart=e.gem.global_position
	match action:
		"open":
			g.sound("cast",-7.,.563,"stage")
			g.emit("ring",heart,.618,"ffae77" if g.chapter else "ffb78f",2.3)
			g.hall.ripple(e.position.x)
		"crown":
			g.sound("crash",-4.,.832,"stage")
			g.sound("bell",-6.,.915,"stage")
			g.shake=.153;g.burst=.847;g.shock=.271;g.flash=.279
			g.inversion=.059;g.center=Vector2(.5,.412)
			g.hall.bounce=Vector3(e.position.x,1.,1.839)
			g.emit("shard",heart,.884,"ffc987" if g.chapter else "ffbaa7",2.51,0,39)
			g.emit("ring",heart,.615,"fff2bb" if g.chapter else "fedbde",3.4)
		"wave":
			g.sound("spin",-9.,.638,"stage")
			g.emit("ground",Vector3(e.position.x,.071,0.),.856,"ff7950" if g.chapter else "ffcdf1",2.77,g.facing)
			g.emit("drop",Vector3(e.position.x,.13,0.),.67,"f5c7a3" if g.chapter else "ffe5dd",2.791,0,38)
			g.hall.ripple(e.position.x)
func bump(t,a,b,c,d):
	return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))
func step(g,e,dt):
	at+=dt
	var t=clampf(at/duration,.0,1.)
	phase=t
	if cue=="requiem":
		release_pose(g,e,t,dt)
		return
	g.waves.clear()
	g.buffer.clear()
	g.inv=1.
	g.combat=.78
	e.position=anchor.lerp(destination,smoothstep(.0,.363,t))
	var old=g.x
	g.x=lerpf(origin,distance,smoothstep(.021,.36,t))
	g.y=maxf(.0,g.height_at(g.x))
	g.grounded=true
	g.girl.position=Vector3(g.x,g.y,.0)
	g.girl.flash=.0
	e.fold=bump(t,.0,.266,.391,.517)
	e.ascend=bump(t,.381,.501,.615,.879)
	e.position.y+=.813*e.fold+.345*e.ascend
	e.radiance=smoothstep(.384,.572,t)
	e.vanishing=.0
	e.fracture=bump(t,.158,.37,.443,.591)
	e.position.y+=.17*sin(t*TAU)
	if g.chapter:e.position.y=maxf(e.position.y,e.HEIGHT)
	e.timer+=dt
	e.animate(g.clock,dt)
	e.root.rotation.y=lerp_angle(foe_origin,.0,smoothstep(.0,.332,t))-.29*g.facing*smoothstep(.659,.97,t)
	g.hall.rite=smoothstep(.21,.58,t)
	reverse=smoothstep(.04,.551,t)
	glow=bump(t,.0,.32,.42,.568)
	beat(g,e,t,.172,1,"open")
	beat(g,e,t,.454,2,"crown")
	beat(g,e,t,.612,3,"wave")
	var sheet=.339*bump(t,.04,.236,.34,.462)+2.674*bump(t,.415,.526,.578,.849)
	g.hall.gust=Vector4(e.position.x,1.941,sheet,-g.facing)
	if old!=g.x and fmod(t,.051)<dt/duration:g.hall.ripple(g.x)
	g.girl.pose(dt,g.x-old,g.facing,"brace",t,.0,.0,.0,.0,.0)
	if at>=duration:
		g.act="";g.girl.gesture="";g.elapsed=.0;g.cd=.0;g.vault_cd=.0
		g.buffer.clear();g.inv=.584;g.combat=.873;g.chain=0;g.foot_reset()
		e.fold=.0;e.ascend=.0;e.fracture=.0
		e.phase=2;e.radiance=1.;e.maximum=e.VITAL[1] if g.chapter else e.BOSS_LIFE[1];e.hp=e.maximum
		e.set_resolve(19 if g.chapter else 15);e.stun=.0
		e.switch_state("seek");e.turn=0;e.born=1.;e.ward=0
		g.restore_life(2.)
		g.notify_label("灰烬之誓   ·   第二乐章" if g.chapter else "羽冠重燃   ·   第二乐章",1.47)
		cue="";phase=.0;glow=.0
func director(g,cam):
	if cue=="":return
	if cue=="requiem":
		last_shot(g,cam)
		return
	var e=g.enemies[-1]
	var t=phase
	var k=bump(t,.0,.168,.839,.998)
	var close=bump(t,.092,.347,.369,.483)
	var reveal=smoothstep(.407,.604,t)
	var outro=smoothstep(.62,.817,t)
	var pos=e.mask.global_position
	var witness=g.girl.cranium.global_position
	var midpoint=e.position.lerp(witness,.4)
	var aim=midpoint.lerp(pos+Vector3.DOWN*.231,.781*close+.22*(1.-reveal))
	aim=aim.lerp(e.position+Vector3.UP*.29,reveal*(1.-outro))

	var yaw=g.facing*(-.361+.54*close+.206*reveal-.227*outro)
	var tilt=-.094+.202*close+.183*reveal-.146*outro
	var bank=(.047-.179*close+.02*reveal-.013*outro)*g.facing
	var dist=12.52-6.796*close+3.38*reveal-2.2*outro
	g.dream.lens(cam,aim,yaw,tilt,bank,dist,k)

# The finishing hit runs on a wall clock. The pose, room and particles all
# sample the slowed clock, including any last airborne attack before landing.
func rate():
	if pending!="requiem" and cue!="requiem":return 1.
	return lerpf(.17,1.,smoothstep(.36,1.06,impact_age))
func release_pose(g,e,t,dt):
	g.waves.clear()
	g.buffer.clear()
	g.inv=1.
	g.combat=.78*(1.-smoothstep(.25,.87,t))
	# Preserve the last contact point and the player's actual footing.
	if g.chapter:
		e.rite.final_pose=t
		e.position=anchor.lerp(Vector3(anchor.x,e.HEIGHT,anchor.z),smoothstep(.0,.151,t))
	else:
		e.position=anchor+Vector3.UP*(.232*smoothstep(.018,.431,t)-.058*smoothstep(.41,.71,t))
	e.fold=bump(t,.0,.284,.326,.65)*.49
	e.ascend=.0
	e.fracture=.0
	e.radiance=1.
	e.vanishing=smoothstep(.298 if g.chapter else .224,.697,t)
	e.hit=.0
	e.timer+=dt
	e.animate(g.clock,dt)
	if not g.chapter:
		e.root.rotation.y=lerp_angle(foe_origin,.0,.46*smoothstep(.0,.424,t))
		e.mask.rotation.x+=.26*smoothstep(.0,.353,t)
		e.body.rotation.x+=.142*smoothstep(.0,.296,t)
	for i in (0 if g.chapter else 2):
		var sign_x=i*2.-1.
		e.wings[i][0].rotation.z+=sign_x*(.26*smoothstep(.0,.24,t)-.344*smoothstep(.26,.54,t))
		e.gloves[i][0].rotation.z-=sign_x*.239*smoothstep(.07,.312,t)
	var intensity=smoothstep(.016,.48,t)
	var heart=e.gem.global_position
	e.mat.set_shader_parameter("last_light",intensity)
	e.mat.set_shader_parameter("last_center",heart)
	e.lamp.light_energy=(.15+1.19*intensity)*(1.-e.vanishing)
	e.visible=t<.71
	glow=bump(t,.0,.247,.412,.69)
	g.hall.rite=1.-smoothstep(.257,.764,t)
	reverse=1.-smoothstep(.385,.811,t)
	g.hall.gust=Vector4(e.position.x,1.93,.51*bump(t,.095,.34,.483,.831),-g.facing)
	if g.chapter and chime==0 and t>=.185:
		chime=1
		var tip=e.tip()
		tip.y=.045
		g.hall.ripple(tip.x,tip.z)
		g.emit("spark",tip,.43,"ffbb6b",1.713,-e.dir,17)
		g.shake=maxf(g.shake,.064)
		g.desk.voice(g,"clear","hit_guard",-7.,1.)
	elif chime==0 and t>=.192:
		chime=1
		g.sound("bell",-14.,1.341,"clear")
		g.hall.ripple(e.position.x)
	if chime==1 and t>=.481:
		chime=2
		if g.chapter:
			g.desk.voice(g,"clear","hit_echo",-10.,1.)
			g.shake=maxf(g.shake,.043)
		else:g.sound("wingbeat",-17.,.693,"clear")
		g.hall.bounce=Vector3(e.position.x,.19,.412)
	if chime==2 and t>=.688:
		chime=3
		g.sound("bell",-17.,.862,"clear")
	g.girl.flash=.0
	g.girl.pose(dt,.0,g.facing,"bow",t,.0,.0,.0,.0,.0)
	if t<1.:return
	e.mat.set_shader_parameter("last_light",.0)
	e.fold=.0;e.fracture=.0;e.alive=false;e.visible=false;e.timer=2.1;e.hp=0
	g.finished=true;g.cleared=true;g.ko+=1;g.win_time=.0;g.hall.rite=.0
	g.guard_left=.0;g.girl.dance.combat=.0;g.girl.dance.alert=.0
	g.act="";g.girl.gesture="";g.elapsed=.0;g.cd=.0;g.vault_cd=.0
	g.buffer.clear();g.inv=.584;g.combat=.0;g.chain=0;g.foot_reset()
	if g.sfx.has("cadence"):g.sound("cadence",-8.,1.,"cadence")
	cue="";phase=.0;glow=.0;reverse=.0
func last_shot(g,cam):
	# Keep the halo in frame, including when the boss dies at either wall.
	var t=phase
	var amount=bump(t,.0,.26,.52,.993)
	var focus=anchor+Vector3.UP*.319
	var lead=clampf(g.x-anchor.x,-4.4,4.4)
	if g.chapter:
		var sink=smoothstep(.109,.296,t)
		var follow=smoothstep(.361,.729,t)
		focus.y=anchor.y+.452-.479*sink+1.206*follow
		var center=focus+Vector3.RIGHT*(lead*.149)
		var proximity=1.-smoothstep(.29,.743,t)
		g.dream.lens(cam,center,.121*g.facing*(1.-smoothstep(.17,.66,t)),.036-.117*follow,.012*g.facing*sin(TAU*t),11.86-3.54*proximity+.365*absf(lead),bump(t,.0,.166,.54,.988)*.96)
		return
	var target=focus+Vector3.RIGHT*(lead*.265)
	g.dream.lens(cam,target,.065*g.facing*(1.-smoothstep(.11,.73,t)),-.049,.0,12.72+.63*absf(lead),amount*.929)
