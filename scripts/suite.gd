extends "res://scripts/foil.gd"
const Score=preload("res://scripts/studio_curve.gd")
# Studio arcs: start, release, end, driving palm, angles, tilt and span.
const ARC=[
	[.128,.369,.518,0,-1.36,1.29,.48,1.76,.292],
	[.448,.706,.879,1,1.45,-1.066,-.29,1.68,.615],
	[.932,1.178,1.344,0,-2.,1.36,.52,1.89,1.08],
	[1.054,1.304,1.543,1,1.97,-1.044,-.253,1.934,1.226],
	[1.202,1.46,1.753,0,-1.447,1.412,.126,2.031,1.359]]
const RANGE=[1.978,2.013,2.09,2.15,2.31]
const J_WINDOWS=[[.255,.759],[.213,.731],[.085,.337],[.261,.505],[.411,.749]]
var crescent=preload("res://scripts/crescent.gd").new()
var histories={}
var ordinal=0
var focus=.0
var tag=""
var marks=[]
var air=false
var advancing=.0
var uid=0
var fracture=preload("res://scripts/crack.gd").new()
var echo_mark=false
var beat_count=0

func _ready():
	super()
	material_override.render_priority=8
	add_child(fracture);add_child(crescent)
func reset():
	crescent.reset()
	tag="";marks.clear();histories.clear();beat_count=0
	start();end();fracture.start();fracture.end()
func begin(g,a):
	tag=a;ordinal=0;uid+=1;advancing=.0
	air=not g.grounded
	marks=[[],[],[]]
	echo_mark=false
	focus=.0
	var enemy=g.nearest(g.x)
	if air and enemy and absf(enemy.position.x-g.x)<3.03:
		focus=clampf(enemy.position.y-g.y-1.19,-1.,1.04)
	g.girl.dance.staged.air_aim=focus
func drift(g,n):
	if air or not g.grounded:return .0
	var i=g.moves.find(g.act)
	var target=Score.j_step(i,n)
	var amount=target-advancing
	advancing=target
	if amount<=.0 or g.height_at(g.x+amount*g.facing)<.0:return .0
	for e in g.enemies:
		if e.alive and g.prelude.ready(e) and absf(g.y+1.19-e.position.y)<1.29:
			var ahead=(e.position.x-g.x)*g.facing
			if ahead>.0:amount=minf(amount,maxf(.0,ahead-.706))
	return g.facing*amount
func beat(g,idx,n):
	var row=idx+n
	var span=RANGE[row]
	var base=Vector3(g.x,g.y+1.176+focus*.74,.0)
	var forward=Vector3.RIGHT*g.facing
	var end1=base+span*forward
	var fin=row==4
	var dmg=([.55,.65,1.50][n] if idx==2 else (.9 if air and idx==1 else 1.8))
	var any=false
	for e in g.enemies:
		if not e.alive or not g.prelude.ready(e) or e in marks[n]:continue
		var h=(e.position.x-base.x)*g.facing
		var r=.796 if e.boss else .516
		if h<(-.716 if idx!=2 else -1.23) or h>span+r or absf(e.position.y-base.y)>r+.70:continue
		var contact=end1.lerp(base,1.-clampf(h/span,.08,1.))
		contact.y=lerpf(contact.y,e.position.y,.69);contact.z=.147
		var extra=.0
		if (fin or idx!=2) and g.echo>.0:
			extra=3.;g.echo=.0;g.emit("ring",contact,.41,"ffd8ac",1.716)
		if fin and g.air_link.on_third(g,e):extra+=3.
		marks[n].append(e)
		if not e in g.struck:g.struck.append(e)
		any=true;g.spent=true
		var impulse=(1.61 if fin else .256 if idx!=2 else .09)*g.facing
		g.strike(e,dmg+extra,impulse,fin,contact,idx,false,g.act,n,extra>.0)
		if idx!=2 or fin:g.air_link.contact(g,e)
		elif g.air_link.hover and e.alive and not e.boss:
			g.air_link.latch=e;g.air_link.tether=.323;g.air_link.ledge=g.y+1.14
		if not fin and e.alive and not e.boss and e.staggered:e.stun=maxf(e.stun,.184)
	if any:
		beat_count+=1
		if not g.score.locked():g.stop=maxf(g.stop,.069 if fin else .013 if idx==2 else .023)
func history(g,id,point,outer,hue,mode,life,thickness):
	if not histories.has(id):histories[id]={"points":[],"color":hue,"mode":mode,"life":life,"width":thickness}
	var list=histories[id].points
	if not list.is_empty() and point.distance_squared_to(list[-1][0])+outer.distance_squared_to(list[-1][1])<.000034:return
	list.append([point,outer,g.clock])
