extends "res://scripts/foil.gd"
# The clock controls both the physical contact and its visible tell.
# Knife-edge timing is avoided by sweeping the center over each substep.
const SWINGS=[1.535,2.526]
const RECORD=[.193,.64,1.103]
const ECHOES=[2.683,2.181,1.688]
const DROP=3.338
const PLUNGE=3.014
var silk=preload("res://scripts/brocade.gd").new()
var mist=preload("res://scripts/wisp.gd").new()
var weight=preload("res://scripts/regulator.gd").new()
var memories=[]
var fired={}
var pivot=Vector3.ZERO
var origin=Vector3.ZERO
var focal=.0
var side=-1.
var reflected=-1.
var return_point=Vector3.ZERO
var jewel=Vector3.ZERO
var grace=.0
var counter=false
var active=false
var release=.0
var chimes=0
var sigils=0
var parries=0
var recalls=0
var dark=Color(.72,.033,.062)
var hot=Color(1.86,.736,.192)
var brass=Color(1.383,.844,.416)
var sand=Color(1.366,.188,.264)
var iris=Color(.684,.341,1.41)
func _ready():
	super()
	material_override.render_priority=10
	add_child(mist);add_child(silk);add_child(weight)
	silk.material_override.render_priority=6
func rnd(i):return fposmod(sin(i*45.176+.461)*11948.73327,1.)
func window(t,a,b,c,d):return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))
func reset():
	chimes=0;sigils=0;parries=0;recalls=0
	grace=.0;active=false
	reset_score()
func reset_score():
	fired.clear();memories.clear();reflected=-1.;counter=false
	weight.visible=false
func at(key,t,when):
	if t<when or fired.has(key):return false
	fired[key]=true
	return true
func begin(g,e):
	reset_score()
	active=true
	origin=e.position
	focal=clampf(g.x+g.vx*.126,39.021,g.WALK_RIGHT-.257)
	side=e.dir
	pivot=g.hall.place(1.683,49./1.683,5.17)
	pivot.z+=.149
	jewel=pivot
	g.hall.gust.x=e.position.x
	e.switch_state("chant")
	e.knock=.0
	e.recovery=.694
	g.sound("bell",-7.,.633 if e.mode==5 else .466,"tower" if e.mode==5 else "rewind")
	g.sound("chain" if e.mode==5 else "rewind",-6.,1.,"tower" if e.mode==5 else "rewind")
	if e.mode==5:chimes+=1
	else:sigils+=1
func bob(t):
	var u=smoothstep(.927,2.114,t)
	var v=smoothstep(2.041,3.011,t)
	var a=side*(-1.113+2.226*(u-v))
	var x=focal+sin(a)*5.848
	var y=.829+5.848*(1.-cos(a))
	var center=Vector3(x,y,.157-.418*cos(a))
	var b=pivot+Vector3(side*1.48,1.531,5.34)
	var c=center+Vector3(-side*1.742,2.146,-1.016)
	var k=smoothstep(.049,.953,t)
	return pivot.bezier_interpolate(b,c,center,k)
func return_path(e,t):
	var k=smoothstep(.0,.471,t-reflected)
	return return_point.lerp(e.position,k)+Vector3(.0,1.923,.731)*sin(k*PI)
func reflect(g,e,t):
	reflected=t;return_point=jewel;parries+=1
	g.notify_label("截摆   ·   逆钟",.921)
	g.sound("counter",-4.,1.14,"tower")
	g.sound("bell",-6.,1.329,"tower")
	g.stop=.049;g.shake=.066;g.flash=.094
	g.trail.motes.burst(jewel,5,Vector3(-side,.726,.0),142,1.414,.947,.121)
	g.tides.hit(g,jewel,"8beaff",.599,3.072,1.11)
	g.energy=minf(g.WHALE_COST,g.energy+1.5)
	g.coverage["parry_clock"]=true
func fracture(g,e):
	active=false
	g.sound("crash",-6.,.736,"tower")
	g.hall.ripple(e.position.x)
	g.tides.hit(g,e.position,"ffb756",.924,5.173,1.17)
	g.trail.motes.burst(e.position,2,Vector3.UP,173,1.881,1.24,.117)
	g.strike(e,6,-side*1.65,true,e.position,0)
	if not g.score.locked():
		e.stun=1.387;e.switch_state("break");e.resolve=e.stun_cap;e.ward=0
		g.notify_label("钟芯击破   ·   追击",.976)
