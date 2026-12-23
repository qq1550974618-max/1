extends RefCounted
# The parent blade and its three motes keep their own source, heading, range
# and targets even if the caster dashes, turns or starts a different ability.
const FX_SCALE=1.20
const FLIGHT_RATE=.70
const SPEED=25.8*FLIGHT_RATE
const TAIL=.154
const ICE=Color(.18,.708,.96)
const LIT=Color(.65,.981,1.)
const BLUE=Color(.202,.434,.918)
const GOLD=Color(1.,.772,.37)
const Y=Vector3.UP
const Z=Vector3.BACK
const SPLIT_COUNT=3
const CONTACT_RADIUS=.145
var source=Vector3.ZERO
var point=Vector3.ZERO
var unit=Vector3.RIGHT
var side=1
var age=-1.
var span=.0
var edge=.0
var spinning=false
var landed=[]
var flight_sound=0
var travel=.0
var lift=.0
var focus=.0
var origin_x=.0
var reach=.0
var motes=[]

class Mote:
	var index:int
	var target
	var clock=.0
	var center:Vector3
	var p:Vector3
	var history=PackedVector3Array()
	var fading=.0
	func _init(i,e,at):
		index=i
		target=e
		center=at
		p=at
		history.append(p)

func live():
	return spinning or not motes.is_empty()
func reset():
	age=-1.
	spinning=false
	motes.clear()
	landed.clear()
	flight_sound=0
func route(d):
	var high=smoothstep(.0,focus,d)
	return source+unit*d+Y*(lift*high+.156*sin(PI*d/maxf(focus,maxf(span,.01))))+Z*.09*sin(d*1.03)
func throw_from(g,s,p):
	reset()
	side=s.dir
	source=p
	source.z=.19
	origin_x=s.start.x
	reach=s.reach()
	unit=Vector3(side,0,0)
	var edge_x=g.WALK_RIGHT if side>0 else g.walk_limit()
	span=maxf(.0,minf((edge_x-source.x)*side+.4,reach-(source.x-origin_x)*side))
	var mark=s.pick(g)
	lift=.0
	focus=maxf(span*.5,1.)
	if s.valid(g,mark) and (mark.position.x-source.x)*side>-.36:
		focus=clampf((mark.position.x-source.x)*side,1.03,maxf(1.03,span))
		lift=clampf(mark.position.y-source.y,-.87*focus,.87*focus)
	else:
		lift=.16
	age=.0
	travel=.0
	spinning=true
	point=source
	edge=span/SPEED

func touch(g,s,e,index):
	if index in landed:return
	var spot=e.position+Z*.147
	landed.append(index)
	if s.id<=0:s.hit_log.append(index)
	var final=index==SPLIT_COUNT
	s.play(g,s.CONTACT[0][index],true,0,-3.5 if index in [1,2] else .0)
	g.strike(e,s.DAMAGE[0][index],side*(1.73 if final else .29),final,spot,3,false,s.NAMES[0],index)
	s.visuals.burst(spot,0,index,final,side)
	g.pulse.light_energy=maxf(g.pulse.light_energy,1.14)
	g.pulse.light_color=LIT
	g.shake=maxf(g.shake,.043 if final else .016)
func next_target(g,s,from):
	# Keep the same victim while alive. On a kill, a nearby valid target
	# within the original half-screen can inherit the unspent motes.
	var nearest=null
	var best=3.8*3.8
	for e in g.enemies:
		if not s.valid(g,e) or not e.visible:continue
		var along=(e.position.x-origin_x)*side
		if along<.0 or along>reach:continue
		var gap=from.distance_squared_to(e.position)
		if gap<best:
			nearest=e
			best=gap
	return nearest

func chase(g,s,b,dt):
	b.clock+=dt
	if b.fading>.0:
		b.fading-=dt
		return b.fading<=.0
	if not s.valid(g,b.target) or not b.target.visible:b.target=next_target(g,s,b.p)
	if (not b.target and b.clock>.176) or b.clock>.218+.115*b.index+(.862-.115*b.index)/FLIGHT_RATE:
		b.fading=.105
		return false
	var aim=b.target.position+Z*.147 if b.target else b.center
	var depart=.218+.115*b.index
	var t=b.clock
	var old=b.p
	if t<depart:
		# Three staggered arcs in an inclined plane. Their centers lag a
		# moving target, so the initial scatter never snaps to its new pose.
		b.center=b.center.lerp(aim,1.-exp(-dt*9.))
		var a=.49+b.index*TAU/3.+t*11.45
		var spread=(1.-pow(1.-minf(1.,t/.122),2.))*(1.+.11*b.index)
		# Tip the near, lower arc towards the camera. The waist guard of the
		# knight should not hide the third mote throughout the fan-out.
		var arc=unit*(1.18*cos(a))+Y*(.89*sin(a)+.21)+Z*(.62-.57*sin(a+.14))
		b.p=b.center+arc*spread
	else:
		# Bend the tangent into a live pursuit. Resolve only at contact.
		var to=aim-b.p
		var gap=to.length()
		var step=(14.+15.*smoothstep(.0,.16,t-depart))*dt*FLIGHT_RATE
		if gap<=step+CONTACT_RADIUS:
			b.p=aim
			touch(g,s,b.target,b.index+1)
			b.fading=.084
		else:
			var turn=-side*1.08*(1.-smoothstep(.0,.083,t-depart))*smoothstep(.14,.75,gap)
			b.p+=to.normalized().rotated(Z,turn)*step
	if old.distance_squared_to(b.p)>.00001:
		b.history.append(b.p)
		while b.history.size()>16:b.history.remove_at(0)
	return false

