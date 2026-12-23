extends RefCounted
# Inclusive 60 Hz authoring keys. Reactions and FX are driven by crossed keys, not timers.
const CUTS=[[0,48,123,143],[235,267,423,479],[-226,-183,-116,-106],[-118,-101,-31,-1],[0,39,156,188],[210,246,375,419],[420,540,568,629],[123,154,182,209]]
const TIPS=["横移避斩    ·    留意二次穿刺","避开上挑    ·    跳过裂波","剑尖离地时闪避","侧闪后再避突刺","留意回扫与地裂","避开落剑    ·    提防回旋","绕到身后    /    眼部闪白时正面反制","注意锁定朝向    ·    侧闪避开刺击"]
# frame, lead, follow, knock reaction, contact shape: edge, crater, crest, front, sweep
const SUNDER_FRACTION=.40
const HITS=[
	[[60,6,4,1,0],[82,5,5,2,0],[112,5,4,1,4]],
	[[277,6,5,2,0],[317,6,3,1,0],[326,1,4,2,1],[393,6,4,1,0],[410,11,12,1,2]],
	[[-128,5,5,2,0]],
	[[-90,5,4,1,0],[-53,5,5,1,0]],
	[[49,6,4,1,4],[75,5,6,1,4],[124,6,4,2,0],[145,13,11,2,2]],
	[[282,4,6,2,1],[300,3,4,2,0],[326,6,5,1,4],[361,5,6,1,0]],
	[[540,0,0,1,3]],
	[[165,5,5,1,0]]
]
var motion=preload("res://scripts/oath_motion.gd").new()
var fx
var key=.0
var prev=.0
var score=[]
var chosen=-1
var handoff=[]
var spent=0
var strikes=0
var countered=false
var wave_x=.0
var wave_dir=1.
# Only the two short sword waves use this final, once-only pivot.
const CREST_TURN=.268
var crest_turn=-1.
var late_reprise=false
var audio
var samples={}
var beat=1.
var ignition=.0
var white=.0
var reached=0
var stop_key=-1.

func setup(e):
	motion.init(e)
	fx=preload("res://scripts/oath_trail.gd").new()
	e.add_child(fx)
	fx.setup()
	for j in range(8,16):
		for part in ["_raise","_cut"]:
			var name=str(j)+part
			samples[name]=load("res://audio/oath/"+name+".wav")
	samples["reverse"]=preload("res://audio/oath/reverse.wav")

func silence():
	if is_instance_valid(audio) and not audio.is_queued_for_deletion():
		audio.stop()
		audio.queue_free()
	audio=null

func play(g,name,speed,db):
	silence()
	if g.muted or g.desk.master<=0:return
	var a=AudioStreamPlayer.new()
	a.stream=samples[name]
	a.volume_db=db+linear_to_db(g.desk.master*.01)
	a.pitch_scale=speed
	g.add_child(a)
	a.finished.connect(a.queue_free)
	a.play()
	audio=a

func start(g,e,linked=false,prior_dir=0.):
	stop_key=-1.
	crest_turn=-1.
	score=CUTS[e.mode-8]
	chosen=e.mode
	late_reprise=linked and chosen==e.REPRISE and e.last_mode==8 and prior_dir==e.dir
	spent=0;strikes=0;countered=false;reached=0
	beat=1.08 if chosen==10 else 1.
	e.wind_time=(score[1]-score[0])/60.
	e.action_time=(score[2]-score[1])/(60.*beat)
	e.recovery=(score[3]-score[2])/60.
	e.origin=e.position.x
	e.target=g.x
	e.white_wind=false
	e.touched=false;e.splash=false;e.next_crack=false;e.released=false
	e.previous=e.tip();e.prev_grip=e.paddle.global_position
	var flying=e.momentum>=0 and chosen==e.REPRISE
	prev=score[1] if flying else score[0];key=prev
	e.spray.reset()
	fx.reset()
	motion.start(e,key,absf(g.x-e.origin),prior_dir if chosen==e.REPRISE and not flying else e.dir)
	if flying:
		e.switch_state("cleave")
		e.last_mode=e.mode;e.cuts+=1
		play(g,"15_cut",e.swing_speed,-1.7)
		return
	if chosen==10:e.take.begin()
	if chosen==10:e.target=clampf(e.origin+e.dir*clampf(absf(g.x-e.origin)-2.23,.59,7.42),38.16,65.67)
	play(g,str(chosen)+"_raise",e.lift_rate(),-2.4)