func bell(g,e,t,dt):
	var last=jewel
	var wind=window(t,.0,.792,2.632,3.194)
	e.position.x=origin.x-side*.861*wind
	e.position.y=lerpf(origin.y,2.473,wind)+wind*.231*sin(3.173*t)
	if reflected>=.0:
		jewel=return_path(e,t)
		if t>reflected+.462:fracture(g,e)
		return
	jewel=bob(t)
	for i in 2:
		var hit=SWINGS[i]
		if at(10+i,t,hit-.44):
			g.sound("spin",-9.,.537+i*.169,"tower")
			g.sound("bell",-8.,.774+i*.173,"tower")
		if at(20+i,t,hit):
			g.hall.ripple(focal)
			g.hall.bounce=Vector3(focal,1.,1.42)
			g.tides.hit(g,Vector3(focal,.47,.0),"ff822f",.699,3.656,.782)
			g.trail.motes.burst(jewel,6,Vector3(side*(1.-2.*i),.356,.0),68,1.667,.879)
			g.emit("drop",Vector3(focal,.017,.0),.455,"ffac68",1.229,side,18)
			g.sound("hit",-10.,.683,"tower")
			g.shake=maxf(g.shake,.053)
		if absf(t-hit)<.404:
			var touch=g.trail.touch(jewel,.916) if g.act!="vault" else null
			if touch==null and g.act in ["rift","soar"] and absf(g.x-jewel.x)<1.43 and absf(g.y+.97-jewel.y)<1.36:touch=jewel
			if touch!=null:
				reflect(g,e,t)
				return
			if fired.has(30+i):continue
			var p=Vector2(g.x,g.y+.784+g.girl.float_height*.79)
			var closest=Geometry2D.get_closest_point_to_segment(p,Vector2(last.x,last.y),Vector2(jewel.x,jewel.y))
			if closest.distance_to(p)<.914:
				fired[30+i]=true
				g.hurt(signf(jewel.x-last.x),0,g.foe_damage(e))
	if t>=3.177:
		e.switch_state("recover");active=false
func inscription(g,e,t):
	for j in 3:
		if at(10+j,t,RECORD[j]):
			var p=g.girl.position
			p.y=maxf(.0,g.height_at(p.x))
			memories.append(p)
			g.atelier.imprint(j,p)
			g.sound("ratchet",-6.,.86+.13*j,"tower")
			g.hall.ripple(p.x)
			g.tides.hit(g,p,"fc9464",.319,1.031,.461)
		if at(20+j,t,ECHOES[j]-.249):
			g.sound("cut",-10.,.673+j*.139,"tower")
		if at(30+j,t,ECHOES[j]):
			var p=memories[j]
			recalls+=1
			g.trail.motes.burst(p,6,Vector3.UP,84,1.468,.92,.106)
			g.hall.ripple(p.x)
			g.tides.hit(g,p,"ff7e53",.641,2.866,.752)
			g.emit("drop",p,.617,"ffa689",1.314,0,16)
			g.sound("crash",-10.,1.184-j*.157,"tower")
			g.shake=maxf(g.shake,.038)
			if absf(g.x-p.x)<.981 and g.y-p.y<2.026:g.hurt(e.dir,0,g.foe_damage(e))
	if at(40,t,2.609):
		focal=clampf(g.x+.183*g.vx,39.41,g.WALK_RIGHT-.663)
		e.dir=1. if g.x>e.position.x else -1.
		g.sound("spin",-7.,.569,"tower")
		g.sound("bell",-5.,.813,"tower")
	var rise=smoothstep(.13,1.73,t)
	var kick=smoothstep(PLUNGE,DROP,t)
	var pull=smoothstep(DROP+.116,DROP+.691,t)
	var h=origin+Vector3(-side*.417,1.687,-1.149)*rise
	h.x=lerpf(h.x,focal-e.dir*2.41,smoothstep(2.618,3.053,t))
	h.y+=.217*sin(4.81*t)*rise
	e.position=h.lerp(Vector3(focal,.912,-.128),kick)
	e.position+=Vector3(e.dir*1.617,.945,-.677)*pull
	if at(41,t,DROP-.018):
		var p=Vector3(focal,.071,.0)
		g.sound("crash",-6.,.697,"tower");g.shake=maxf(g.shake,.119)
		g.tides.hit(g,p,"ff8756",.98,6.08,1.24)
		g.trail.motes.burst(p,6,Vector3.UP,207,2.077,1.08,.191)
		g.hall.ripple(focal)
		g.hall.bounce=Vector3(focal,1.,1.811)
		for sig in [-1.,1.]:g.emit("drop",p,.681,"fba382",1.832,sig,17)
		if absf(g.x-focal)<2.01 and g.y<1.427:
			g.hurt(e.dir,0,g.foe_damage(e))
			if g.perfect_dodge_open() and g.countered:
				counter=true;g.echo=2.544
				g.coverage["reverse_clock"]=true
				g.notify_label("破晓  ·  J  反击",.926)
	if t>=DROP+.661:
		active=false
		if counter:
			e.stun=1.061;e.resolve=e.stun_cap;e.switch_state("break")
		else:e.switch_state("recover")
