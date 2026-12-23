extends RefCounted
# L is one outstanding, identifiable orb. A reflected feather, an enemy
# projectile or an expired hit can never become the return destination.
const MOVES=["warp","rift","soar"]
const WINDOW=1.
const CAST_CD=3.0
const SOAR_CD=10.0
const FLIGHT=.883
var wave=null
var stranded=false
var arrival_time=.0
var follow=null
var until=-1.
var reserved=false
var emitted_at=.0
var arrow=Vector3.ZERO
var mark=Vector3.ZERO
var start=Vector3.ZERO
var far=Vector3.ZERO
var stop=Vector3.ZERO
var dir=1
var target=null
var cooldown=.0
var beats={}
var passed=0
var normal=0
var chained=0
var dives=0
var entered=.0
var grip=Vector3.ZERO
var residual=.0
var slip_age=1.
var slip_from=Vector3.ZERO
var slip_to=Vector3.ZERO
var scar_age=3.
var scar_sign=1.
var scar=Vector3.ZERO
var shards=Vector3.ZERO
var aerial_enemy=null
# A marked cut outlives the movement. Store its original position and
# direction so a new action cannot redirect or cancel its last two beats.
var pending={}
var delivered=0
var trail=[]
# O can be steered from the rising arc until just before contact.
const STEER_ON=.404
const STEER_OFF=.757
const REACH=4.29
var original_landing=Vector3.ZERO
var landing=Vector3.ZERO
var bias=.0
var dive_steered=false
var scar_start=Vector3.ZERO
var slip_dir=1
var afterfall={}
var fall_age=2.
# V5's space fracture peaks at phase .688. Sync the effect's trigger to
# the current last damage event; keep both clocks running at normal speed.
const CUT_LEAD=.688-.619
func rift_visual(phase):
	return phase+CUT_LEAD
func set_landing():
	original_landing=stop
	landing=stop
	bias=.0
	dive_steered=false
func steer_dive(g,move,last,n):
	if n<STEER_ON or last>=.806:return
	var span=maxf(.0,minf(n,STEER_OFF)-maxf(last,STEER_ON))
	if span>0. and move:
		# Integrate the held interval, including partial ticks at either end.
		# The stick is in screen coordinates even on a left-facing cast.
		var desired=clampf(bias+move*span*g.SOAR_PATH_SECONDS*11.3,-REACH,REACH)
		var raw=clampf(original_landing.x+desired,g.walk_limit(),g.WALK_RIGHT)
		var bank=level_stop(g,raw)
		# Leave enough flight time to cross a whole broken bridge. A last
		# instant nudge against the lip must never teleport across the gap.
		if n<.675 or absf(bank-landing.x)<.58:
			bias=raw-original_landing.x
			landing=Vector3(bank,floor_at(g,bank),.0)
			dive_steered=true
	if dive_steered:
		var rate=clampf((n-last)*g.SOAR_PATH_SECONDS,0.,.05)
		var dx=landing.x-stop.x
		stop.x+=clampf(dx,-rate*14.9,rate*14.9)
		stop.y=move_toward(stop.y,landing.y,rate*3.42)
		# Stop changing the end point before the last damaging beat.
		if n>=.799:stop=landing
func clear_cast():
	wave=null;follow=null;until=-1.;reserved=false;stranded=false;arrival_time=.0;guidance=null
func reset():
	pending={};delivered=0;dive_steered=false;bias=.0
	clear_cast()
	target=null;aerial_enemy=null;cooldown=.0;residual=.0;scar_age=3.
	beats.clear();trail.clear();slip_age=1.;afterfall.clear();fall_age=2.
	passed=0;normal=0;chained=0;dives=0
func tick(g,dt):
	scar_age+=dt;slip_age+=dt;fall_age+=dt
	if fall_age>=g.duration.soar and not afterfall.is_empty():afterfall.clear()
	cooldown=maxf(.0,cooldown-dt)
	residual=maxf(.0,residual-dt)
	if g.score.locked() or g.finished or g.hp<=0:
		scar_age=3.;slip_age=1.;afterfall.clear()
		pending={}
		clear_cast()
		return
	if not pending.is_empty():finish_rift(g,(g.clock-pending.start)/g.duration.rift)
	if wave!=null and (wave[2]>FLIGHT or not g.waves.has(wave)):wave=null
	if not g.buffer.has(KEY_L):reserved=false
	if until>0. and g.wall>=until and not reserved:clear_cast()
