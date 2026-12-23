extends RefCounted
# Chapter II only. The arrival and the vow drive the same rig as live combat.
const TOUCH=1.637
const END=5.062
const LOOK=3.128
const PRESSURE=preload("res://audio/knight/entrance_pressure.wav")
var final_pose=-1.
var final_from=[]
var planted=0
const TIME=3.582
const FLAME=.495
const SWEEP=.682
const LOW=[0.,.418,.444,1.071,.736,.441,-.165,-.244,-.521]
const LOSS=[0.,.55,.617,.882,.631,.367,-.116,-.534,-.49]
const CALL=[0.,.426,.372,.712,.632,.65,.125,-.264,.941]
const SEAL=[0.,.192,.171,.41,.863,.916,.094,-.182,1.396]
const BLAZE=[0.,.019,-.128,.68,.631,1.493,.086,-1.582,1.275]
const DEEP=[0.,.21,.033,1.28,.799,1.263,-.292,-2.746,.521]
const CUT=[0.,.172,.149,1.138,1.078,.972,-.045,-.319,.733]
const ACROSS=[0.,.321,.38,.496,.885,.569,.367,.634,-.326]
const ENDPOINT=[0.,.257,.254,.032,.26,.41,.609,2.209,-.368]
const SHEATH=[0.,.13,.116,.454,.26,.359,.326,3.368,-.468]
var playing=false
var progress=.0
var heat=.0
var flare=.0
var pivot=.0

func entry(g,e,film,dt):
	if film.ended:
		if film.time>=.0 and film.time<END+.36:film.time+=dt
		return false
	if not e.alive or e.phase!=1 or e.born>.0 or e.state not in ["arrive","sleep"]:
		film.skip(e)
		return false
	if film.time<.0:
		# A player arriving over the gap or in an ultimate finishes that action.
		if g.x<film.WAKE or not g.grounded or g.act!="" or g.hp<=0.:return true
		g.end_mending()
		g.vx=.0;g.vy=.0;g.buffer.clear();g.waves.clear()
		g.gate_closed=true
		g.start_court_music()
		film.time=.0;film.count+=1;planted=0
		e.switch_state("arrive")
		e.dir=-1. if g.x<e.base_x else 1.
		g.facing=int(-e.dir)
		e.take.begin()
		e.take.once(g,"threshold")
		e.take.play_clip(g,g,"threshold",PRESSURE)
		playing=false;heat=.0
	film.time+=dt;e.timer=film.time
	var t=film.time
	var dist=travel(t)
	e.position=Vector3(e.base_x+e.dir*dist,e.HEIGHT,-.688-.461*(dist/-2.87))
	film.focus=1.-smoothstep(4.142,END,t)
	e.vanishing=.0
	g.inv=maxf(.631,g.inv)
	g.combat=1.;g.guard_left=g.GUARD_SECONDS
	e.take.on_beat(g,e,"stride_a",.459)
	e.take.on_beat(g,e,"stride_b",1.058)
	e.take.on_beat(g,e,"sabatons",TOUCH)
	if t>=1.824:e.take.once(g,"seize")
	# The blade stays low. A second catch of the gauntlet answers the footfall.
	if t>=2.451:e.take.once(g,"temper")
	if t>=LOOK and t-dt<LOOK:
		g.hall.gust=Vector4(e.position.x,1.32,1.59,e.dir)
		g.hall.ripple(e.position.x+.47*e.dir)
	e.animate(g.clock,dt)
	while planted<3 and t>=[.459,1.058,TOUCH][planted]:
		var lead=planted!=1
		var i=1 if (lead and e.dir>0.) or (not lead and e.dir<0.) else 0
		var pos=e.motor.shoe[i].global_position
		pos.y=.036
		g.hall.ripple(pos.x)
		g.trail.rime.break_water(pos,Vector3(e.dir,.213,.015),.0,13 if planted<2 else 27,g.trail.time)
		g.emit("drop",pos,.301,"ffd9a0",.387 if planted<2 else .723,e.dir,9)
		if planted==2:
			g.emit("dust",pos,.619,"a07860",.831,-e.dir,16)
			g.hall.gust=Vector4(pos.x,1.077,.852,e.dir)
			g.shake=maxf(g.shake,.035)
		planted+=1
	e.spray.update_sweep(dt,e.paddle.global_position,e.tip(),false,e.phase,e.dir)
	if t>=END:
		film.struck=true;film.ended=true;e.born=1.;e.switch_state("seek")
		g.buffer.clear()
	return true

