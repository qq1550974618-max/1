extends RefCounted
# The study is timed in sixtieths of a second. Never advance damage or FX
# from the rendering FPS. A single crossing consumes exactly one cue.
const Motion=preload("res://scripts/tide_motion.gd")
const NAMES=Motion.NAMES
const KEYS=[KEY_Q,KEY_F,KEY_B]
const COOLDOWN=[6.,8.]
# Q is contact driven. The cast clock must not deal hits for its detached motes.
const HITS=[[],[143,156,167],[128,163,289,298]]
const DAMAGE=[[1.9,1.,1.,1.],[2.8,1.4,2.1],[1.25,1.25,3.50,5.]]
const FULL_ARROW=[4.9,2.8,3.5]
const CONTACT=[["shear1","shear2","shear2","shear3"],["pierce","echo1","echo2"],["lift","crest","whale","breaker"]]
const CAST=[
	[[8,"unwind"],[32,"outward"],[57,"inward"],[90,"close"]],
	[[23,"limbs"],[44,"draw"],[134,"loose"]],
	[[10,"summon"],[54,"well"],[111,"rush"],[165,"breach"],[255,"plunge"],[298,"foam"]]]
const NORMAL_ARROW=11.82
const RECOVER_RATE=1.50
const BLADE_SCREENS=.55
const CHARGED_SCREENS=1.5
var screen_width=.0
func view_span(g):
	# Measure the horizontal field on the play plane once, before the bow zoom.
	var cam=g.hall.camera
	var focus=Vector3(g.x,g.y+1.20,0.)
	var pixels=cam.unproject_position(focus).distance_to(cam.unproject_position(focus+Vector3.RIGHT))
	var width=cam.get_viewport().get_visible_rect().size.x
	if pixels>.001 and width>0.:return width/pixels
	return 2.*g.hall.distance*tan(deg_to_rad(cam.fov*.5))*16./9.
func reach():
	if id==0:return screen_width*BLADE_SCREENS
	if id==1:
		if charged:return screen_width*CHARGED_SCREENS
		return NORMAL_ARROW
	return 9.8
const HUE=["79ddff","ffb842","63dafa"]
const DRAW_RATE=1.30
const WHALE_RATE=1.30
const THROW_RATE=1.8
const CAST_OFF=32.
var blade=preload("res://scripts/star_blade.gd").new()
var f_down=false
var charged=false
var release_start=-1.
var release_span=.0
var release_age=.0
var serial=0
func bow_rate(key):
	return lerpf(1.,RECOVER_RATE,smoothstep(134.,142.,key))
func advance_pose(elapsed,dt):
	if id==0:return elapsed+dt*THROW_RATE
	if id==2:return elapsed+dt*WHALE_RATE
	if id!=1:return elapsed+dt
	if elapsed>=134./60.:
		return elapsed+dt*bow_rate(elapsed*60.)
	if f_down and release_start<.0:
		var left=134./60.-elapsed
		if dt*DRAW_RATE<left:return elapsed+dt*DRAW_RATE
		charged=true
		return 134./60.+maxf(.0,dt-left/DRAW_RATE)
	if release_start<.0:
		release_start=elapsed
		release_span=minf(134./60.-elapsed,.091+.329*(1.-elapsed*60./134.))
		release_age=.0
		soften(1)
	release_age+=dt
	if release_age>=release_span:return 134./60.+(release_age-release_span)
	# Cubic Hermite between the current pose, the release pose and its exit
	# tangent. A tap runs through the actual draw animation without snapping.
	var v=release_age/maxf(.00001,release_span)
	var w=1.-v
	var bend_in=DRAW_RATE if release_start>.0 else 2.64
	return lerpf(release_start,134./60.,v*v*(3.-2.*v))+release_span*v*w*(bend_in*w-v)
func soften(which):
	for a in voices:
		if not is_instance_valid(a) or a.is_queued_for_deletion() or not a.playing:continue
		if a.get_meta("from",-1)!=which or a.get_meta("serial",-1)!=serial:continue
		if a.has_meta("out") or not a.get_meta("action",false):continue
		a.set_meta("out",true)
		var tween=a.create_tween()
		tween.tween_property(a,"volume_db",-66.,.071)
		tween.tween_callback(a.queue_free)
func arch_power():
	if charged:return 1.
	if id!=1 or release_start>=.0:return .0
	return clampf(frame/134.,.0,1.)
