extends RefCounted
# Throw once, land behind the planted sword, pull it free into the same turn.
# One and the same 3D weapon changes space at release and at the catch.
const LET_GO=.292
const PIERCING=.428
const LAND=.548
const CATCH=.624
const DRAW=.657
const RADIUS=1.74
const WAKE_EDGE=5.72
const WAVE_END=.617
const SPIN_REACH=5.40
const CUT_START=.734
const CUT_END=.973
var previous_edge=Vector3.ZERO
var previous_front=.0
var ripple_mark=.0
var hit_wave=false
var cleaving=false
const CROUCH=[0,.421,.52,1.084,.419,.311,-.498,-2.872,-.309]
const KEYS=[
 CROUCH,
 [.066,.087,.104,1.097,.36,.597,-.566,-2.67,-.246],
 [.124,.063,-.138,1.112,.16,1.158,-.54,-2.951,.557],
 [.178,.073,-.298,1.373,-.478,1.258,-.476,-2.961,.341],
 [.219,.092,-.353,1.56,-.656,1.15,-.437,-3.034,-.219],
 [.25,.16,-.173,1.576,-.351,1.394,-.527,-2.998,.589],
 [.276,.22,.19,1.212,.485,1.473,-.471,-1.718,1.404],
 [.292,.239,.444,.931,.896,1.051,-.268,-.192,.476],
 [.321,.284,.587,.668,1.053,.426,-.191,-.121,-.447],
 [.388,.33,.391,.813,.676,.068,-.197,-.182,-.84],
 [.479,.26,.257,.948,.487,.126,-.247,-.257,-1.079],
 [.524,.245,.36,1.102,.561,.255,-.376,-.248,-1.257],
 [.569,.489,.542,1.248,.59,.532,-.319,-.067,-1.56],
 [.615,.347,.456,1.213,.818,.967,-.17,-.005,-1.568],
 [.657,.254,.309,1.15,.831,1.071,-.229,-.014,-1.545],
 [.706,.097,.077,1.162,.784,1.076,-.325,-.19,-.57],
 [.759,.112,.078,1.04,.768,.954,-.341,-.06,-.143],
 [.854,.193,.148,1.16,.886,.728,-.126,.155,.151],
 [.931,.277,.371,1.306,.916,.571,-.164,.17,-.106],
 [1.,.294,.278,1.101,.689,.513,-.406,.774,-.267]
]
var mark=.0
var sent=false
var buried=false
var caught=false
var landed=false
var drawn=false
var hit_ground=false
var hit_cut=false
var airborne=false
var flight_start=Transform3D.IDENTITY
var fixed=Transform3D.IDENTITY
var last_loose=Transform3D.IDENTITY
var abort_age=1.
var previous=Vector3.ZERO
var detached=false
var last_u=.0
var sounded={}

func prepare(e):
	mark=e.target+e.dir*.935
	var axis=Vector3.DOWN
	var edge=Vector3(e.dir,0.,.12).normalized()
	fixed=Transform3D(Basis(edge,axis,edge.cross(axis)),Vector3(mark,2.171,-.725))
	sent=false;buried=false;landed=false;drawn=false;caught=false
	hit_ground=false;hit_cut=false;detached=false;airborne=false
	previous_front=.0;ripple_mark=RADIUS;hit_wave=false;cleaving=false
	last_u=.0;abort_age=1.;sounded.clear()

func locomotion(e,u):
	var a=clampf(u/LAND,.0,1.)
	# A shallow approach, then chase the throw. Velocity at liftoff is upward.
	var r=.241*smoothstep(.0,.276,u)+.759*smoothstep(.221,.555,u)
	e.position.x=lerpf(e.origin,e.target,r)
	e.position.y=e.HEIGHT+4.019*a*(1.-a)*4.01
	e.position.z=-.688-.361*sin(PI*a)

func turn(u):
	return TAU*smoothstep(.668,.949,u)

