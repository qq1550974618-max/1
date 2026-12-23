extends RefCounted
# One attempt runs from the first controllable frame to the last hit,
# regardless of the time scale applied by combat effects.
const TARGET=60.0
const BONUS_LIMIT=7.0
const WEIGHTS=[50.,35.,7.,8.]
var seconds=0.0
var wounds=0.0
var result={}
var last={}
var dismissed=false
var presented=false

func dismiss():
	dismissed=true
	presented=false

func restart():
	seconds=0.
	wounds=0.
	dismissed=false;presented=false
	result={}

func clock_step(g,delta):
	if g.paused or g.editing:return
	if not result.is_empty():
			return
	if g.hp<=0. or g.finished or g.cleared or g.score.locked() or g.prelude.active():return
	seconds+=delta

func record_loss(before,after):
	if result.is_empty():wounds+=maxf(.0,before-after)

static func time_text(t):
	var d=ceili(t*100.-.00001)
	return "%02d:%02d.%02d"%[int(d/6000),int(d/100)%60,d%100]

static func grade(t,hurt,life,parries,dodges):
	var loss=snappedf(hurt/maxf(.001,life),.000001)
	t=snappedf(t,.000001)
	# Excesses are deliberately capped. Crossing 50% is a real deduction
	# even when exactly four points were spent and then healed.
	var hits=5.*(1.-loss*2.) if loss<.5 else -minf(WEIGHTS[0],5.+90.*(loss-.5))
	var pace=minf(3.5,(TARGET-t)*.35) if t<TARGET else -minf(WEIGHTS[1],(minf(t,90.)-TARGET)*BONUS_LIMIT/30.+maxf(.0,t-90.)*.95)
	var counter=-WEIGHTS[2] if parries==0 else minf(2.,float(parries-1))
	var evade=(dodges-3)*WEIGHTS[3]/3. if dodges<3 else minf(1.,(dodges-3)*.34)
	var credits=0.
	var debit=0.
	for delta in [hits,pace,counter,evade]:
		credits+=maxf(0.,delta)
		debit-=minf(0.,delta)
	var cap=69 if t>120. else 84 if t>105. else 99 if t>90. else 100
	var compensation=minf(BONUS_LIMIT,credits)
	var points=clampi(floori(100.+compensation-debit+.000001),0,cap)
	var rank="S" if points==100 else "A" if points>=85 else "B" if points>=70 else "C" if points>=55 else "D"
	return {"seconds":t,"loss":hurt,"ratio":loss,"counters":parries,"perfect":dodges,"bonus":minf(debit,compensation),"points":points,"rank":rank}

func settle(g):
	if not result.is_empty():return
	result=grade(seconds,wounds,g.LIFE,g.riposte.count,g.perfects)
	result.chapter=g.chapter
	last=result.duplicate()
	print("Clear ",g.chapter+1,"  ",result.rank," ",result.points,"  ",time_text(seconds),"  loss ",wounds,"  counter ",g.riposte.count,"  dodge ",g.perfects)

func stat_values(r):
	return [time_text(r.seconds),str(r.counters),str(r.perfect)]

func draw_card(u,pos,r,opacity):
	if dismissed or opacity<=.002 or r.is_empty():return
	if opacity>=.92:presented=true
	var gold=Color("f3cf90") if r.rank=="S" else u.cream
	var w=500.
	u.tapers(pos,w+141.,183.,u.ink,.862*opacity)
	for sign_x in [-1.,1.]:
		u.line(pos+Vector2(-w,sign_x*89),pos+Vector2(w,sign_x*89),u.c(u.gilt,.43*opacity),1.45)
		u.diamond(pos+Vector2(sign_x*w,0.),6.,u.c(u.gilt,opacity))
	var seal=pos+Vector2(-368,0)
	u.draw_arc(seal,70.,.31,TAU-.31,70,u.c(gold,opacity*.76),2.0,true)
	u.draw_arc(seal,63.,PI+.34,3.*PI-.34,66,u.c(u.gilt,opacity*.46),1.45,true)
	for k in [-1,1]:u.diamond(seal+Vector2(0.,70.*k),4.,u.c(gold,opacity))
	u.lettering.type_at(u,seal+Vector2(.0,23.),r.rank,78,u.c(gold,opacity))
	var stats=stat_values(r)
	for j in stats.size():
		var x=pos+Vector2(-128.+j*226.,0)
		if j>0:u.diamond(x-Vector2(113.,0.),3.5,u.c(u.gilt,.72*opacity))
		u.text_at(x+Vector2(.0,-16.),["通关用时","成功反制","完美闪避"][j],26,u.c(u.soft,opacity),1)
		u.text_at(x+Vector2(.0,41.),stats[j],34,u.c(u.cream,opacity),1)
	if presented:
		u.text_at(pos+Vector2(0.,137.),"轻触继续" if u.g.pad.enabled else "按任意键继续",24,u.c(u.cream,opacity*.92),1)