func night():
	if id!=2:return .0
	return smoothstep(6.,52.,frame)*(1.-smoothstep(308.,373.,frame))
var cooldown=[.0,.0]
var id=-1
var start=Vector3.ZERO
var aim=Vector3.ZERO
var dir=1
var lock
var frame=-.001
var local=Vector2.ZERO
var armed=false
var binds=[]
var hit_log=[]
var sound_log=[]
var voices=[]
var bend=.0
# Flight, impact and recoil use the original bow timeline. A cancel
# releases the arrow from the pose without slowing it or retargeting it.
class Arrow:
	var key=134.
	var origin:Vector3
	var source:Vector3
	var dir:float
	var slope:float
	var full:bool
	var distance:float
	var range_limit:float
	var sight:Vector3
	var tip:Vector3
	var point=.0
	var tail=-.04
	var struck=[]
	var cues=[]
	var mark:Vector3
	var caught=false
	func _init(s):
		origin=s.visuals.lip
		source=s.start
		dir=s.dir
		full=s.charged
		slope=s.bend
		sight=s.aim
		range_limit=s.reach()
		distance=clampf(s.ahead(sight),s.ahead(origin)+.56,range_limit)
		tip=origin
		mark=sight
	func sweep(e,j):
		var along=(e.position.x-source.x)*dir
		if along<.0 or along>range_limit+.0001:return false
		if j>0:return e in struck and absf(e.position.y-sight.y)<3.6
		if e in struck or along<tail-.12 or along>point+.004:return false
		var lift=slope*maxf(.0,(e.position.x-origin.x)*dir)
		return absf(e.position.y-(origin.y+lift))<(1.24 if e.boss else .786)+(.36 if full else .0)
var bolt:Arrow
var arrow_point=0.
var flight=.0
var body_y=.0
var visuals
var samples={}
func setup(controller):
	for row in CAST:
		for item in row:samples[item[1]]=load("res://audio/tide/"+item[1]+".wav")
	for row in CONTACT:
		for name in row:
			if not samples.has(name):samples[name]=load("res://audio/tide/"+name+".wav")
	visuals=preload("res://scripts/sea_stage.gd").new()
	controller.add_child(visuals)
	visuals.setup()
func reset(g):
	end(g,true)
	bolt=null;arrow_point=.0
	blade.reset();f_down=false;charged=false;release_start=-1.
	for a in voices:
		if is_instance_valid(a):a.stop();a.queue_free()
	voices.clear()
	cooldown=[.0,.0];hit_log.clear();sound_log.clear()
	g.girl.tides.reset()
	if visuals:visuals.clear()
func quiet(value):
	for a in voices:
		if is_instance_valid(a):a.stream_paused=value
func play(g,clip,hit=false,source_id=-1,trim_db=.0):
	var owner_id=id if source_id<0 else source_id
	if owner_id==id or id==-1:sound_log.append([clip,hit,frame])
	if g.muted:return
	var a=AudioStreamPlayer.new()
	voices=voices.filter(func(v):return is_instance_valid(v))
	voices.append(a)
	g.add_child(a)
	a.stream=samples[clip]
	a.volume_db=trim_db+(-6.7 if hit else -8.1)-(.91 if owner_id==2 else .0)
	a.set_meta("from",owner_id)
	a.set_meta("serial",serial)
	if owner_id==2 and not hit:a.pitch_scale=1.043
	a.set_meta("action",not hit)
	a.finished.connect(a.queue_free)
	a.play()
func end(g,forced=false):
	if id<0:return
	if forced or (id==0 and frame<CAST_OFF) or (id==1 and frame<134.) or (id==2 and frame<298.):soften(id)
	if visuals:visuals.release(forced)
	id=-1;lock=null;binds.clear();armed=false
func tick(g,dt):
	for i in 2:cooldown[i]=maxf(.0,cooldown[i]-dt)
	if id>=0 and g.act!=NAMES[id]:end(g)
	if visuals:visuals.tick(dt)
	blade.tick(g,self,dt)
	if bolt and id!=1:advance_arrow(g,bolt.key+dt*60.*bow_rate(bolt.key))
func request(g,direction):
	if not g.free_input():return
	for j in [2,0,1]:
		if not g.buffer.has(KEYS[j]):continue
		if j==2:
			if not g.whale_ready():continue
		elif cooldown[j]>.0:continue
		if direction:g.facing=signi(int(direction))
		g.buffer.clear()
		g.action(NAMES[j])
		return