func advice(e):
	return e.ACTS[e.mode]+"   ·   "+TIPS[e.mode-8]

# A cross-up can finish just after the third sweep. Keep this local to
# the end of the three-hit sequence. Rushes and early breaks never pivot.
const REAR_REACH=6.55
const REAR_GRACE=.21
func behind_third(g,e):
	var dx=(g.x-e.position.x)*e.dir
	return g.hp>.0 and dx<-.04 and dx>=-REAR_REACH

func ready_crest(g,e):
	if e.state!="cleave" or chosen not in [9,12]:return
	var cue=HITS[chosen-8][-1]
	var launch=cue[0]-cue[1]
	# Begin only when the preceding sword contact is already closed.
	var plant=launch-1.
	var pose_time=score[1]+e.timer*60.
	if crest_turn<.0:
		if prev>=launch or pose_time<plant or (g.x-e.position.x)*e.dir>=-.04 or g.hp<=0.:return
		e.dir=-e.dir
		crest_turn=.0
	if crest_turn>=1.:return
	# Borrow only the transition into the shot. No earlier contact key
	# is replayed and the projectile still flies at its original speed.
	var extra=maxf(.0,(pose_time-plant)/60.)
	var remaining=(1.-crest_turn)*CREST_TURN
	crest_turn=minf(1.,crest_turn+extra/CREST_TURN)
	motion.wave_turn=crest_turn
	e.timer=(plant-score[1])/60.+maxf(.0,extra-remaining)