func armed(g):
	return (until>g.wall or (reserved and g.buffer.has(KEY_L))) and not g.score.locked()
func remaining(g):
	return clampf((until-g.wall)/WINDOW,.0,1.)
func launch(g):
	clear_cast()
	wave=g.waves[-1]
	arrow=wave[0]
	bearing=Vector2(wave[1].x,wave[1].y).normalized()
	g.trail.motes.burst(arrow,5,wave[1],41,1.079,.714)
const CORRIDOR=1.13
const LOOK_AHEAD=9.2
const TURN_RATE=2.83
const BEND=.29
var bearing=Vector2.RIGHT
var guidance=null
var last_foe=Vector2.ZERO
var guided_velocity=Vector2.ZERO
func turn_toward(g,w,dt):
	# Search a short distance ahead inside the original aiming corridor.
	# Small signed angular steps keep both flight speed and free teleport.
	var v=Vector2(w[1].x,w[1].y)
	if v.length_squared()<.0001:return
	var axis=v.normalized()
	var best=99.
	var aim=axis
	var candidate=null
	var approach=.0
	for e in g.enemies:
		if not e.alive or not e.visible or not g.prelude.ready(e) or e.hp<=.0:continue
		var d=Vector2(e.position.x-w[0].x,e.position.y-w[0].y)
		var along=axis.dot(d)
		if along<=.062 or along>LOOK_AHEAD:continue
		var off=absf(axis.cross(d))
		var corridor=CORRIDOR+.35*smoothstep(4.7,8.65,along)
		if off>corridor+(.18 if e.boss else .0):continue
		if absf(bearing.angle_to(d))>.515 and guidance!=e:continue
		var cost=along+.933*off-(.44 if guidance==e else .0)
		if cost>=best:continue
		best=cost;candidate=e;aim=d;approach=along
	if candidate==null:
		guidance=null
		return
	# Track the actual flight path, including movers entering it after release.
	var current=Vector2(candidate.position.x,candidate.position.y)
	if guidance!=candidate:
		guided_velocity=Vector2.ZERO
	else:
		var measured=(current-last_foe)/maxf(.001,dt)
		guided_velocity=guided_velocity.lerp(measured.limit_length(4.),1.-exp(-17.*dt))
	last_foe=current
	guidance=candidate
	var lead=guided_velocity*minf(.12,approach/maxf(v.length(),.01))
	aim+=lead.limit_length(.215)
	var desired=clampf(bearing.angle_to(aim),-BEND,BEND)
	var rate=lerpf(TURN_RATE,.84,smoothstep(2.4,7.8,approach))
	var angle=move_toward(bearing.angle_to(axis),desired,rate*dt)
	var next=bearing.rotated(angle)*v.length()
	w[1].x=next.x
	w[1].y=next.y
func fly(g,w,dt):
	# There is no arbitrary cap above the head. Ground and map boundaries
	# still preserve the marker briefly for a downward follow-up.
	if stranded:
		if w[2]-arrival_time>.242:w[2]=FLIGHT
		return
	turn_toward(g,w,dt)
	var next=w[0]+w[1]*dt
	var bank=maxf(.0,g.height_at(next.x))
	var limit=Vector3(clampf(next.x,g.walk_limit()+.043,g.WALK_RIGHT-.043),maxf(next.y,bank+.21),next.z)
	w[0]=limit
	if not next.is_equal_approx(limit):
		arrival_time=w[2];stranded=true
		g.trail.rime.break_water(limit,w[1].normalized(),bank,34,g.trail.time)
		if next.y<bank+.22:g.hall.ripple(limit.x)
func pin(g,w,e):
	if not is_same(wave,w):return
	mark=e.position;follow=e;wave=null
	until=g.wall+WINDOW
	g.trail.motes.burst(w[0],1,w[1],58,1.23,.88,.111)
func active():
	return wave!=null
func floor_at(g,p):
	return maxf(.0,g.height_at(p))
func level_stop(g,x1):
	# The dive lands at an actual bank when there is open water below.
	var px=clampf(x1,g.walk_limit(),g.WALK_RIGHT)
	if g.height_at(px)>=.0:return px
	for j in range(1,38):
		for sign1 in [dir,-dir]:
			var v=px+.044*j*sign1
			if g.height_at(v)>=.0:return v
	return px