func travel(t):
	# The hips glide over three stationary support points. Negative X is the
	# approach in the knight's own frame. The last step has a small overshoot.
	var a=clampf(t/1.776,.0,1.)
	var u=(a-sin(TAU*a)*.041)
	return -2.87*(1.-u)+.049*sin(PI*smoothstep(1.539,1.984,t))

func arrival_foot(e,front):
	var t=e.timer
	var stride=smoothstep(.014,.459,t)
	var close=smoothstep(1.073,TOUCH,t)
	var swing=smoothstep(.473,1.058,t)
	var world=lerpf(lerpf(-2.94,-1.68,stride),e.LEAD_REST,close) if front else lerpf(-3.46,-e.TRAIL_REST,swing)
	var start=world-e.dir*(e.position.x-e.base_x)/e.STATURE
	var u=(stride if t<1. else close) if front else swing
	# The lateral offset cancels the slight approach in depth while planted.
	var rz=lerpf(lerpf(-.707,-.548,stride),e.LEAD_DEPTH,close) if front else lerpf(-.233,e.TRAIL_DEPTH,swing)
	var z=rz-(e.position.z+.688)/e.STATURE
	var tip=.296*sin(TAU*u)
	return [Vector3(e.dir*start,.196*sin(PI*u)+.048*absf(tip),z),tip]

func arrival_pose(e,motor):
	var t=e.timer
	var walk=1.-smoothstep(1.476,1.794,t)
	var beat=TAU*(t-.429)/1.169
	var p=motor.WAIT.duplicate()
	var step=sin(PI*smoothstep(1.538,1.94,t))
	var turn=smoothstep(1.617,2.209,t)
	p[1]+=(-.022+.034*cos(beat*2.))*walk+.108*step
	p[2]+=.076*walk+.105*step+.024*sin(PI*turn)
	p[3]=lerpf(1.265+.181*cos(beat)*walk,.696,turn)+.088*smoothstep(2.213,2.871,t)
	p[4]+=.147*sin(beat-.43)*walk+.117*sin(PI*turn)
	p[5]+=.074*cos(beat)*walk+.09*sin(PI*turn)
	p[6]+=.157*walk-.119*step
	p[7]+=.151*sin(beat-.552)*walk
	p[8]+=.091*walk*sin(beat-.86)
	# Shift weight from the rear boot. The blade trails the wrist and
	# settles several frames later, without changing the combat stance.
	var brace=smoothstep(2.075,2.538,t)*(1.-smoothstep(2.727,3.685,t))
	var wrist=smoothstep(2.24,2.588,t)*(1.-smoothstep(2.658,3.336,t))
	var weight=smoothstep(2.56,2.91,t)*(1.-smoothstep(2.97,3.814,t))
	p[1]+=.049*brace
	p[2]+=.062*brace-.024*weight
	p[3]-=.143*brace
	p[4]+=.138*wrist
	p[5]+=.174*wrist
	p[6]-=.065*brace
	p[7]+=.241*weight
	p[8]+=.091*weight
	# First compress over the planted front foot, then lead with the breastplate.
	# The forearm and greatsword counter-rotate and come to rest after it.
	var gather=smoothstep(2.422,2.98,t)*(1.-smoothstep(3.025,3.291,t))
	var drive=smoothstep(2.993,3.224,t)*(1.-smoothstep(3.718,4.764,t))
	var lag=smoothstep(3.096,3.406,t)*(1.-smoothstep(3.91,4.904,t))
	var fall=smoothstep(3.427,3.938,t)*(1.-smoothstep(4.024,4.897,t))
	p[1]+=.072*gather-.031*drive+.029*fall
	p[2]+=.069*gather-.084*drive+.054*fall
	p[3]+=.126*gather-.285*drive+.086*fall
	p[4]+=.092*gather-.187*lag+.049*fall
	p[5]+=.097*gather+.154*drive-.102*lag
	p[6]-=.093*gather-.142*lag
	p[7]+=.268*gather-.312*lag+.11*fall
	p[8]+=.056*gather+.121*lag-.044*fall
	p[3]=lerpf(p[3],motor.WAIT[3],smoothstep(4.031,4.93,t))
	return p