func run(g,e,dt):
	if chosen==8 and e.state=="rest" and stop_key==score[2] and e.timer<=REAR_GRACE and behind_third(g,e):
		e.prepare(g,e.REPRISE,true)
		return

	# A forward follow-up may already have started when the dodge clears
	# the shoulder. Redirect early in its lift without restarting the clip.
	if late_reprise and e.state=="wind" and key<score[0]+10. and behind_third(g,e):
		late_reprise=false
		var old_dir=e.dir
		e.dir=-old_dir
		e.wind_speed*=e.TURN_SPEED;e.swing_speed*=e.TURN_SPEED
		if is_instance_valid(audio):audio.pitch_scale=e.lift_rate()
		motion.start(e,key,absf(g.x-e.position.x),old_dir)
	# Freeze just before resolution only if a valid palm strike was already requested.
	var held=e.state=="wind" and g.riposte.reserve(g,e)
	e.timer+=dt*(e.lift_rate() if e.state=="wind" else e.swing_speed if e.state=="cleave" else 1.)
	if held:e.timer=minf(e.timer,e.wind_time-.00022)
	prev=key
	if e.state=="wind" and e.timer+.000001>=e.wind_time:
		var spill=maxf(.0,e.timer-e.wind_time)/e.lift_rate()
		e.switch_state("cleave");e.timer=spill*e.swing_speed
		e.last_mode=e.mode;e.cuts+=1
		play(g,str(chosen)+"_cut",e.swing_speed*beat,-1.7)
	ready_crest(g,e)
	if e.state=="cleave" and chosen==10:
		e.take.strides(g,e,39./(60.*beat))
		if e.timer>=e.action_time and e.follow_sprint(g,(e.timer-e.action_time)/e.swing_speed):return
	if e.state=="cleave" and chosen==8:
		var dx=(g.x-e.position.x)*e.dir
		var next=score[1]+e.timer*60.
		var disengaged=(absf(dx)>5.86 and not behind_third(g,e)) or g.hp<=0.
		# Only evaluate at the settling beats, and only turn into the final thrust.
		if disengaged and ((prev<69. and next>=69.) or (prev<94. and next>=94.)):
			stop_key=next
			silence()
			e.switch_state("rest")
		elif next+.00001>=score[2]:
			if behind_third(g,e) or (not disengaged and e.chains%3!=1):
				var spill=maxf(.0,e.timer-e.action_time)/e.swing_speed
				e.prepare(g,e.REPRISE,true)
				e.timer=spill*e.lift_rate()
				key=score[0]+e.timer*60.
				motion.locate(e,key,dt)
				return
			stop_key=score[2]
	if e.state=="cleave" and e.timer>=e.action_time:
		var spill=(e.timer-e.action_time)/e.swing_speed
		e.switch_state("rest");e.timer=spill
	if e.state=="rest" and e.timer>=e.recovery:
		e.position.y=e.HEIGHT
		e.switch_state("seek")
		e.timed_chain=true
		return
	match e.state:
		"wind":key=score[0]+e.timer*60.
		"cleave":key=score[1]+e.timer*60.*beat
		"rest":key=stop_key if stop_key>=.0 else score[2]+e.timer*60.
	if chosen==14 and e.state=="wind":
		e.white_wind=key+.00001>=480.
		if prev<480. and key>=480.:
			var eye=e.mask.to_global(Vector3(.0,.0,.36))
			g.emit("spark",eye,.242,"f5fcff",.48,e.dir,7)
	motion.locate(e,key,dt)
	if chosen==10 and key>=-179 and key<=-137 and floori(prev/6.)!=floori(key/6.):
		var spot=e.tip();spot.y=.09
		g.emit("spark",spot,.31,"ffad5b",.74,-e.dir,6)
		g.hall.ripple(spot.x)

func reverse(g,e,p):
	if e.mode>=8:
		motion.pushback(e)
		countered=true
		e.position.y=e.HEIGHT
		fx.reset()
		e.spray.reset()
	play(g,"reverse",1.,-.6)
	fx.deflect(e,p)
	g.hall.gust=Vector4(p.x,p.y,2.09,-e.dir)

func pose(e,t,dt):
	var performing=e.mode>=8 and e.state in ["wind","cleave","rest"]
	var charging=performing and e.mode==14 and e.state=="wind"
	white=0.;ignition=.0
	if charging:
		white=clampf((key-479.87)*8.,.0,1.)*(.85+1.28*exp(-maxf(.0,key-480.)*.14)+.15*sin(key*.34))
		ignition=smoothstep(421.,535.,key)
	elif performing and e.state=="cleave":ignition=.22+.24*sin(PI*e.attack_phase())
	e.mat.set_shader_parameter("oath_eye",white)
	if e.mode<8:
		e.motor.play(t,dt)
		if e.momentum>=0 and e.state=="cleave":
			var end=.35 if e.mode==2 else .306
			motion.crossfade(handoff,smoothstep(.0,end,e.attack_phase()))
		return
	var fade=1.
	if performing and e.state=="rest":fade=1.-smoothstep(.0,e.recovery,e.timer)
	motion.present(e,t,dt,key,fade)