func sample(g,dt,u):
	crescent.trim(g.clock)
	for id in histories.keys():
		var h=histories[id]
		while not h.points.is_empty() and g.clock-h.points[0][2]>h.life:h.points.pop_front()
		if h.points.is_empty():histories.erase(id)
	if g.act in g.moves:
		var idx=g.moves.find(g.act)
		var t=g.girl.dance.staged.sample_time
		for i in range(idx,idx+(3 if idx==2 else 1)):
			var arc=ARC[i]
			var range_u=J_WINDOWS[i]
			if u>=range_u[0] and u<=range_u[1]:
				var p0=g.girl.torso.to_global(Vector3(.0,132.,.0))
				var pivot=Vector3(lerpf(p0.x,g.x,.68)+.027*g.facing,lerpf(p0.y,g.y+1.176+focus*.74,.764),.0)
				crescent.add(g,uid,i,pivot,RANGE[i],t,inverse_lerp(range_u[0],range_u[1],u),inverse_lerp(range_u[0],range_u[1],Score.J_BEATS[idx][i-idx]),air)
			if t<arc[0] or t>arc[1]:continue
			var a=arc[4]*(1.-smoothstep(arc[0],arc[8],t)) if t<arc[8] else arc[5]*smoothstep(arc[8],arc[1],t)
			var tilt=arc[6] if not air else [.96,-1.13,.8,-.74,1.315][i]
			# Preserve the original projectile deflection sweep independently of the drawn blade.
			var p=g.girl.torso.to_global(Vector3(.0,132.,.0))+Vector3(.027*g.facing,-.02,.0)
			p.x=lerpf(p.x,g.x,.54)
			p.y=lerpf(p.y,g.y+1.176+focus*.74,.64)
			var w=Vector3(.0,-tilt,.93).normalized()
			var ray=Vector3(g.facing,-.043,.0).normalized()*cos(a)+w*sin(a)
			var tip=p+ray*RANGE[i]
			tip.y=maxf(tip.y,g.y+.008)
			if absf(a)<1.32:
				if not g.trail.ready_hit:
					g.trail.prev_a=p;g.trail.prev_b=tip
				g.trail.ready_hit=true
				g.trail.edge_a=p;g.trail.edge_b=tip
		while ordinal<Score.J_BEATS[idx].size() and u>=Score.J_BEATS[idx][ordinal]:
			beat(g,idx,ordinal);ordinal+=1
	elif g.act=="riposte" and g.riposte.ribbon_age>=.332 and g.riposte.ribbon_age<.698:
		var p=g.girl.grip
		history(g,10*uid+6,p,p+Vector3(-.119*g.facing,.046,.042),Color("ffefce"),1,.109,.037)
func draw_history(g,h):
	var list=h.points
	if list.size()<2:return
	var tone=h.color
	var prev
	var old_pos
	for i in list.size():
		var entry=list[i]
		var inner=entry[0]
		var tip=entry[1]
		var life=clampf(1.-(g.clock-entry[2])/h.life,.0,1.)
		var l=life*life
		var edge=inner
		var crest=tip.lerp(edge,.22)
		if i:
			var a=prev[1]
			patch(a,old_pos[0],edge,tip,tone,.342*life)
			thread(a,tip,.016+.009*l,tone,l*.86,1.,.97)
			thread(old_pos[1],crest,.009,white,l*.87,1.,1.)
			thread(prev[0],inner,.008,white,.613*l,1.,1.)
		prev=entry;old_pos=[edge,crest]
func display(g):
	crescent.display(g)
	norm=g.hall.camera.basis.z
	start()
	for h in histories.values():draw_history(g,h)
	reclamation(g)
	end()
	fracture.start()
	var r=g.riposte
	var z=r.riposte_time
	if z<=.74 and r.success and g.score.cue=="":
		# Let the captured blade shatter while the two actors are still locked.
		var tick=.026+.117*minf(z/r.COUNTER_STOP,1.)+maxf(.0,z-r.COUNTER_STOP)*.612
		var c=r.center.lerp(r.socket,.08)+Vector3(-r.side*.031,.012,.344)
		var size=1.11+.21*smoothstep(.0,.23,z)
		fracture.scale=Vector3.ONE*size
		fracture.position=c*(1.-size)
		fracture.norm=norm
		fracture.break_sigil({"p":c,"dir":float(r.side),"t":tick,"origin":c+(r.palm-c)/size,"socket":c+(r.socket+Vector3.BACK*.177-c)/size,"shape":2})
	fracture.end()