func valid(g,e):
	return is_instance_valid(e) and e.alive and g.prelude.ready(e) and not g.score.locked()
func ahead(pos:Vector3)->float:
	return (pos.x-start.x)*dir
func pick(g):
	var best=INF
	var result=null
	for e in g.enemies:
		if not valid(g,e):continue
		var dx=ahead(e.position)
		var dy=absf(e.position.y-start.y-1.24)
		var dist=dx+.47*dy
		if dx<(.0 if id!=2 else -.65) or dx>reach() or dy>3.94 or dist>best:continue
		result=e;best=dist
	return result
func begin(g,idx):
	if id>=0:end(g)
	id=idx
	serial+=1
	release_start=-1.;charged=false;release_age=.0
	dir=g.facing
	start=Vector3(g.x,g.y,0.)
	screen_width=view_span(g)
	frame=-.01
	if idx==1:arrow_point=.0
	lock=pick(g)
	aim=start+Vector3([3.11,3.22,3.31][id]*dir,1.2,0)
	if lock:aim=lock.position
	aim.z=0.
	if id==2:
		aim.x=clampf(start.x+dir*clampf(ahead(aim),1.9,7.37),g.walk_limit(),g.WALK_RIGHT)
		aim.y=maxf(0.,g.height_at(aim.x))+1.27
	binds.clear();hit_log.clear();sound_log.clear()
	local=Vector2.ZERO
	flight=.0;body_y=g.y;bend=.0
	armed=true
	g.foot_reset()
	g.guard_left=g.GUARD_SECONDS
	g.vx=0.;g.vy=0.;g.link=0.;g.grace=0.
	if id<2:cooldown[id]=COOLDOWN[id]
	else:
		g.relay.clear_cast();g.relay.residual=0.
		g.energy=maxf(.0,g.energy-g.WHALE_COST);g.inv=5.76/WHALE_RATE
		g.waves.clear();g.trail.clear_all();g.atelier.flush()
		g.artfx.elapsed=10.
	visuals.launch(self)
func root_move(g):
	var t=g.elapsed*60.
	var at=g.girl.tides.motion(id,t)
	var dq=at-local
	local=at
	flight=at.y
	if id==2:
		var ground=maxf(0.,g.height_at(clampf(g.x+dir*dq.x,g.walk_limit(),g.WALK_RIGHT)))
		body_y=lerpf(start.y,ground,smoothstep(162.,327.,t))
		g.y=body_y+at.y
		if t>51. and t<329.:g.grounded=false
	elif t<(CAST_OFF if id==0 else HITS[id][-1]):g.vy=0.
	return dir*dq.x
func follow(g,e,dt):
	if id<0 or not e.alive or e.boss or not e in binds:return false
	if id==2 and frame>=128. and frame<=298.:
		var height=.587*smoothstep(128.,166.,frame)*(1.-smoothstep(283.,296.,frame))
		e.position=e.position.lerp(aim+Vector3.UP*height,1.-exp(-dt*3.72))
		e.knock=0.;e.hit=maxf(0.,e.hit-dt*5.)
		return true
	return false
func advance_arrow(g,next_key):
	var previous=bolt.key
	bolt.key=next_key
	if previous<151.:
		bolt.tail=bolt.point
		var start_at=(bolt.origin.x-bolt.source.x)*bolt.dir
		bolt.point=lerpf(start_at+.51,bolt.distance,clampf((bolt.key-134.)/9.,.0,1.))
		bolt.point=lerpf(bolt.point,bolt.range_limit,clampf((bolt.key-143.)/8.,.0,1.))
		bolt.tip=bolt.origin+Vector3(bolt.dir,bolt.slope,.009)*(bolt.point-start_at)
		arrow_point=bolt.point
		impact(g,0,bolt)
	for j in [1,2]:
		if previous<HITS[1][j] and bolt.key>=HITS[1][j]:impact(g,j,bolt)
	bolt.caught=false
	for enemy in bolt.struck:
		if valid(g,enemy):
			bolt.mark=enemy.position;bolt.caught=true
			break
	if bolt.key>=175.:bolt=null