func tick(g,e,dt):
	active=true
	g.combat=1.;e.born=1.
	# The bell finishes forming before its first swing. The other chant
	# records all three locations before any of the echoes can discharge.
	var split=.927 if e.mode==5 else 1.265
	var prepare_dt=clampf((split-e.timer)/e.wind_speed,.0,dt)
	dt=prepare_dt*e.wind_speed+(dt-prepare_dt)*e.swing_speed
	e.timer+=dt
	var t=e.timer
	e.knock=0.;e.counter=maxf(.0,e.counter-dt)
	if e.mode==5:bell(g,e,t,dt)
	else:inscription(g,e,t)
	e.position.x=clampf(e.position.x,39.433,g.WALK_RIGHT-.674)
func palette(g,e):
	if g.chapter:return
	var stage=not g.editing and not g.score.locked() and not g.finished
	var running=stage and e.alive and e.state=="chant" and (g.act!="bloom" or g.elapsed>=g.aria.FINISH)
	active=running
	var arc=0.
	var pull=.0
	var accent=.0
	var t=e.timer
	if running:
		if e.mode==5:
			pull=window(t,.0,.93,2.611,3.174)
			arc=sin((t-.411)*PI)*.32*pull
			accent=window(t,1.369,1.533,1.55,1.798)+window(t,2.384,2.521,2.581,2.847)
			if reflected>=0.:arc-=smoothstep(.0,.45,t-reflected)
		else:
			pull=window(t,.0,.82,3.37,3.973)
			arc=-smoothstep(.0,1.16,t)+.19*smoothstep(1.43,1.76,t)+.27*smoothstep(1.94,2.27,t)+.54*smoothstep(2.441,3.363,t)
			accent=window(t,3.116,DROP,DROP+.06,DROP+.41)
		if reflected>=.0:pull*=1.-smoothstep(.29,.476,t-reflected)
	g.hall.weather_pull=pull*(2.27 if e.mode==6 else .68)
	if running and e.mode==5 and reflected<.0:
		var pressure=window(t,1.18,1.48,1.543,1.836)+window(t,2.201,2.489,2.546,2.83)
		if pressure>.036:
			g.hall.gust=Vector4(jewel.x,jewel.y,1.746*pressure,side*(1. if t<2. else -1.))
	for m in g.hall.celestial:m.set_shader_parameter("chime",Vector3(pull,arc,accent))
	for j in 3:
		var ghost=running and e.mode==6 and j<memories.size()
		var opacity=window(t,RECORD[j],RECORD[j]+.112,ECHOES[j]-.08,ECHOES[j]+.137)*(.19+.48*smoothstep(ECHOES[j]-.54,ECHOES[j]-.18,t)) if ghost else .0
		g.atelier.recall(j,opacity)
# Fine engraved links travel out of the stage clock. Every sixth link is a
# rosette. The main pendulum occupies the collision point in the action lane.
func chain_line(a,b,t,k,hand=false):
	var dir=(b-a).normalized()
	var side1=dir.cross(Vector3.BACK).normalized()
	var gap=a.distance_to(b)
	var n=clampi(int(gap/.22),9,69)
	var last=a
	var hue=ice if reflected>=.0 else brass
	for i in range(1,n+1):
		var x=i/float(n)
		var twist=sin(i*PI*.5+t*2.87)
		var p=a.lerp(b,x)
		p+=side1*sin(x*PI)*sin(7.*x-t*7.31)*(.074 if not hand else .362)
		var mid=last.lerp(p,.5)
		var w=side1*(.026+.044*absf(twist))
		var light=k*(.746+.234*cos(t*8.91+19.*x))
		if hand:
			thread(last,p,.023,hue,light,1.,1.)
			if i%4==2:gem(mid,.031,.092,hue,light,t)
		else:
			for sig in [-1.,1.]:
				thread(last,mid+sig*w,.018,hue,light,1.,1.)
				thread(mid+sig*w,p,.018,hue,light,1.,1.)
			if i%6==1:bead(p,.057,hue,k*.61,t+float(i))
		last=p