func entry(g):
	start=g.girl.position
	entered=g.clock
	beats.clear();trail.clear()
	aerial_enemy=null
	var combo=g.buffer.has(KEY_J)
	g.buffer.clear()
	if combo:g.buffer[KEY_J]=g.duration.rift*g.HAND_BACK.rift+.072
	g.artfx.elapsed=10.;g.link=.0
	g.vx=.0;g.vy=.0;g.landing=.0
	g.atelier.flush()
	grip=g.girl.grip
	emitted_at=g.trail.time
func command(g,move):
	if g.score.locked():return
	var ready=g.free_input()
	if g.buffer.has(KEY_L) and ready and (armed(g) or active()):
		if armed(g):
			entry(g)
			target=follow
			if target!=null and target.alive:mark=target.position
			dir=1 if mark.x>=start.x else -1
			# At the near edge of a linked dash the flyer can pass from one
			# shoulder to the other during the mark. Keep the travel direction.
			if not g.grounded and target!=null and target==g.air_link.follow and absf(mark.x-start.x)<2.11 and move*g.air_link.relay_dir>=.0 and g.air_link.relay_dir!=0:
				dir=g.air_link.relay_dir
			g.facing=dir
			var px=level_stop(g,mark.x+dir*1.568)
			# At a wall, stop just in front instead of placing both origins
			# together. The next normal can face the marked foe immediately.
			if absf(px-mark.x)<.91:px=level_stop(g,mark.x-dir*1.451)
			stop=Vector3(px,maxf(floor_at(g,px)+.636,mark.y-1.071),.0)
			far=Vector3(mark.x,maxf(mark.y-.716,stop.y+.204),.0)
			clear_cast()
			scar_age=.0;scar=mark;scar_sign=dir;scar_start=start
			g.action("rift");g.inv=maxf(g.inv,g.duration.rift*.671)
			# The projectile already scored a hit. Keep the linked flyer
			# in that hit reaction during the approach, before the first cut.
			if target!=null and target.flier and target.alive:
				g.air_link.contact(g,target)
			chained+=1
			g.sound("thread",-9.,.835,"warp")
			g.hall.ripple(start.x)
			g.tides.hit(g,start,"f1f5ff",.351,2.442,.614)
		elif active() and wave[2]>=.039:
			entry(g)
			mark=wave[0]
			dir=g.facing if absf(wave[1].x)<.01 else (1 if wave[1].x>.0 else -1)
			g.facing=dir
			var px=clampf(mark.x,g.walk_limit(),g.WALK_RIGHT)
			var py=maxf(floor_at(g,px)+.547,mark.y-.948)
			stop=Vector3(px,py,.0)
			far=stop
			g.waves.erase(wave);clear_cast()
			g.action("warp");g.inv=maxf(g.inv,g.duration.warp*.457)
			g.sound("breath",-5.,1.157,"rift")
			normal+=1;slip_age=.0;slip_from=start;slip_to=stop;slip_dir=dir
			g.tides.hit(g,start,"66e7ff",.476,2.664,.673)
			g.hall.ripple(start.x)
	elif g.buffer.has(KEY_O) and cooldown<=.0 and ready:
		entry(g)
		var e=g.nearest(g.x)
		dir=g.facing if not move else signi(int(move))
		if e and absf(e.position.x-g.x)<=5.906 and (not move or (e.position.x-g.x)*dir>-.438):
			dir=1 if e.position.x>=g.x else -1
			target=e
			mark=e.position
		else:
			target=null
			mark=start+Vector3(dir*3.911,1.231,.0)
		g.facing=dir
		var runup=clampf((mark.x-start.x)*dir,.78,5.913)
		var x1=level_stop(g,start.x+dir*(runup-.431))
		var x2=clampf(start.x+dir*(runup+1.821),g.walk_limit(),g.WALK_RIGHT)
		stop=Vector3(x1,floor_at(g,x1),.0)
		far=Vector3(x2,maxf(start.y,stop.y)+2.491,.0)
		set_landing()
		cooldown=SOAR_CD
		g.action("soar");dives+=1
		g.sound("rise",-12.,.826,"soar");g.hall.ripple(start.x)
		g.inv=maxf(g.inv,.386)
