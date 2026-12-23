extends RefCounted
# All times are in local animation seconds. Rendering, sound and contacts use
# the same clock, including when holding a hit or slowing time.
const RATE=1.20
const DAMAGE=[.70,.70,1.40,4.90]
const DURATION=5.92
const OPENING=3.32
const RETURN=2.0916
const KISSES=[3.064,3.618,4.128]
const FINISH=4.732
const RANGE=10.8
var vows=[]
var lead
var mark=Vector3.ZERO
var notes=0
var resolved=0
var released=false
var at_land=.0
var echo=.0
var impact_time=-1.
var side=1.
# The glass at the marked target finishes breaking after control returns.
# A cancel replaces the body gesture, never replays damage, and lets the
# existing camera return to play on its original curve.
func view_time(g):
	if g.girl.gesture=="bloom":return g.girl.acting_phase*DURATION
	if not released or g.score.cue!="" or g.finished:return -1.
	var local=FINISH+(g.clock-impact_time)*RATE
	return local if local<DURATION else -1.
static func gesture(t):
	if t<=RETURN:return t/OPENING
	return .63+.37*(t-RETURN)/(DURATION-RETURN)
func reset():
	vows.clear();lead=null
	notes=0;resolved=0;released=false;echo=.0;impact_time=-1.
# Reserve the landing target in the arena. The actual three contacts are
# still gated by touchdown, as are all other attacks during the entrance.
func can_mark(g,e):
	return g.prelude.ready(e) or (e.boss and (g.prelude.active() or g.x>=g.prelude.WAKE))
func start(g):
	reset()
	lead=g.nearest(g.x)
	var sentinel=g.enemies[-1]
	if sentinel.alive and can_mark(g,sentinel) and (not lead or absf(sentinel.position.x-g.x)<absf(lead.position.x-g.x)):
		lead=sentinel
	if lead and absf(lead.position.x-g.x)<RANGE:
		var dx=lead.position.x-g.x
		if absf(dx)>.16:g.facing=signi(dx)
		mark=lead.position
	else:
		lead=null
		mark=g.girl.position+Vector3(g.facing*3.73,1.36,-.04)
	for e in g.enemies:
		if e.alive and can_mark(g,e) and absf(e.position.x-g.x)<RANGE:
			vows.append(e)
			e.knock=0.
	side=g.facing
	at_land=g.height_at(mark.x)
func note(g,d):
	var t=g.elapsed
	if t<=FINISH and lead and lead.alive:mark=lead.position
	if t>=.647 and t-d<.647:g.sound("counter",-9.,.762,"vow")
	if t>=1.517 and t-d<1.517:g.sound("bell",-6.,1.198,"vow")
	if t>=1.965 and t-d<1.965:g.sound("spin",-10.,.711,"vow")
	if t>=2.18 and t-d<2.18:g.sound("butterfly",-6.,.806,"vow")
	if t>=2.585 and t-d<2.585:g.sound("rise",-7.,.823,"vow")
	if t>=3.335 and t-d<3.335:g.sound("scarlet",-10.,1.33,"swirl")
	if t>=3.853 and t-d<3.853:g.sound("cast",-9.,1.281,"swirl")
	if t>=4.318 and t-d<4.318:g.sound("bell",-8.,1.594,"finish")
	if t>=4.529 and t-d<4.529:g.sound("spin",-6.,.876,"finish")
	if t>=5.048 and t-d<5.048:
		g.hall.ripple(g.x)
		g.emit("drop",g.girl.position,.423,"a2e0fa",1.08,g.facing,11)
		g.sound("step",-9.,.86,"finish")
	while notes<KISSES.size() and t>=KISSES[notes]:
		kiss(g,notes)
		notes+=1
	if t>=FINISH and not released:resolve(g)
	if released:echo=maxf(.0,echo-d)
func kiss(g,n):
	var sign1=g.facing*(1. if n!=1 else -1.)
	var hue=["82d8f8","bdabeb","eed3a2"][n]
	g.hall.ripple(mark.x,n*.42-.33)
	g.tides.hit(g,mark,hue,.581,3.92,.485)
	g.trail.motes.burst(mark,[0,4,2][n],Vector3(sign1,.584,.0),46,1.327,.839,.118)
	g.emit("ground",Vector3(mark.x,at_land,.0),.55,hue,1.284+.253*n,sign1)
	var heard_contact=false
	g.hall.bounce=Vector3(mark.x,.29,.783)
	g.shake=maxf(g.shake,.019+.007*n)
	g.burst=.117+.043*n
	g.center=g.ui.project(mark)/Vector2(1920,1080)
	g.pulse.position=mark+Vector3.BACK*.53
	g.pulse.light_color=Color(hue);g.pulse.light_energy=1.487
	for e in vows:
		if not e.alive or not g.prelude.ready(e):continue
		if not heard_contact:
			g.sound(g.desk.contact_clip("swirl",n),-9.,1.,"swirl")
			heard_contact=true
		e.hp=minf(e.hp,maxf(1.,e.hp-DAMAGE[n]));e.hit=.52
		g.chain+=1;g.best=maxi(g.chain,g.best);g.flow=2.46
		var p=e.position+Vector3(.0,[.146,.311,-.193][n],.174)
		g.emit("spark",p,.323,"d4eeff",.82,sign1,6)
		g.emit("shard",p,.413,"ffdfaa",.836,-sign1,4)
		resolved+=1
func resolve(g):
	impact_time=g.clock-(g.elapsed-FINISH)/RATE
	released=true;echo=.713;g.spent=true
	g.waves.clear()
	g.sound("glass",-6.,.92,"finish");g.sound("shatter",-8.7,.893,"finish");g.sound("crash",-10.,.823,"finish")
	for e in vows:
		if not e.alive or g.score.locked():continue
		g.strike(e,DAMAGE[3],signf(e.position.x-g.x)*2.61,true,e.position,3,false,"bloom",3)
		resolved+=1
	g.center=g.ui.project(mark)/Vector2(1920,1080)
	g.shake=maxf(g.shake,.047);g.slow=.0
	g.flash=.0;g.inversion=.0;g.burst=.216;g.shock=.0;g.pulse.light_energy=1.627
	g.hall.bounce=Vector3(mark.x,.17,.661)
	g.hall.ripple(mark.x,.0)
	g.tides.hit(g,mark,"9eeaff",.998,6.93,.694)
	g.emit("spark",mark,.793,"a9e1fa",1.389,0,17)
	g.emit("drop",Vector3(mark.x,at_land,.0),.674,"bcf1ff",1.438,0,14)
	g.trail.rime.break_water(mark,Vector3(g.facing,.418,.0),maxf(.0,at_land),137,g.trail.time)
	g.trail.motes.burst(mark,5,Vector3.UP,63,1.851,.794,.242)
	g.emit("shard",mark,.73,"ffdfa1",1.471,.0,12)