func oath_pose(motor,entry_pose):
	var t=progress
	var keys=[[.0,entry_pose],[.127,LOW],[.203,LOSS],[.313,CALL],[.417,SEAL],[.461,SEAL],
	 [.529,BLAZE],[.608,DEEP],[.64,DEEP],[.675,CUT],[.705,ACROSS],[.758,ENDPOINT],[.799,ENDPOINT],[.879,SHEATH],[.989,motor.WAIT]]
	for j in range(1,keys.size()):
		var hi=keys[j]
		if t>hi[0]:continue
		var lo=keys[j-1]
		var f=(t-lo[0])/(hi[0]-lo[0])
		var s=smoothstep(.0,1.,f)
		if j in [9,10]:s=f
		elif j==11:s=1.-pow(1.-f,2.)
		var p=motor.blend(lo[1],hi[1],s)
		p[1]+=.032*sin(PI*t*4.16)
		p[4]+=.034*sin(PI*t*6.02)
		p[5]-=.053*sin(PI*t*5.77)
		return p
	return motor.WAIT.duplicate()

func begin(g,e):
	playing=true
	progress=.0;heat=.0;flare=.0;pivot=.0
	e.take.begin()
	e.spray.reset()
	e.take.once(g,"temper")
	e.tremor.clear()

func rise(g,e,film,t,dt):
	progress=t
	var a=film.bump(t,.194,.397,.457,.533)
	flare=film.bump(t,.459,FLAME,.514,.593)
	heat=smoothstep(.212,.466,t)*(1.-smoothstep(.738,.982,t))
	pivot=film.bump(t,.619,.716,.781,.956)
	e.fold=a;e.ascend=flare
	e.radiance=smoothstep(.417,.532,t)
	e.fracture=.034*a+.148*flare
	e.vanishing=.0;e.timer=film.at
	e.animate(g.clock,dt)
	e.spray.update_sweep(dt,e.paddle.global_position,e.tip(),t>.638 and t<.741,2,e.dir)
	g.hall.rite=smoothstep(.398,.557,t)
	film.reverse=smoothstep(.148,.52,t)
	film.glow=.826*a+.323*flare
	if film.at>=.115:e.take.once(g,"kindle")
	if film.at>=TIME*FLAME-.126:e.take.once(g,"brand")
	if film.at>=TIME*SWEEP-.156:e.take.once(g,"finish")
	if t>=FLAME and film.chime==0:
		film.chime=1
		g.shake=maxf(g.shake,.111);g.burst=.445;g.shock=.14
		var hilt=e.paddle.global_position
		g.emit("spark",hilt,.48,"ffcb92",2.375,e.dir,24)
		g.emit("mist",e.gem.global_position,.714,"b93721",2.069,-e.dir,17)
		g.hall.bounce=Vector3(e.position.x,.794,1.525)
		g.hall.ripple(e.position.x)
	if t>=SWEEP and film.chime==1:
		film.chime=2
		g.shake=maxf(g.shake,.093)
		g.hall.ripple(e.position.x+e.dir*1.3)
		g.emit("shard",e.tip(),.611,"ffc587",1.656,e.dir,16)
		g.trail.rime.break_water(Vector3(e.position.x,.04,-.071),Vector3(e.dir,.421,.018),.0,62,g.trail.time)
	g.hall.gust=Vector4(e.position.x,1.328,.236*a+1.656*flare+1.983*pivot,e.dir)
	if t>=1.:
		playing=false;heat=.0;flare=.0;pivot=.0
		e.spray.reset()