func wine_color():return Color(1.42,.036,.082)
func bell_image(g,e,t):
	var in_air=window(t,.09,.832,2.861,3.177)
	var power=window(t,.0,.264,2.748,3.171)
	var contact=.0
	for h in SWINGS:
		contact=maxf(contact,window(t,h-.384,h-.116,h+.107,h+.351))
	var quick=reflected>=.0
	var m=t-reflected if quick else .0
	if quick:power*=1.-smoothstep(.353,.47,m)
	var hero=ice if quick else hot
	var k=5 if quick else 6
	weight.pose(jewel,t,(.24+.749*in_air)*power,contact,quick)
	chain_line(pivot,jewel,t,.516*power*(1.-smoothstep(.0,.241,m)))
	var palm=e.gloves[0 if side<0 else 1][2].global_position
	var arm=clampf(1.-smoothstep(.79,1.17,t),.0,1.)*power
	if arm>.01:
		chain_line(palm,pivot,t,arm,true)
		bead(palm,.182,gold,arm,t)
	var mark=Vector3(focal,.043,.0)
	if not quick:
		var energy=(contact+.11)*power
		silk.begin(6,2.21*t)
		mist.begin(16,t*2.66)
		for i in 44:
			var u=i/43.
			var age=(1.-u)*.313
			var q=bob(t-age)
			var delta=Vector3.UP*sin(u*PI)*(.93+.29*u)
			silk.pair(q+delta*.36,q-delta*.71,u,energy)
			mist.pair(q+delta,q-delta*1.36,u,energy*.383)
		if contact>.016:
			var wet=jewel
			wet.y=.04
			mist.whirl(wet,1.931,1.166,contact*.713,6,t,.0,true)
	else:
		var b=return_point+Vector3(-side*.29,2.714,.971)
		var c=e.position+Vector3(side*.451,1.679,.211)
		silk.curve(return_point,b,c,e.position,.0,smoothstep(.0,.44,m),.68,power,5,t)
		mist.curve(return_point,b,c,e.position,.0,smoothstep(.0,.44,m),1.53,power,5,t)
	contact=maxf(contact,.67 if quick else .0)
	glow(jewel,1.719,1.433,hero,(.073+contact*.132)*power)
	mist.whirl(jewel,1.44,1.44,.527*power,k,2.81*t)
	if contact>.11:bead(jewel,.163,hero,power*contact,t*1.213)
	for i in 7:
		var a=i*2.399+5.421*t
		var q=jewel+Vector3(1.37*cos(a),1.49*sin(a),sin(i*3.713)*.491)
		if i%3==0:bead(q,.087,hero,power*.623,a)
		else:gem(q,.029,.078,brass,power*.82,a)