func pulse(g,e,index,d,head):
	reached+=1
	var spot=head
	var kind=d[4]
	spot.z=.07
	if kind==3:
		fx.rend(e)
		g.hall.gust=Vector4(e.position.x,1.06,2.11,e.dir)
		g.burst=maxf(.45,g.burst);g.shake=maxf(g.shake,.136)
		g.hall.bounce=Vector3(e.position.x,1.,1.25)
		for j in 7:
			var hit=e.position.x+e.dir*(1.5+2.78*j)
			if hit<37. or hit>67.:break
			g.hall.ripple(hit)
			g.emit("spark",Vector3(hit,.08,.2),.486,"ffb673",.76,e.dir,10)
	elif kind==1 or (chosen==12 and index==2):
		e.crash(g,spot.x,1.17 if e.phase==2 else .998,false)
		fx.impact(spot,e.dir,1.12)
		fx.contact(spot,e.dir,false,e.phase==2,1.17)
	elif kind!=2:
		var heavy=(chosen==8 and index==0) or chosen in [10,11,15] or chosen==13 and index==3
		var thrust=chosen==15 or (chosen==11 and index==1) or (chosen==13 and index==3)
		var edge=spot.lerp(e.paddle.global_position,.047 if thrust else .158)
		fx.contact(edge,e.dir,thrust,e.phase==2,1.05 if heavy else .799)
		g.emit("spark",edge,.272,"ffc984",.865 if heavy else .61,-e.dir,11 if heavy else 6)
		g.shake=maxf(g.shake,.046 if heavy else .021)
		if spot.y<.75:
			g.hall.ripple(spot.x)
			g.emit("drop",Vector3(spot.x,.054,.1),.348,"ffe2a6",.87,-e.dir,8)

func sweep(g,e,dt,handle,head,active):
	var trace=false
	var k=e.mode
	if k>=8 and active and k==chosen:
		var list=HITS[k-8]
		for i in list.size():
			var d=list[i]
			var mid=d[0];var left=mid-d[1];var right=mid+d[2]
			var shape=d[4]
			if shape!=2 and key>=left-6. and prev<right+(12. if shape==3 else 3.):trace=true
			if prev<mid and key>=mid:pulse(g,e,i,d,head)
			if key<left or prev>=right:continue
			var dx=(g.x-e.position.x)*e.dir
			var hit=false
			if shape==2:
				if prev<left:
					wave_dir=e.dir
					wave_x=e.position.x+wave_dir*1.11
				var w=clampf((key-left)/(right-left),.0,1.)
				var x=wave_x+wave_dir*w*(11.6 if e.phase==2 else 8.96)
				fx.crest(Vector3(x,.104,.06),wave_dir,w,e.phase==2)
				if floori(prev/3.)!=floori(key/3.):
					g.hall.ripple(x);g.emit("spark",Vector3(x,.17,.05),.241,"ffcb74",.54,e.dir,5)
				hit=absf(g.x-x)<1.07 and g.y<1.69
			elif shape==3:hit=dx>=.0 and key>=mid and prev<mid
			elif shape==1:
				hit=(key>=mid and g.y<1.34 and absf(head.x-g.x)<(3.89 if e.phase==2 else 3.43))
				hit=hit or e.connects(g,e.prev_grip,e.previous,handle,head)
			# A forward combo can only cut on the committed side. Clip both
			# the swept blade and the wide arc. The final stab owns its own pivot.
			elif dx>=.0:
				var reach=1.235 if e.phase==2 else 1.071
				var a=handle.lerp(head,reach)
				var b=e.prev_grip.lerp(e.previous,reach)
				hit=e.connects(g,e.prev_grip,b,handle,a)
				if shape==4 and absf(key-mid)<=2.:
					hit=hit or (dx<(4.75 if e.phase==2 else 4.09) and absf(g.y+.83-head.y)<1.39)
			if hit and (spent & (1<<i))==0:
				spent|=1<<i
				strikes+=1
				var damage=g.LIFE*SUNDER_FRACTION if k==14 and shape==3 else e.IMPACT_DAMAGE
				e.hit_player(g,d[3],e.dir if dx>=.0 else -e.dir,damage)
	e.spray.update_sweep(dt,handle,handle.lerp(head,1.175 if e.phase==2 else 1.036),trace,e.phase,e.dir)
	fx.advance(g,e,dt,key,trace,head)
	if not active and e.state not in ["wind","rest"] and not countered:silence()