func path(n,a):
	# The root is evaluated in world space. Animation, dissolve and the
	# particle trails read it but never translate the body sprite.
	match a:
		"warp":
			var k=smoothstep(.038,.457,n)
			return start.lerp(stop,k)+Vector3.UP*.126*sin(k*PI)
		"rift":
			var arrival=smoothstep(.032,.317,n)
			var cross=smoothstep(.312,.584,n)
			var flight=start.lerp(far,arrival).lerp(stop,cross)
			flight.y+=sin(PI*arrival)*.234
			return flight
		"soar":
			var takeoff=smoothstep(.074,.274,n)
			var cross_stage=smoothstep(.241,.498,n)
			var retreat=smoothstep(.594,.812,n)
			var near=Vector3(mark.x-dir*.763,maxf(start.y,stop.y)+.182,.0)
			var p=start.lerp(near,takeoff)
			p.x=lerpf(p.x,far.x,cross_stage)
			p.y=lerpf(p.y,far.y,smoothstep(.229,.506,n))
			p.y+=.236*window(n,.426,.529,.605,.811)
			var hook=far+Vector3(dir*.22,.449,.0)
			var curl=stop+Vector3(dir*.123,1.654,.0)
			return p.bezier_interpolate(hook,curl,stop,retreat)
	return stop
func window(t,a,b,c,d):return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))
func capture(g,a,n):
	if a=="rift":scar_age=g.elapsed
	if a=="warp":slip_age=g.elapsed
	var p=g.girl.grip
	var waist=g.girl.stem.global_position
	if trail.is_empty() or (trail[-1][0].distance_squared_to(waist)>.0017 or (n-trail[-1][1])>.026):
		trail.append([waist,n,p])
	if trail.size()>141:trail.pop_front()
	var v=g.trail.motes
	if n<.19 and not beats.has(-1):
		beats[-1]=1
		v.burst(start+Vector3.UP*.693,5,Vector3(-dir,.34,.0),53,.682,.79,.069)
		g.emit("drop",start,.34,"b1fbee",1.092,-dir,13)
	if a=="warp":
		if n>.204 and not beats.has(0):
			beats[0]=1
			g.sound("cast",-10.,1.58,"warp")
			g.emit("mist",start,.31,"88dcff",1.32,-dir,9)
		if n>.431 and not beats.has(1):
			beats[1]=1
			v.burst(stop+Vector3.UP*.796,5,Vector3(dir,.81,.0),103,.883,.791,.079)
			g.sound("bell",-11.,1.791,"warp")
			g.hall.bounce=Vector3(stop.x,.0,1.09)
			g.pulse.position=stop+Vector3.UP*.6
			g.pulse.light_color=Color("64eaff");g.pulse.light_energy=3.94
			g.shake=maxf(g.shake,.024)
			g.tides.hit(g,stop,"7dfff2",.579,3.682,.924)
			if stop.y<=g.height_at(stop.x)+.78:
				g.hall.ripple(stop.x)
				g.emit("drop",stop,.447,"94e9ff",1.162,dir,22)
				g.emit("ground",stop,.482,"c0faff",1.39,dir)
		if n>.16 and n<.61:
			g.trail.rime.foam(grip,p,grip-Vector3.UP*.552,waist,.78,.59,floor_at(g,p.x),emitted_at,g.trail.time,false,0,.58)
	elif a=="rift":
		if n>.115 and n<.513:
			g.trail.rime.foam(grip,p,grip-Vector3.UP*.552,waist,.78,.59,floor_at(g,p.x),emitted_at,g.trail.time,false,1,.58)
		if n>.16 and not beats.has(-2):
			beats[-2]=1
			g.sound("spin",-8.,1.347,"rift")
		if n>.275 and not beats.has(0):
			g.sound("glass",-11.4,1.,"rift");connect_beat(g,0,1,.0)
		if n>.431 and not beats.has(1):connect_beat(g,1,1,.0)
		if n>=g.HAND_BACK.rift and not beats.has(2):
			beats[2]=1
			pending={"mark":mark,"target":target,"dir":dir,"stop":stop,"start":g.clock-g.elapsed,"hit":false}
			finish_rift(g,n)
	else:
		if n>.128 and n<.822:
			g.trail.rime.foam(grip,p,grip-Vector3.UP*.552,waist,.78,1.07,floor_at(g,p.x),emitted_at,g.trail.time,true,1)
		if n>.112 and not beats.has(-2):
			beats[-2]=1;g.sound("airfoil",-.5,1.,"soar")
		if n>.246 and not beats.has(0):
			connect_beat(g,0,1,.0)
			g.hall.ripple(g.x)
			g.tides.hit(g,g.girl.position,"f7faff",.625,3.062,.791)
			g.emit("drop",g.girl.position,.404,"f1f6ff",1.591,-dir,23)
		if n>.426 and not beats.has(1):
			connect_beat(g,1,1,.0)
		if n>.574 and not beats.has(2):
			connect_beat(g,2,1,.0)
		if n>.677 and not beats.has(-4):
			beats[-4]=1;g.sound("rise",-10.8,.679,"fall")
			g.inv=maxf(g.inv,.237)
		if n>.801 and not beats.has(3):
			connect_beat(g,3,3,2.622)
			# Leaving the landing frame never cuts the splash short. Sample
			# the original dive, never the position of the follow-up attack.
			fall_age=g.elapsed
			afterfall={"dir":dir,"start":start,"mark":mark,"stop":stop,"far":far,"target":target}
			g.hall.bounce=Vector3(stop.x,.629,1.292)
			g.tides.hit(g,stop,"f3f7ff",.73,4.826,1.214)
			g.shake=maxf(g.shake,.078)
			g.hall.ripple(stop.x);g.sound("crash",-8.,1.194,"fall")
			g.trail.rime.break_water(stop,Vector3.UP,floor_at(g,stop.x),212,g.trail.time,true,1)
			v.burst(stop,4,Vector3.UP,49,1.282,.925,.138)
			g.emit("drop",stop,.52,"f2f6ff",2.1,-dir,34)
			g.emit("mist",stop,.59,"ccedff",1.94,dir,13)
			g.emit("ground",stop,.61,"ecf9ff",2.11,dir)
	grip=p;emitted_at=g.trail.time