# The same hand and body positions that resolve the attack produce its glints.
# The trail survives a dash cancel, but its origin and finish remain in the world.
func reclamation(g):
	var r=g.riposte
	var t=r.ribbon_age
	if t>1.076:return
	var f=r.side
	var start_pos=r.source+Vector3(.0,.803,.034)
	var palm=r.head+Vector3(.0,.0,.13)
	var ink_blue=Color(.253,.686,.944)
	var edge=Color(1.,.787,.462)
	var flow=clampf((t-.315)/.212,.0,1.)
	var strength=smoothstep(.014,.17,t)*(1.-smoothstep(.319,.509,t))
	if strength>.0:
		var core=palm.lerp(start_pos,.14)
		var dist=.148+.538*(1.-smoothstep(.014,.31,t))
		var phase=t*8.
		glow(core,.391,.429,ink_blue,.293*strength)
		for i in 3:
			var a=phase+i*2.094
			ellipse(core,dist*.628,dist,.41,-.22,f*.142,.014,edge if i==1 else blue,.78*strength,12,a*f,1.56*f)
			var v=Vector3(.651*cos(a)*f,sin(a),.27*sin(a))*dist
			bead(core+v,.082,white,.94*strength,.411*f)
		bead(core,.105+.043*strength,white,.694*strength,-.178*f)
		if not r.high:
			var foot=r.source+Vector3(.0,.057,.0)
			ellipse(foot,.451+.644*strength,.15,.0,.91,.0,.013,blue,.66*strength,29,t*5.1,4.7)
	var phase=smoothstep(.307,.467,t)*(1.-smoothstep(.518,.814,t))
	if phase>.001:
		# Two separated filaments unroll around the path, then shed tapering shards.
		var along=maxf(.248,(palm.x-r.source.x)*f)
		var taper=smoothstep(.505,.776,t)
		for wire in 3:
			var last_tip=Vector3.ZERO
			var last=Vector3.ZERO
			var s=wire*TAU/3.+t*5.1
			for j in 25:
				var u=lerpf(.71*taper,1.,j/24.)
				var a=s+u*4.583
				var amp=(.33+.366*flow)*sin(PI*(u*.729+.262))*(1.-u*.617)
				var roll=Vector3(.0,sin(a),cos(a)*.71)
				var q=start_pos.lerp(palm,u)+roll*amp
				q.y-=sin(PI*u)*.222
				var width=(.142 if wire==0 else .073)*sin(PI*float(j)/25.)
				var v=q+roll*width
				if j:
					var tint=ice if wire==0 else edge if wire==1 else ink_blue
					var gain=phase*smoothstep(.0,.46,u)*(1.-.82*smoothstep(.581,1.,u)*smoothstep(.424,.51,t))
					patch(last,last_tip,v,q,tint,.411*gain,.24)
					thread(last_tip,v,.009+.011*gain,tint,gain*.948,1.,1.)
					if j%5==2:
						glow(q,.296,.117,tint,gain*.124)
				last=q;last_tip=v
		for i in 37:
			var k=fposmod(i*.618,1.)
			var a=i*2.407+1.054
			var d=Vector3((k-.64)*.587*f,sin(a),cos(a))
			var q=start_pos.lerp(palm,k)+d*(.073+.449*(1.-k)+.366*taper)
			var size=(.091+.071*cos(i*7.61))*phase
			gem(q,size,.012+.013*k,ice if i%3 else edge,.723*phase,.47*sin(a))
		glow(palm-Vector3(f*along*.208,.0,.0),along*.41,.128,blue,.218*phase)
		bead(palm,.146,ice,.592*phase,.142*f)
	var at=r.impact_age
	if at>=.478:return
	var life=(1.-smoothstep(.014,.478,at))*(.81 if r.success else 1.)
	var open_rate=1.-pow(1.-clampf(at/.478,.0,1.),3.)
	var c=r.flare+Vector3(f*.133,-.05,.164)
	var boost=1.216 if r.success else .945
	for k in 2:
		var cp=c+Vector3(f*(k*.189+open_rate*.225),.0,.0)
		var rad=(.278+.701*open_rate-.178*k)*boost
		ellipse(cp,rad*.431,rad,.95,.08,-.33*f,.015*life+.007,white if k==1 else blue,life*.91,35,at*7.+k*3.,5.4)
	var last=Vector3.ZERO
	var interior=Vector3.ZERO
	for j in 24:
		var q=j/23.
		var a=lerpf(-1.307,1.184,q)
		var axis=Vector3(f*cos(a)*.556,sin(a),.119*sin(a))
		var pos=c+axis*(.609+.731*open_rate)*boost+Vector3(f*(-.391+open_rate*.346),.0,.0)
		var inside=pos-axis*pow(sin(q*PI),.77)*.32*life
		if j:
			patch(last,interior,inside,pos,blue,.783*life,.37)
			thread(last,pos,.027*life,white,sin(q*PI)*life,1.,1.)
		last=pos;interior=inside
	for j in 21:
		var a=j*2.401
		var ray=Vector3(cos(a)*f,sin(a),cos(a*.527)*.716).normalized()
		var p=c+ray*(.337+open_rate*(.778+.769*fposmod(.543*j,1.)))*boost
		gem(p,.103*life,.022*life,edge if j%2 else ice,.876*life,a*f)
	glow(c,.674*life,.39*life,blue,.229*life)
	bead(c,.294*life,white,.753*life,.198*f)