func rewind(g,e,t):
	var summon=window(t,.0,1.06,2.673,3.062)
	for i in 2:
		var center=e.gloves[i][2].global_position
		var a=pivot.lerp(center,.26)+Vector3((i*2.-1.)*3.56,1.78,.11)
		var b=pivot.lerp(center,.64)+Vector3(-(i*2.-1.)*2.093,-.511,1.)
		silk.curve(pivot,a,b,center,.0,1.,.221,.433*summon,2 if i==0 else 6,t*1.84)
		bead(center,.204,hot,summon,t)
	for j in memories.size():
		var mark=memories[j]+Vector3.UP*.044
		var due=ECHOES[j]
		var stage=window(t,RECORD[j],RECORD[j]+.114,due+.011,due+.369)
		if stage<.004:continue
		var charge=smoothstep(due-.612,due,t)
		var before=window(t,due-.512,due-.238,due,due+.314)
		var blast=window(t,due-.042,due+.056,due+.173,due+.565)
		var u=clampf((t-due+.113)/.501,.0,1.)
		stage*=.22+.78*before
		mist.whirl(mark,1.423,1.71,stage*.41+before*.316,6,t,.0,true,3)
		var eye=mark+Vector3.UP*(2.634-.461*charge)
		var hue=hot
		for s in [-1.,1.]:
			var d=Vector3.RIGHT*s
			var aim=mark+d*.86
			var b=mark+d*1.683+Vector3.UP*2.871
			var c=mark-d*.247+Vector3.UP*2.443
			silk.curve(aim,b,c,eye,.0,1.,.112+.16*charge,stage*.879,6,t*1.42)
			if before>.01:
				var root=eye+d*.08
				var elbow=eye+d*2.901+Vector3.UP*.614
				var hook=mark+d*1.181+Vector3.UP*.964
				silk.curve(root,elbow,hook,mark,.0,smoothstep(due-.279,due+.013,t),.539,before*.77,2,t*3.547)
			if blast>.01:
				var tip=mark+Vector3.UP*(3.372-.483*u)+d*.949
				silk.curve(mark,mark-d*1.213+Vector3.UP*.91,tip-d*1.58,tip,u*.72,clampf(u*2.763,.0,1.),.491,blast*.83,6,t*1.87)
		glow(eye,.647,.517,dark,.411*stage)
		bead(eye,.139+.119*charge,hue,stage,t)
		for k in 3-j:
			gem(eye+Vector3((k-.5*(2-j))*.163,.173,.0),.026,.063,gold,stage)
		if blast>.01:mist.whirl(mark+Vector3.UP*.543,1.627,2.381,blast,6,u*1.36,.0,false,3)
	var at=Vector3(focal,.04,.0)
	var hurt=window(t,2.643,2.887,3.398,3.744)
	if hurt>.0:
		var start1=at-Vector3(e.dir*2.167,-4.229,1.643)
		var u=smoothstep(PLUNGE,DROP,t)
		for s in [-1.,1.]:
			var b=start1+Vector3(3.634*s,1.637,.672)
			var c=at+Vector3(s*1.263,1.841,.427)
			silk.curve(start1,b,c,at,.0,u,1.139,hurt,6,t*3.191)
			mist.curve(start1,b,c,at,.0,u,1.936,hurt*.627,6,t*3.191)
	var after=window(t,DROP-.017,DROP+.056,DROP+.184,DROP+.644)
	if after>.0:
		var step=clampf((t-DROP)/.63,.0,1.)
		mist.whirl(at,1.713+4.18*sqrt(step),2.012+2.58*step,after*.96,6,t*2.17,.0,true)
		for s in [-1.,1.]:
			for j in 3:
				var tip=at+Vector3(s*(3.112+j),.314+.713*j,.67)
				var b=at+Vector3(s*.38,.23,.0)
				var c=tip+Vector3(-s*1.81,1.541-.411*j,.16)
				silk.curve(at,b,c,tip,step*.84,minf(1.,3.*step),.631-.104*j,after,6 if j!=1 else 2,t)
func flourish(e):
	var t=e.timer
	var hot1=e.position
	if e.state=="sweep":
		var phase=clampf(t/.792,.0,1.)
		for sig in [-1.,1.]:
			var tip=Vector3(e.combo+sig*(1.209+12.041*phase),.081,.0)
			var b=tip+Vector3(sig*.449,1.12,.691)
			var c=tip+Vector3(-sig*1.119,1.369,-.696)
			var d=tip+Vector3(-sig*2.732,.013,-.086)
			mist.curve(tip,b,c,d,.0,1.,1.134,.871,6,t*3.451)
			silk.curve(tip,b,c,d,.0,1.,.548,.857,2,t*3.451)
			mist.whirl(tip,2.914,.797,.83,6,2.81*t,.0,true)
	elif e.state=="dive":
		var from=Vector3(e.combo,1.633,-.441)
		var power=window(t,.0,.142,.337,.466)
		for f in [-1.,1.]:
			var b=from+Vector3(.0,2.67*f,.64)
			var c=hot1-Vector3(e.dir*1.816,1.644*f,.729)
			silk.curve(from,b,c,hot1,.0,1.,.684,power,6,2.71*t)
			mist.curve(from,b,c,hot1,.0,1.,1.244,power*.648,6,2.71*t)
func display(g,e):
	palette(g,e)
	start();silk.clear();mist.clear();weight.visible=false
	if active:
		if e.mode==5:bell_image(g,e,e.timer)
		else:rewind(g,e,e.timer)
	elif not g.chapter and e.alive and e.visible and g.act!="bloom" and not g.score.locked() and not g.editing:flourish(e)
	silk.finish();mist.finish();end()
