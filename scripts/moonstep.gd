extends RefCounted
# U is two distinct attacks. World travel follows a separate scalar curve.
# The second pivot is deliberately in world space under the ball of the foot.
const K=preload("res://scripts/phrase.gd")
const CHAIN=1.77
const CD=8.0
const GATE=.790
const PLANTED=.682
const DRIVE=.117
var second=false
var start=.0
var previous=.0
var side=1
var nudge=0.
var visited=[]
var launch={}
var runs=0
var queued=false
var in_air=false
func reset():
	start=.0;previous=.0;second=false;queued=false;side=1;nudge=.0
	visited.clear();launch.clear();runs=0
func remaining(g):return clampf(g.vault_cd-CD+CHAIN,.0,CHAIN)
func ready(g):
	return queued and remaining(g)>.0 and (g.act!="vault" or g.elapsed>=GATE)
func link_now(g):
	return g.act=="vault" and queued and g.elapsed>=PLANTED and remaining(g)>.0
func begin(g,direct=false):
	second=queued and remaining(g)>.0
	queued=not second
	start=g.x;previous=g.x;side=g.facing;visited=[];nudge=.0
	in_air=not g.grounded
	g.girl.dance.stage_b=second
	g.girl.dance.u_swap=.0
	g.girl.dance.u_join=direct and second
	if direct and second:
		g.elapsed=DRIVE
		g.hall.gust=Vector4(g.x,g.y+.435,.468,side)
		if not in_air:
			g.hall.ripple(start)
	g.trail.reprise=second
	# A cancel into U trades the preceding move's protection for distance.
	g.vault_cd=CD;g.inv=.0
	g.coverage["vaultB" if second else "vaultA"]=true
	g.sound("pleat",-8.,1.09,"back")
	g.vy=.0
	runs+=1
func interrupt(g):
	# Already launched enemies finish their air arc. The interrupted step
	# cannot keep moving the player or consume an already queued second U.
	queued=false
	g.buffer.erase(KEY_U)
	g.girl.dance.u_join=false
	g.trail.reprise=false

func reach(g):
	return g.DASH_LENGTH*2.*(K.RETURN_REACH if second else 1.)
func delta(g,dt,t):
	var time=minf(t,.789)
	var early=not second and g.buffer.has(KEY_U)
	if early:
		var reverse=1. if g.axis()*side<=.0 else -1.
		g.girl.dance.u_swap=move_toward(g.girl.dance.u_swap,reverse,dt*16.2)
	
	if t-dt>=.79:return .0
	var step=g.girl.ease_frames(time,K.WAY_B if second else K.WAY_A)[0]
	var target=start+reach(g)*clampf((step+4.29)/8.58,.0,1.)*side
	if not g.swirl and t>.124:
		g.swirl=true;g.hall.ripple(start)
		g.emit("spark",g.girl.position+Vector3.UP*.18,.26,"baebff",.48,-side,6)
		g.sound("breath",-9.,1.03,"back")
	if second and t>=.387 and t-dt<.387:
		var pivot_x=clampf(start+side*(4.29+K.PIVOT_OFF)*K.RETURN_REACH,g.walk_limit(),g.WALK_RIGHT)
		var p=Vector3(pivot_x,maxf(.0,g.height_at(pivot_x))+.036,.216)
		g.tides.hit(g,p,"97e5ff",.448,2.427,.38)
		g.hall.ripple(p.x,p.z)
	if t>=(.387 if second else .256) and t-dt<(.387 if second else .256):
		g.sound("settle",-9.,1.,"back");g.sound("bell",-14.,1.49,"back")
	if not g.thump and t>=(.525 if second else .347):
		g.thump=true;g.sound("spin",-8.,1.2,"back")
	var contact=.666 if not second else .699
	if t>contact and t-dt<=contact:
		var mark=Vector3(target,g.y+.06,.0)
		g.hall.ripple(target)
		g.tides.hit(g,mark,"abe9ff" if second else "b2edff",.387,1.753,.19)
		g.emit("spark",mark,.21,"d8f9ff",.48,side,7)
	return target-g.x
func sweep(g,t):
	# Test the actual segment of travel rather than a late stationary disc.
	if t<.114 or t>.790:return
	var near=minf(previous,g.x)
	var far=maxf(previous,g.x)
	for e in g.enemies:
		if not e.alive or not e.visible or not g.prelude.ready(e) or e in visited:continue
		var pos=e.position
		var delta=pos.x-clampf(pos.x,near,far)
		var along=(pos.x-start)*side
		if along<-.43 or along>reach(g)+1.04:continue
		var span=1.12 if e.boss else .89
		var center=g.y+1.33+g.girl.float_height*.771
		if absf(delta)>span or absf(pos.y-center)>(2.24 if second else 1.83):continue
		visited.append(e);g.struck.append(e)
		g.spent=true
		g.strike(e,6 if second else 5,side*(1.43 if second else 1.214),true,pos-Vector3(.22*side,.28,.0),4,true)
		if e.alive and not e.boss and e.staggered:
			launch[e]=[g.clock,pos.y,.8 if second else .747,1.97 if second else 1.656]
			e.stun=maxf(e.stun,.841 if second else .774)
			g.emit("spark",pos,.23,"bfefff",.62,side,7)
		elif e.boss:g.hall.gust=Vector4(pos.x,pos.y,.824,side)
	previous=g.x
func toss(g,e,side):
	var rise=1.82 if e.flier else 2.29
	launch[e]=[g.clock,e.position.y,.747,rise,true]
	e.stun=maxf(e.stun,.886)
	e.knock=side*2.84
	g.trail.motes.burst(e.position,1,Vector3(side*.19,1.,.04),24,.74,.87)
func lift(g,e,dt):
	if not launch.has(e):return false
	var hit=launch[e]
	var v=(g.clock-hit[0])/hit[2]
	if not e.alive or v>=1. or g.air_link.latch==e or (g.act=="rift" and g.relay.target==e):
		launch.erase(e)
		return false
	var palm=hit.size()>4
	if palm:e.hit=maxf(.0,e.hit-dt*5.4)
	var rest=maxf(.0,g.height_at(e.position.x))+(e.cruise if e.flier or (palm and g.chapter) else 1.267)
	e.position.y=lerpf(hit[1],rest,v)+4.*v*(1.-v)*hit[3]
	e.position.x+=e.knock*dt
	e.knock=move_toward(e.knock,.0,dt*5.5)
	e.stun=maxf(.0,e.stun-dt)
	return true