func pose(e,motor,entry):
	if e.state=="wind":
		var t=e.cadence()
		var p=motor.blend(entry,CROUCH,smoothstep(.0,.908,t))
		p[1]+=.082*sin(PI*smoothstep(.315,1.,t))
		p[3]+=.146*sin(PI*t)
		return p
	var u=e.attack_phase()
	var k=1
	while u>KEYS[k][0] and k<KEYS.size()-1:k+=1
	var lo=KEYS[k-1];var hi=KEYS[k]
	var a=KEYS[maxi(0,k-2)];var b=KEYS[mini(k+1,KEYS.size()-1)]
	var t=clampf((u-lo[0])/(hi[0]-lo[0]),.0,1.)
	var p=[u]
	for j in range(1,9):p.append(cubic_interpolate(lo[j],hi[j],a[j],b[j],t))
	var angle=turn(u)
	var v=Vector3(p[4],.0,p[6]).rotated(Vector3.UP,angle)
	p[4]=v.x;p[6]=v.z
	p[7]-=angle
	return p

func foot(e,front,u):
	var s=1. if front else -1.
	var a=clampf(u/LAND,.0,1.)
	var rise=sin(a*PI)
	var tuck=smoothstep(.037,.218,u)*(1.-smoothstep(.376,.535,u))
	var x=s*(.469+.255*smoothstep(.33,.542,u))
	var high=rise*(.207 if front else .319)+tuck*(.452 if front else .017)
	var tip=(.826 if front else 1.072)*rise
	if front:x-=.302*tuck
	else:x+=.569*tuck
	var depth=-.199*s
	# Cross in two planted half-turns. The front boot leaves second while the
	# rear boot travels around the planted toe. No ankles crossing the pelvis.
	var t=.0
	if u>=.649:
		var a1=smoothstep(.711,.843,u) if front else smoothstep(.651,.796,u)
		var a2=smoothstep(.843,.981,u) if front else smoothstep(.792,.92,u)
		t=PI*(a1+a2)
		var swing=absf(sin(t))
		var step=Vector3(x*e.dir,.0,depth).rotated(Vector3.UP,t*e.dir)
		x=step.x*e.dir*(1.-swing*.352)
		depth=step.z*(1.-swing*.254)
		high+=swing*(.199 if front else .27)
		tip+=.278*swing
	return [Vector3(x*e.dir,high,depth),tip,t*e.dir]

func pin_blade(e,u,dt):
	var blade=e.paddle
	if u<LET_GO:
		flight_start=blade.global_transform
		return
	if u>=DRAW+.066:
		detached=false
		return
	sent=true
	var held=blade.global_transform
	var pose_world=fixed
	if u<PIERCING:
		var t=(u-LET_GO)/(PIERCING-LET_GO)
		var path=flight_start.origin.lerp(fixed.origin,t)
		path.y+=1.234*4.*t*(1.-t)
		path.z+=.481*sin(PI*t)
		var orient=flight_start.basis.orthonormalized().slerp(fixed.basis,smoothstep(.0,.745,t))
		pose_world=Transform3D(orient,path)
	elif u>DRAW:
		pose_world=Transform3D(fixed.basis.slerp(held.basis.orthonormalized(),smoothstep(DRAW,DRAW+.066,u)),fixed.origin.lerp(held.origin,smoothstep(DRAW,DRAW+.066,u)))
	blade.global_transform=Transform3D(pose_world.basis.scaled(Vector3.ONE*e.STATURE),pose_world.origin)
	detached=u<CATCH
	last_loose=blade.global_transform
	abort_age=.0

func interrupted(e,dt):
	if not detached:return
	abort_age+=dt
	var f=smoothstep(.0,.187,abort_age)
	var dest=e.paddle.global_transform
	var p=last_loose.origin.lerp(dest.origin,f)
	p.y+=.381*sin(PI*f)
	e.paddle.global_transform=Transform3D(last_loose.basis.orthonormalized().slerp(dest.basis.orthonormalized(),f).scaled(Vector3.ONE*e.STATURE),p)
	if f>=1.:detached=false

func front(u):
	var q=clampf((u-PIERCING)/(WAVE_END-PIERCING),.0,1.)
	return RADIUS+(WAKE_EDGE-RADIUS)*(1.-pow(1.-q,1.32))

