extends "res://scripts/foil.gd"

# Synchronized world-space cues. A volley can light several enemies, but plays one transient.
const CUES=["silk1","silk2","silk3","needle","ivory","resolve"]
var contact_frame=-1
var contact_source=""
var last_touch=-1.
var last_action=""
var contact_beat=-1
# Keep repeated pitched layers inside the music's D minor scale.
# Gesture and cloth noise may still change speed freely.
func tune(label,ratio):
	if is_equal_approx(ratio,1.):return 1.
	if label in ["glass","butterfly","frost","thread","cast","shatter","scarlet","crash"]:return 1.
	if label not in ["bell","counter","chain","rewind"]:return ratio
	var steps=[-12,-9,-5,-2,.0,3,7,10,12] if label!="counter" else [-12,-7,-4,-2,.0,3,5,8,12]
	var offset=log(ratio)*12./log(2.)
	var closest=.0
	for k in steps:
		if absf(offset-k)<absf(offset-closest):closest=k
	return pow(2.,closest/12.)
var hits=[]
var duck=.0
var refractory=.0
var impulse=Vector3.ZERO
var impact_age=9.
var counter=0
var resonance=.0

func _ready():
	super()
	material_override.render_priority=6

func reset():
	hits.clear()
	contact_frame=-1
	last_touch=-1.;last_action=""
	duck=.0
	refractory=.0
	impact_age=9.
	impulse=Vector3.ZERO
	counter=0
	resonance=.0
	start()
	end()

func advance(dt):
	refractory=maxf(.0,refractory-dt)
	resonance=maxf(.0,resonance-dt*6.5)
	impact_age+=dt
	duck=move_toward(duck,.0,dt*13.)
	for i in range(hits.size()-1,-1,-1):
		hits[i].t+=dt
		if hits[i].t>=hits[i].life:hits.remove_at(i)

func kick():
	if impact_age>.28:return Vector3.ZERO
	var s=exp(-impact_age*16.)
	return impulse*Vector3(cos(impact_age*51.),cos(impact_age*36.),cos(impact_age*24.))*s

func swing(g,index):
	g.sound(CUES[index],[-10.5,-10.,-8.6][index],1.+sin(counter*2.4)*.028,["cut","rise","spin"][index])

# One accent per beat. J, I, V and the death sequence own their own
# heavier holds. Piercing arrows and remote splinters cannot stack stops.
func hit_duration(g,source,beat,broken):
	match source:
		"pass","vault":return .051 if broken else .034 if source=="pass" else .040
		"spin","rise","cut":return .051 if broken else .0
		"rift","soar":
			if beat==(2 if source=="rift" else 3):return .057 if broken else .041
			return .016 if beat==0 else .0
		"reflect":return .036
		"bolt":return .023
		"filament":
			# A detached blade should not hitch a later dodge or a new attack.
			return .026 if beat==0 and g.act in ["","filament"] else .0
		"longbow":
			if beat==0:return .054 if g.sea.charged else .029
			if beat==2:return .032 if g.sea.charged else .018
		"canticle":return [.019,.025,.039,.094][clampi(beat,0,3)]
	return .0