func impact(g,j,shot=null):
	var which=1 if shot else 2
	var side=shot.dir if shot else dir
	var full=shot!=null and shot.full
	var landed=false
	var seen=shot.cues if shot else hit_log
	for e in g.enemies:
		if not valid(g,e):continue
		if shot:
			if not shot.sweep(e,j):continue
			if not e in shot.struck:shot.struck.append(e)
		elif absf(e.position.x-aim.x)>([3.68,4.04,4.35,5.1][j]+(.58 if e.boss else .0)) or absf(e.position.y-aim.y)>=4.8:continue
		var pos=e.position-Vector3(side*.071,.0,-.087)
		if id==which and e not in binds:binds.append(e)
		if not landed:
			if j not in seen:
				play(g,CONTACT[which][j],true,which)
				seen.append(j)
				if shot and id==which:hit_log.append(j)
			landed=true
		var heavy=j==HITS[which].size()-1 or (which==2 and j==2) or (which==1 and j==0)
		var dmg=FULL_ARROW[j] if full else DAMAGE[which][j]
		if which==2 and j<3 and e.boss:dmg=minf(dmg,maxf(0.,e.hp-1.))
		g.strike(e,dmg,side*(1.95 if heavy else .67),heavy,pos,3,false,NAMES[which],j)
		visuals.burst(pos,which,j,heavy,side,full)
		if full:g.shake=maxf(g.shake,.077 if j==0 else .046)
		if which==2 and j<3 and e.alive and not e.boss:e.knock=.0
	if landed:
		g.shake=maxf(g.shake,(.104 if j>=2 else .044) if which==2 else (.058 if j==2 else .027))
		g.pulse.light_color=Color(HUE[which])
		g.pulse.light_energy=[5.42,2.78,4.16][j] if full else [3.42,1.86,2.76][j] if shot else 2.15
		if full:g.hall.bounce=Vector3(g.pulse.position.x,.43,[1.16,.57,.92][j])
		if which==2 and j>=2:g.hall.ripple(aim.x)
func note(g,dt):
	if id<0:return
	var prev=frame
	frame=g.elapsed*60.
	if id==0:
		visuals.pose(g,self)
		if prev<8. and frame>=8.:play(g,"unwind")
		if prev<CAST_OFF and frame>=CAST_OFF:
			g.spent=true
			play(g,"outward")
			blade.throw_from(g,self,visuals.A)
		return
	if id==1:
		if prev<134.:
			if not valid(g,lock) or ahead(lock.position)<0. or ahead(lock.position)>reach() or charged:
				lock=pick(g)
			aim=lock.position if valid(g,lock) else start+Vector3(3.22*dir,1.2,0.)
			bend=clampf((aim.y-visuals.lip.y)/maxf(.71,ahead(aim)-ahead(visuals.lip)),-.398,.72)
		if prev<134. and frame>=134.:bolt=Arrow.new(self)
		if bolt:advance_arrow(g,frame)
	else:
		if prev<55. and frame>=55.:g.hall.ripple(g.x)
		if prev<298. and frame>=298.:
			g.hall.ripple(aim.x);g.hall.bounce=Vector3(aim.x,1.,1.2)
		if prev<329. and frame>=329.:g.hall.ripple(g.x)
	for cue in CAST[id]:
		if prev<cue[0] and frame>=cue[0]:
			if id==1 and cue[1]=="draw" and release_start>=.0:continue
			if id==1 and cue[1]=="loose":soften(1)
			play(g,cue[1])
	if id==2:
		for i in HITS[id].size():
			if prev<HITS[id][i] and frame>=HITS[id][i]:impact(g,i)
	visuals.pose(g,self)
func camera(g,cam):
	if id<=0:return
	var q=frame
	var span=clampf(ahead(aim),1.,8.56)
	var strength=smoothstep(.0,42.,q)*(1.-smoothstep(HITS[id][-1],float([165,212,372][id]),q))
	if id==1 and release_start>=.0:strength*=smoothstep(.0,1.02,release_start)
	var m=start.x+dir*span*.416
	var z=cam.position.z
	if id==1:z+=maxf(0.,span-5.)*.56-1.37*(1.-smoothstep(125.,139.,q))*(1. if release_start<.0 else clampf(release_start*1.5,.0,1.))
	else:
		var widen=smoothstep(58.,170.,q)
		z=lerpf(13.89,19.23+maxf(0.,span-4.)*.72,widen)-1.12*smoothstep(268.,294.,q)
		cam.position.y=lerpf(cam.position.y,body_y+z*.18+.38*widen,strength)
	cam.position.x=lerpf(cam.position.x,m,strength*(.47 if id<2 else .85))
	cam.position.z=lerpf(cam.position.z,z,strength)