func tick(g,s,dt):
	if not live():return
	if g.score.locked() or g.hp<=.0 or g.finished or g.prelude.active():
		reset()
		return
	age+=dt
	for j in range(motes.size()-1,-1,-1):
		if chase(g,s,motes[j],dt):motes.remove_at(j)
	if not spinning:return
	var old=travel
	if landed.is_empty() and age-dt<edge:
		travel=minf(span,age*SPEED)
		point=route(travel)
		var closest=null
		var best=INF
		for e in g.enemies:
			if not s.valid(g,e) or not e.visible:continue
			var along=side*(e.position.x-origin_x)
			if along<.0 or along>reach+.0001:continue
			var ahead=side*(e.position.x-source.x)
			var pad=.67 if e.boss else .38
			if (old>0. and ahead<old-pad) or ahead>travel+pad or ahead>=best:continue
			if absf(e.position.y-route(clampf(ahead,old,travel)).y)>(1.35 if e.boss else .88):continue
			closest=e;best=ahead
		if closest:
			# The first contact spends the parent once, even in a dense pack.
			travel=clampf(best,.0,span)
			point=route(travel)
			edge=age
			var split_at=closest.position+Z*.147
			for j in SPLIT_COUNT:motes.append(Mote.new(j,closest,split_at))
			touch(g,s,closest,0)
	if flight_sound<1 and age>=minf(.127,edge):
		flight_sound=1
		s.play(g,"inward",false,0)
	if flight_sound<2 and age>=edge:
		flight_sound=2
		s.play(g,"close",false,0)
	if age>edge+TAIL:spinning=false

func draw(v):
	if not live():return
	var trail=v.air
	var rim=v.fore
	var rot=age*14.31
	if spinning:
		var strength=(1.-smoothstep(edge,edge+TAIL,age))*smoothstep(-.018,.041,age)
		var u=unit*.73+Y*.105+Z*.367*cos(rot*.56)
		var w=Y*(.671+.068*sin(rot*1.22))-unit*.25+Z*.386*sin(rot)
		rim.glow(point,.744*FX_SCALE,.591*FX_SCALE,ICE,strength*.46)
		for j in 2:
			var ph=rot+j*PI
			var r=FX_SCALE*(1. if j==0 else .746)
			rim.arc(point,u*r,w*r,ph,ph+3.91,.154*r,ICE,strength*1.56,1.,.77,30)
			rim.arc(point,u*.99*r,w*.99*r,ph+.08,ph+3.62,.031*FX_SCALE,LIT,strength*1.64)
			var tip=point+(u*cos(ph+3.39)+w*sin(ph+3.39))*r
			rim.star(tip,.086*FX_SCALE,LIT,strength,rot)
		var n=18
		for i in 4:
			var line=PackedVector3Array()
			for j in n:
				var f=float(n-1-j)/(n-1)
				var d=maxf(.0,travel-f*(3.23-.34*i)*FX_SCALE)
				var a=rot-5.282*f+PI*i*.5
				var p=route(d)+(Y*sin(a)*(.33+.17*f)+Z*cos(a)*.334)*FX_SCALE
				line.append(p)
			trail.stroke(line,(.13 if i==0 else .027)*FX_SCALE,BLUE if i==0 else LIT if i!=2 else GOLD,strength*(.91 if i<2 else .66),1. if i==0 else .0)
		for i in 17:
			var d=fposmod(i*.732+age*3.71,1.)
			var p=route(maxf(.0,travel-d*2.97*FX_SCALE))+(Y*(.69*sin(i*7.76)*d+.115*cos(i))+Z*.24)*FX_SCALE
			rim.ray(p,p+(-unit*(.059+.177*d)+Y*.059)*FX_SCALE,.017*FX_SCALE,LIT if i%4 else GOLD,strength*sin(PI*d))
	for b in motes:
		var out=clampf(b.fading/.105,.0,1.) if b.fading>.0 else 1.
		var strength=smoothstep(.0,.047,b.clock)*out
		var line=b.history
		if line.size()>=2:
			trail.stroke(line,.097*FX_SCALE,BLUE,.84*strength,1.)
			rim.stroke(line,.032*FX_SCALE,ICE,1.35*strength,.0)
			rim.stroke(line,.012*FX_SCALE,LIT,1.64*strength,.0)
		rim.glow(b.p,.32*FX_SCALE,.26*FX_SCALE,ICE,.76*strength)
		rim.star(b.p,.109*FX_SCALE,LIT,1.83*strength,side*b.clock*9.8+b.index)
		rim.star(b.p+Z*.01,.044*FX_SCALE,Color.WHITE,2.28*strength,-b.clock*7.6)