func land(g,e,contact,push,heavy,broken,source,beat_index,accent=false):
	var perfect=source=="counter"
	var hard=heavy or broken or perfect
	var dir=signf(push) if absf(push)>.01 else float(g.facing)
	var amp=2. if perfect else 1.28 if broken else 1. if hard else .61
	if not g.score.locked() and g.act!="bloom":
		var hold=hit_duration(g,source,beat_index,broken)
		if hold>.0 and (source!=last_action or g.clock-last_touch>=.078 or g.stop>.0):
			g.stop=maxf(g.stop,hold)
			last_touch=g.clock;last_action=source
	var ang={"rise":.97,"cut":-.34,"spin":.14,"soar":-1.08,"vault":.85,"counter":.18,"pass":-.28}.get(source,.11)
	var center=contact.lerp(e.position,.14)
	center.x=clampf(center.x,e.position.x-1.,e.position.x+1.)
	center.y=clampf(center.y,e.position.y-.95,e.position.y+.95)
	center.z=.46
	e.strike_origin=center
	e.strike_age=.0
	e.strike_power=amp
	e.strike_side=dir
	if source!="bloom" and not perfect:
		hits.append({"p":center,"dir":dir,"amp":amp,"angle":ang,"t":.0,"life":.66 if perfect else .30 if hard else .21,"strong":hard,"perfect":perfect,"id":counter})
		if hits.size()>18:hits.pop_front()
		var next=Vector3(dir,-.28-.35*sin(ang),-.48)*(.035 if not hard else .061 if not perfect else .135)*minf(1.13,amp)
		if next.length()>kick().length():
			impulse=next
			impact_age=.0
		duck=maxf(duck,4.6 if perfect else 2.3 if broken else 1.45 if hard else .76)
	if perfect:
		duck=maxf(duck,4.6)
		if g.chapter and e.boss:e.oath.reverse(g,e,contact)
		else:g.desk.parry(g)
		refractory=.114
		return
	if source in g.sea.NAMES:return
	# A swing can land on several enemies. Do not replay its transient per target.
	if g.f==contact_frame and source==contact_source and beat_index==contact_beat:return
	if refractory>.0 and not broken and source not in ["cut","rise","spin"]:return
	contact_frame=g.f
	contact_source=source
	contact_beat=beat_index
	counter+=1
	var event=source
	if source=="spin" and beat_index==2:event="last"
	elif source=="riposte":event="palm"
	elif source=="bloom":event="finish"
	elif source=="vault":event="back"
	elif source=="soar" and beat_index==3:event="fall"
	if not event in g.desk.chosen:event="break"
	var level=-5.5 if hard else -6.5
	if accent or broken:level+=1.25
	if source=="bloom":level-=5.
	if source=="soar" and beat_index<3:level-=6.7
	if source=="rift" and beat_index<2:level-=1.6
	if source not in ["cut","rise","spin"]:level-=minf(5.,resonance*3.)
	g.sound(g.desk.contact_clip(source,beat_index),level,1.,event)
	resonance=minf(2.,resonance+.89)
	refractory=.058 if hard else .043

func display(g):
	start()
	for h in hits:draw_contact(h)
	end()

func draw_contact(h):
	var life=h.t/h.life
	var impact=1.-smoothstep(.0,.146 if h.strong else .092,h.t)
	var fall=(1.-life)*(1.-life)
	var force=.597+.54*minf(1.38,h.amp)
	var p=h.p
	var hue=Color(1.,.766,.386) if h.perfect else Color(.64,.88,1.)
	var axis=h.angle if h.dir>0 else PI-h.angle
	if impact>.01:
		glow(p,1.045*force,.169*force,hue,impact*.72,axis)
		glow(p,.348*force,.398*force,white,.89*impact)
		gem(p,.684*force,.041*force,white,impact,axis+.22)
		bead(p,.236*force,white,impact,axis+1.26)
	var out=1.-pow(1.-life,3.)
	var r=force*(.118+.64*out)
	ellipse(p,r*.43,r,.0,.13,axis,.012+.026*fall,ice,.71*fall,21,-1.41,2.92)
	# Narrow, staggered splinters carry the direction of the actual hit.
	for i in (16 if h.perfect else 10 if h.strong else 6):
		var seed=float(i*17+h.id*43)
		var theta=axis+sin(seed*1.49)*1.03+(.0 if i%4 else PI)
		var d=Vector3(cos(theta),sin(theta),.0)
		var w=.62+.37*cos(seed*3.54)
		var q=p+d*force*(.075+out*(.42+w)) + Vector3(0,-life*life*.29,.0)
		var shade=hue if i%3 else white
		thread(q-d*force*(.03+w*.47)*fall,q,.009+.025*fall,shade,.79*fall,.18,.16)
		gem(q,.027+.049*w*fall,.009+.013*fall,shade,.97*(1.-life),theta+.31*life)
	if not h.perfect:return
	# Shatter a clock face in four pieces on a successful interruption.
	var reach=.42+1.74*(1.-pow(1.-life,4.))
	for j in 4:
		var angle=PI*.5*j+.37*life+.248
		var hub=p+Vector3(cos(angle+.7),sin(angle+.7),.0)*life*.862
		ellipse(hub,reach,reach,.0,.0,angle,.016+.015*fall,hue,.89*fall,23,.0,1.31)
		for i in 10:
			var a=angle+i*.142
			var delta=Vector3(cos(a),sin(a),.0)
			thread(hub+delta*(reach-.056),hub+delta*(reach+(.18 if i%3==0 else .057)),.015,white,.93*fall)
		bead(hub+Vector3(cos(angle),sin(angle),.0)*reach,.123,hue,1.-life,angle)