func enter_lens(g,e,cam,film):
	var t=film.time
	var tilt=smoothstep(.51,1.981,t)
	var meet=smoothstep(1.555,2.137,t)
	var push=smoothstep(2.029,3.302,t)
	var gaze=smoothstep(2.951,3.251,t)
	var draw=smoothstep(3.628,4.927,t)
	var pressure=push*(1.-draw)
	var feet=Vector3(e.position.x-.774*e.dir,.716,e.position.z-.086)
	var eyes=e.mask.global_position+Vector3(.284*e.dir,-.314,.027)
	var aim=feet.lerp(eyes,tilt)
	aim+=Vector3(.112*e.dir,.163,.06)*pressure
	aim=aim.lerp(Vector3(lerpf(e.position.x,g.x,.421),2.104,-.37),draw)
	var dist=5.266+.943*tilt-1.047*meet-2.356*push-.264*gaze
	dist=lerpf(dist,16.25,draw)
	var roll=e.dir*(.024*sin(PI*tilt)-.017*sin(PI*push))*(1.-draw)
	var yaw=e.dir*(-.195+.501*tilt+.286*push+.114*gaze)*(1.-draw)
	var pitch=.081+.09*tilt+.051*pressure-.192*draw
	# A short vertical kick on heel contact, a forward surge when he locks on.
	var heel=maxf(.0,t-TOUCH)
	var slam=maxf(.0,t-LOOK)
	aim.y+=.102*sin(heel*49.)*exp(-heel*11.)-.045*sin(slam*47.)*exp(-12.*slam)
	dist-=.216*sin(slam*18.)*exp(-slam*7.42)
	g.dream.lens(cam,aim,yaw,pitch,roll,dist,film.focus)

func airborne_ash(n,e,t):
	var strength=n.gate(t,.252,1.722,4.023,4.819)
	var gust=smoothstep(2.984,3.422,t)
	if strength<.004:return
	# Cinders follow different depth planes, with a horizontal gust on the
	# change of stance. Keep the eye slit, hand and sword readable.
	for i in 72:
		var seed1=n.rand01(i*31.63+.19)
		var life=fposmod(t*(.198+.177*seed1)+n.rand01(i*9.041+.243),1.)
		var wing=-1. if i%2 else 1.
		var size=n.rand01(i*1.873)
		var h=n.rand01(i*17.921+.71)
		var stride=(.322+2.22*h)*wing+.303*sin(6.*life+i)+e.dir*(.781*gust+h*.43)
		var z=-1.208+2.586*seed1
		var pos=e.position+Vector3(stride,-1.51+life*4.351,z)
		var stream=Vector3(.013*sin(i*2.+life*7.)+.043*e.dir*gust,.019+.048*size,.0)
		var a=strength*sin(life*PI)*(.38+.54*size)
		if z>.0:a*=smoothstep(.268,.634,absf(stride))
		var col=Color(1.55,.588,.196) if h>.58 else Color(.986,.158,.047)
		n.thread(pos-stream,pos,.006+.009*h,col,a,.021,.99)
		if size>.706:n.glow(pos,.064+.056*size,.06+.05*size,col,a*.29)
func direct(g,e,cam,film):
	var t=progress
	var close=film.bump(t,.044,.294,.428,.542)
	var cut=film.bump(t,.506,.589,.774,.969)
	var target=e.mask.global_position.lerp(e.paddle.global_position,.342)
	var duo=g.girl.cranium.global_position.lerp(e.gem.global_position,.614)
	var look=duo.lerp(target+Vector3(e.dir*.28,.098,.0),close).lerp(e.position+Vector3(e.dir*.513,.691,.0),cut)
	var yaw=e.dir*(.077+.139*close-.218*cut+.118*pivot)
	var pitch=-.014+.087*close+.127*cut
	var roll=e.dir*(.037*close-.049*cut+.046*pivot)
	var dist=13.7-7.04*close+1.61*cut+.92*flare
	g.dream.lens(cam,look,yaw,pitch,roll,dist,film.bump(t,.0,.147,.844,.996))