func wave(g,e,u):
	var right=front(u)
	var gap=absf(g.x-mark)
	var side=signf(g.x-mark) if gap>.01 else e.dir
	# Hit only the crest that crossed this step. Jumping over it or
	# i-framing its passage cannot be punished later by the fading wake.
	if not hit_ground and gap<=right+.06 and gap>=previous_front-.41:
		var core=gap<=RADIUS
		var height=1.22 if core else .886-.136*smoothstep(RADIUS,WAKE_EDGE,right)
		if g.y<height:
			hit_ground=true;hit_wave=not core
			e.hit_player(g,2 if core else 1,side)
	while ripple_mark<=right:
		for facing in [-1.,1.]:
			var px=mark+facing*ripple_mark
			if px<36.7 or px>g.WALK_RIGHT:continue
			var spot=Vector3(px,.063,-.12+.116*sin(7.*px))
			g.hall.ripple(px)
			g.trail.rime.break_water(spot,Vector3(facing,.711,.08),.0,9,g.trail.time)
			g.emit("shard",spot,.381,"ffd19c",.687,facing,3)
			g.emit("mist",spot,.27,"df8650",.839,facing,2)
		ripple_mark+=.538
	previous_front=right

func spin_edge(e,head):
	# The projecting crescent shares the blade's changing azimuth, including
	# the far half of its turn. Only its outer lip drops toward waist height.
	var spoke=head-e.position
	spoke.y=.0
	var edge=e.position+spoke.normalized()*SPIN_REACH
	edge.y=clampf(.488+.399*head.y,.74,1.572)
	return edge

func sweep(g,e,dt,h,head,active):
	var u=e.attack_phase()
	var cut=active and u>=CUT_START and u<CUT_END
	var edge=spin_edge(e,head) if cut else head
	if active:
		if not airborne:
			airborne=true
			e.crash(g,e.origin,.442,false)
		if u>=PIERCING and not buried:
			buried=true
			e.crash(g,mark,.917,false)
			g.hall.gust=Vector4(mark,.381,1.379,e.dir)
			g.emit("spark",Vector3(mark,.173,-.42),.29,"ffd697",1.54,e.dir,27)
		if u>=LAND and not landed:
			landed=true
			e.crash(g,e.target,.489,false)
		if u>=CATCH:caught=true
		if u>DRAW and not drawn:
			drawn=true
			g.emit("shard",Vector3(mark,.122,-.42),.35,"ffa461",1.43,e.dir,13)
			g.hall.ripple(mark)
		# Impact, falling steel and propagating wake share a single damage slot.
		if not hit_ground and not buried and u>.355 and absf(g.x-mark)<RADIUS+.295 and e.connects(g,e.prev_grip,e.previous,h,head):
			hit_ground=true;e.hit_player(g,2)
		if buried and last_u<WAVE_END:wave(g,e,u)
		if cut:
			var previous_lip=previous_edge if cleaving else edge
			var contact=e.connects(g,e.prev_grip,previous_lip,h,edge)
			if not hit_cut and (contact or e.connects(g,e.prev_grip,e.previous,h,head)):
				hit_cut=true
				e.hit_player(g,1,signf(g.x-e.position.x))
			if cleaving and (edge-previous_edge).length()>.475:
				g.trail.motes.burst(edge,2,(edge-previous_edge).normalized(),3,.338,.59,.032)
			previous_edge=edge
		if u>=.798 and last_u<.798:
			g.hall.gust=Vector4(e.position.x,.633,1.741,e.dir)
			g.trail.rime.break_water(Vector3(e.position.x,.063,-.23),Vector3(e.dir,.627,.034),.0,41,g.trail.time)
		last_u=u
	var glint=active and ((u>.106 and u<.216) or (u>.244 and u<PIERCING) or cut)
	cleaving=cut
	e.spray.update_sweep(dt,h,edge,glint,e.phase,e.dir)
	if active and buried and u<WAVE_END+.059:
		e.spray.fault(mark,front(u),(u-PIERCING)/(WAVE_END-PIERCING),e.phase)

func camera(g,e,cam):
	if e.state!="cleave" or g.act=="bloom" or g.editing or g.score.locked():return
	var u=e.attack_phase()
	var widen=smoothstep(.0,.121,u)*(1.-smoothstep(.435,.671,u))
	var eye=clampf((e.position.x+mark+g.x)/3.,g.x-4.23,g.x+4.23)
	cam.position=cam.position.lerp(Vector3(eye,maxf(4.013,g.y*.47+3.61),maxf(23.46,cam.position.z)),widen*.87)