func finish_rift(g,n):
	if n>.619 and not pending.hit:
		pending.hit=true;delivered+=1
		connect_beat(g,2,4,-1.61,pending)
		shards=pending.mark;scar=shards
		residual=.514
		g.tides.hit(g,shards,"f2f5ff",.646,4.287,1.22)
		g.sound("shatter",-9.,1.17,"rift")
		g.shake=maxf(g.shake,.024)
		g.trail.motes.burst(shards,4,Vector3.ZERO,137,1.479,1.114,.142,true)
		g.emit("ground",Vector3(shards.x,floor_at(g,shards.x),.0),.59,"eaefff",2.34,pending.dir)
		g.hall.ripple(shards.x)
	if n>.642:
		g.hall.ripple(pending.stop.x)
		g.emit("drop",pending.stop,.27,"f1f5ff",.69,pending.dir,8)
		if g.act=="rift":beats[3]=1
		pending={}
func connect_beat(g,index,damage,force,release={}):
	if release.is_empty():beats[index]=1
	if g.score.locked():return
	var air=release.is_empty() and g.act=="soar"
	var signed_dir=dir if release.is_empty() else release.dir
	var tracked=target if release.is_empty() else release.target
	for e in g.enemies:
		if not e.alive:continue
		var center=mark if release.is_empty() else release.mark
		if air:
			center=[g.girl.position+Vector3(dir*.658,.981,0.),g.girl.position+Vector3(-dir*.511,.69,0.),g.girl.position+Vector3(-dir*1.31,.33,.0),stop+Vector3.UP*.816][index]
		var box=Vector2(1.94,1.64) if air else Vector2(1.588,1.61)
		if force!=.0:box+=Vector2(.48,.356)
		if e.boss:box+=Vector2(.58,.911)
		if absf(center.x-e.position.x)>box.x or absf(center.y-e.position.y)>box.y:continue
		if not air and e==tracked:
			if release.is_empty():mark=e.position;scar=e.position
			else:release.mark=e.position
		var point=e.position.lerp(center,.222)
		var sig=signed_dir if index%2==0 else -signed_dir
		var strength=force*signed_dir if force!=.0 else sig*.124
		g.strike(e,damage,strength,force!=.0,point,([4,1,4,2] if air else [0,1,4])[index],true,"soar" if air else "rift",index)
		passed+=1
		if not air and e==tracked and e.flier and e.alive:g.air_link.contact(g,e)
		if force==.0:
			if not e.boss and e.alive and e.staggered:
				e.stun=maxf(e.stun,.328)
				if air and index==0 and e==target:
					aerial_enemy=e
					mark=e.position
		else:
			if e==aerial_enemy:aerial_enemy=null
func carry(g,e):
	if g.act!="soar" or e!=aerial_enemy or not e.alive:return false
	var t=g.elapsed/g.duration.soar
	if t>.801:return false
	var k=window(t,.244,.437,.657,.813)
	e.position.y=mark.y+1.579*k+.27*window(t,.437,.574,.613,.77)
	e.position.x=mark.x+dir*(.42*k-.265*window(t,.552,.607,.718,.796))
	e.hit=maxf(.0,e.hit-.026)
	e.knock=.0
	return true