func embers(n,e,t,rise):
	var base=Vector3(e.position.x,.073,e.position.z)
	var flame=Color(1.386,.256,.057)
	var edge=Color(1.855,.884,.352)
	var rim=Color(1.365,.508,.176)
	var life=1. if rise else .294
	var t0=FLAME if rise else TOUCH
	var age=(t-t0)*(TIME if rise else 1.)
	if rise and age>-.01 and age<1.197:
		# Fast, non-concentric rings of broken light, low over the paving.
		for j in 47:
			var v=clampf((age-.153*n.rand01(1.221*j))/(.384+.691*n.rand01(41.738+j*31.)),.0,1.)
			if v<=.0 or v>=1.:continue
			var k=(1.-v)*smoothstep(.0,.074,v)
			var d=n.rand01(413.+j*3.17)
			var angle=j*2.401+d*.31
			var r=(.41+(4.153+d*2.11)*(1.-pow(1.-v,3.)))*life
			var a=base+Vector3(cos(angle)*r,.071*(1.-v),sin(angle)*r*.4)
			var b=base+Vector3(cos(angle+.166)*r,.073*(1.-v),sin(angle+.166)*r*.4)
			n.thread(a,b,.006+.013*d,rim if d>.23 else edge,k*.829,.964,.013)
	if age>-.27 and age<1.791:
		for j in (114 if rise else 16):
			var w=n.rand01(j*3.11+.317)
			var k=n.rand01(j*.944+1.35)
			var v=clampf((age+.104*k-.337*w)/(.368+1.097*n.rand01(j*3.416+.028)),.0,1.)
			if v<=.0 or v>=1.:continue
			var side=-1. if j%2 else 1.
			var x=(.337+(.72+4.42*k)*(1.-pow(1.-v,2.631)))*side*life
			var y=(.271+sin(PI*v)*(.31+3.01*w*w)+v*.32)*life
			var p=base+Vector3(x,y,(k-.62)*2.51+.26*sin(v*8.+j))
			var power=(1.-v)*smoothstep(.0,.092,v)
			n.gem(p,.058-.023*v,.01+.013*w,edge if k>.762 else flame,power,side*(1.44-v*2.56))
			if j%8==0:n.glow(p,.144,.136,flame,power*.231)
	if not rise:
		airborne_ash(n,e,t)
		# A few sparks roll along the real, receding cutting edge.
		if t>2.217 and t<3.312:
			var fracture=n.gate(t,2.217,2.574,2.724,3.312)
			var lead=smoothstep(2.32,3.116,t)
			var point=e.paddle.global_position.lerp(e.tip(),.16+.816*lead)
			n.glow(point,.241,.197,rim,.31*fracture)
			for i in 15:
				var when=n.rand01(56.33*i+.573)
				var u=clampf((t-2.399-.534*when)/.431,.0,1.)
				if u<=.0 or u>=1.:continue
				var arm=e.paddle.global_position.lerp(e.tip(),.19+.78*when)
				var d=Vector3(-.16*e.dir,.39+.218*sin(i*2.41),.17*cos(i*7.6))
				var start=arm+d*u+Vector3.UP*.16*u*(1.-u)
				n.thread(start,start+d*.105,.009,edge,sin(u*PI)*.86,.093,.991)
		return
	# The light runs from the crossguard up the real blade, obeying depth.
	var h=e.paddle.global_position
	var tip=e.tip()
	var charge=n.gate(t,.218,.382,.481,.586)
	var front=smoothstep(.253,.482,t)
	if charge>.01:
		for j in 49:
			var q=n.rand01(j*.978+.31)
			var v=fposmod(2.81*t+q,1.)
			var a=5.71*j+v*1.18
			var r=(1.-v)*2.29+.067
			var p=h.lerp(tip,.16+q*.69*front)+Vector3(sin(a)*r,cos(a)*r,-.461+r*.4*sin(1.537*a))
			n.gem(p,.056,.011,rim,charge*sin(v*PI),-a)
		var focus=h.lerp(tip,.24+.74*front)
		n.glow(focus,.398,.236,flame,.58*charge)
		n.bead(focus,.122,edge,.852*charge,1.339)
	var sweep=n.gate(t,.626,.693,.741,.876)
	if sweep>.0:
		for j in 31:
			var q=n.rand01(j*3.711+.367)
			var s=clampf((t-.669-q*.047)/(.097+.081*q),.0,1.)
			if s<=.0 or s>=1.:continue
			var p=base+Vector3(e.dir*(1.541+q+4.052*s),.091+(1.-s)*(.351+q*1.376),.164+q*1.141)
			n.thread(p-Vector3(e.dir*(.064+q*.437),-.073,.16),p,.017,edge,sin(PI*s)*sweep,.074,.928)
