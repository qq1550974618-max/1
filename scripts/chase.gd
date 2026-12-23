extends "res://scripts/foil.gd"
# Particle wakes move on after their source has already left the screen.
# Each stroke and whirlpool is anchored in the same stage as the actors.
var silk=preload("res://scripts/brocade.gd").new()
var mist=preload("res://scripts/wisp.gd").new()
var flock=preload("res://scripts/papillon.gd").new()
var now=0.
var lavender=Color(.615,.884,1.186)
var wine=Color(1.3,1.389,1.447)
const SILVER=Color(1.08,1.14,1.232)
func _ready():
	super()
	material_override.render_priority=16
	add_child(silk);add_child(mist);add_child(flock)
	silk.frost(1.45)
	mist.material_override.set_shader_parameter("frost",true)
	silk.material_override.render_priority=8
func window(t,a,b,c,d):return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))
func rand1(i):return fposmod(sin(i*53.281+3.114)*9214.7222,1.)
func butterfly(p,a,r,opacity,hue,seed1):
	var rot=Basis(Vector3.BACK,a)*Basis(Vector3.UP,.552*sin(seed1+now*3.81))
	flock.butterfly(p,rot,r,fposmod(now*(4.2+seed1)+seed1,1.),opacity,hue)
func spray(c,n,amount,op,shade=0):
	# The droplets share the expanding wavefront, with independent launch
	# delay and drag. A glistening crest overtakes the falling spray.
	for sig in [-1.,1.]:
		var tail=clampf(n*1.53-.519,.0,1.)
		var head=clampf(n*2.11,.0,1.)
		var v=Vector3.RIGHT*amount*sig
		var a=c+v*.331+Vector3.UP*amount*.433
		var b=c+v*.717+Vector3.UP*amount*.054
		var p=c+v+Vector3.UP*amount*.164
		mist.curve(c,a,b,p,tail,head,.912,op*.28,shade,now*1.513)
		silk.curve(c,a,b,p,tail,head,.201,op*.836,shade,now*.817)
		for i in 21:
			var u=clampf(n*1.13-.14*rand1(i+3.),.0,1.)
			var rad=rand1(i*9.7)
			var target=c+v*(.197+rad)*sqrt(u)
			target.y+=4.*u*(1.-u)*(.107+.817*rand1(i+7.))
			target.z+=.851*rand1(i+22.)-.295
			gem(target,.081,.021,SILVER if shade==8 else ice,op*(1.-u),sig*(1.17-u*2.39))
func moon(g,r):
	var p=r.wave[0]
	var v=r.wave[1].normalized()
	var rise=Vector3(-v.y,v.x,.0)
	var age=r.wave[2]
	var alpha=window(age,.0,.08,.846,r.FLIGHT)
	if alpha<=.013:return
	var width=clampf(age*9.1,.0,1.)*alpha
	var axis=atan2(v.y,v.x)
	var a=p-v*minf(4.736,age*10.2)
	var len=a.distance_to(p)
	mist.whirl(p-v*(len*.44),maxf(.347,len*.62),1.14,.307*alpha,3,now*1.97,axis,false,0)
	mist.whirl(p,.832,1.166,.44*alpha,5,now*.781,axis,false,3)
	var foot=Vector3(p.x,maxf(.0,g.height_at(p.x))+.046,.0)
	mist.whirl(foot,1.443,1.144,.418*alpha,5,now,.0,true,2)
	for sig in [-1.,1.]:
		var origin=p+rise*sig*.479
		var elbow=p-v*len*.28-rise*sig*(1.548+.408*cos(age*12.))
		var curl=a+rise*sig*1.332+Vector3.BACK*.56
		var dest=a+rise*sig*.45
		mist.curve(origin,elbow,curl,dest,.0,1.,.821*width,.298*alpha,3,now*1.431)
		silk.curve(origin,elbow,curl,dest,.0,1.,.126*width,.68*alpha,3 if sig<.0 else 5,now*1.936)
		for i in 6:
			var t=fposmod(age*(1.64+.4*rand1(i))+.186*i,1.)
			var pos=origin.bezier_interpolate(elbow,curl,dest,t)
			if i%3==0:butterfly(pos,axis-1.57,.097*alpha,.7*(1.-t),.18,t)
			else:bead(pos,.039,ice,alpha*(1.-t),t+axis)
	if len>.26:
		for j in 3:
			var old=p
			for i in 21:
				var f=float(i)/20.
				var a1=f*5.94-age*12.74+j*2.094
				var p1=p.lerp(a,f)+(rise*sin(a1)+Vector3.BACK*cos(a1))*(.158+.84*f)
				if i:thread(old,p1,.018*(1.-f),ice,alpha*(1.-f),.86,1.)
				old=p1
func brand(r,g):
	var p=r.follow.position if r.follow!=null and r.follow.alive else r.mark
	var t=r.remaining(g)
	var k=smoothstep(.0,.138,t)
	var radius=1.018+(.624 if r.follow!=null and r.follow.boss else .0)
	# The two halves of the return mark close like the hands of a clock.
	for sig in [-1.,1.]:
		var base=PI*.5*sig+.41*sin(now*2.112)
		var start1=base-PI*.487*t
		var old=p
		for j in 30:
			var f=j/29.
			var a=start1+PI*.974*f*t
			var aim=Vector3(cos(a),sin(a),.0)
			var q=p+aim*radius+Vector3.BACK*.397
			if j>0:
				thread(old,q,.021,ice,k,.95,.731)
				thread(old+aim*.042,q+aim*.042,.013,lavender,k,.79,.713)
			if j==29:
				diamond(q,aim,.128,k)
				butterfly(q,a,.126,k,.26,f)
			old=q
	var tip=p+Vector3.UP*(radius+.28)
	gem(tip,.036,.121,ice,k)
	bead(tip,.124,lavender,.816*k,now*2.)
func diamond(p,d,r,k):
	var n=Vector3(-d.y,d.x,0.)
	patch(p-d*r,p-n*r*.42,p+d*r,p+n*r*.42,white,k,.62,false)
func blink(r,n,g):
	var a=r.start+Vector3.UP*.821
	var d=r.stop+Vector3.UP*.941
	var dir=r.dir
	var k=window(n,.0,.17,.507,.976)
	var tail=smoothstep(.349,.897,n)
	var head=smoothstep(.101,.457,n)
	var dist=absf(a.x-d.x)
	for j in 3:
		var sig=-1. if j==1 else 1.
		var lift=[1.71,-.406,.66][j]
		var b=a.lerp(d,.341)+Vector3(-dir*.13,lift,.861*sig)
		var c=a.lerp(d,.723)+Vector3(dir*.1,-lift*.683,-.76*sig)
		if head>tail+.019:
			for idx in capillary_count(1183.,k):
				var m=lerpf(tail,head,sqrt(spring.rand1()))
				var tang=a.bezier_derivative(b,c,d,m).normalized()
				var outward=tang.cross(Vector3.BACK).normalized()*sig
				var pos=a.bezier_interpolate(b,c,d,m)
				atomize(pos,tang,outward,1.21,k*.886,spray_type())
		mist.curve(a,b,c,d,tail,head,.78 if j!=2 else 1.013,k*.182,3 if j==0 else 5,4.1*n)
		silk.curve(a,b,c,d,tail,head,.184 if j!=2 else .513,k*.844,3 if j==0 else 5,2.42*n)
		for i in 12:
			var q=(j*12+i)*1.17
			var x=clampf((n-.137*rand1(q)-.031)/(.333+.313*rand1(q+.237)),.0,1.)
			var p=a.bezier_interpolate(b,c,d,x)
			var offset=Vector3(cos(q+n*7.),sin(q*31.+n*7.77),cos(n*8.+q))
			var strength=k*(.361+.639*sin(x*PI))
			p+=offset*(.154+.463*sin(PI*x))
			butterfly(p,-dir*1.27+.692*sin(x*7.+q),.067+.116*rand1(q+9.),strength,.287,q*.051)
	for j in 2:
		var t=n if j==0 else n-.314
		var p=a if j==0 else d
		var fade=window(t,.0,.121,.248,.641)
		if fade<.015:continue
		var amp=(.53+.68*smoothstep(.0,.491,t))*(1.1 if j else .931)
		mist.whirl(p,amp,amp*1.216,.387*fade,5,t*2.72,.0,false,3)
		for idx in capillary_count(958.,fade):
			var theta=spring.rand1()*TAU+4.8*t
			var out1=Vector3(.64*cos(theta),sin(theta),.187*cos(theta*.71))
			var tangent=Vector3(-.74*sin(theta),cos(theta),.251)
			atomize(p+out1*amp*(.477+.436*spring.rand1()),tangent,out1*dir,.749,fade*.847,spray_type())
		for i in 3:
			var w=i*TAU/3.+t*5.791
			var h=p+Vector3(.412*cos(w),1.121*sin(w),.291*sin(w-.5))*amp
			var b=p+Vector3(-1.093*dir,-1.577*cos(w),.42)*amp
			var c=p+Vector3(dir*.926,-1.191*sin(w),-.32)*amp
			silk.curve(h,b,c,p,.0,1.,.232,fade,5,now*3.14,Vector3.BACK,19)
		bead(p,.263,ice,.71*fade,.19)
	if n>.394 and r.stop.y<=g.height_at(r.stop.x)+.78 and g.height_at(r.stop.x)>=0.:
		spray(Vector3(r.stop.x,g.height_at(r.stop.x)+.041,.0),(n-.394)/.606,minf(2.88,1.414+dist*.291),window(n,.394,.437,.672,.967),5)
# Each crescent breaks away from the wrist on a different plane. The target
# remains in the hollow of the strokes until the crossing has completed.
var spring
var last_tick=-1.
var ds=.0
var left_over=.0
var surface=.0
func pool(g):
	spring=g.trail.rime
	ds=clampf(g.trail.time-last_tick,.0,.037)
	if last_tick<0.:ds=0.
	last_tick=g.trail.time
	surface=g.height_at(g.girl.position.x)
	spring.clock=last_tick
func atomize(position,dir,outward,v,alpha,kind,silver=false):
	var speed=v*(1.76+spring.rand1()*4.29)
	var scatter=outward*(.38+spring.rand1()*2.59)+Vector3.BACK*(spring.rand1()-.5)*3.14
	var drift=dir*speed+scatter
	var size=.49+.84*spring.rand1()
	var t=.159+spring.rand1()*.372
	var gravity=1.311+spring.rand1()*6.876
	if kind==4:
		drift=drift*.309+Vector3.UP*.271
		gravity=-.317
		t+=.154
		alpha*=.58
	if kind==1:t*=.65
	spring.drop(position+scatter*(spring.rand1()*.072),drift,kind+(16 if silver else 0),size,t,spring.rand1(),gravity,-ds*spring.rand1(),alpha,surface)
func capillary_count(rate,op):
	left_over+=rate*op*ds
	var n=int(left_over)
	left_over-=n
	return n
func spray_type():
	var a=spring.rand1()
	return 0 if a<.663 else 1 if a<.831 else 2 if a<.941 else 4 if a<.988 else 5
func crescent(p,r,basis,lead,span,width,col,t,alpha,bevel=.143):
	if alpha<.006 or absf(span)<.081:return
	# These drops leave the spinning plane tangentially. The rings can
	# disappear while the outward wakes keep moving across the world.
	for n in capillary_count(1114.*clampf(width*1.57,.13,1.1),alpha):
		var s=spring.rand1()
		var u=.24+.764*sqrt(s)
		var a=lead+span*(u-1.)
		var axis=basis*Vector3(cos(a),sin(a),.0)
		var tangent=basis*Vector3(-sin(a),cos(a),.0)*signf(span)
		var from=p+axis*(r*(.87+u*.16)+width*(.173-.512*spring.rand1()))+basis.z*(u-.5)*bevel
		atomize(from,tangent,axis,1.166,alpha*(.38+.61*s),spray_type(),col in [8,9])
	var old=p
	var last=p
	silk.begin(col,t)
	mist.begin(10+col,t)
	for i in 47:
		var u=i/46.
		var a=lead+span*(u-1.)
		var d=basis*Vector3(cos(a),sin(a),.0)
		var bend=pow(maxf(.0,sin(u*PI)),.812)
		var v=p+d*r*(.87+u*.16)+basis.z*(u-.5)*bevel
		var w=d*bend*width
		silk.pair(v+w*.163,v-w*.837,u,alpha)
		mist.pair(v+w*.174,v-w*2.476,u,alpha*.187)
		if i>0:
			var k=alpha*bend
			thread(old,v,.008,SILVER if col in [8,9] else ice,.562*k,1.,1.)
			thread(last,v+w*.413,.008,white,.243*k,1.,1.)
			if i%7==2:gem(v+w*.371,.047,.015,SILVER if col in [8,9] else ice,k,a)
		old=v;last=v+w*.413
func slice_space(r,g,n):
	var p=r.mark
	var dir=r.dir
	var k=window(n,.067,.152,.428,.637)
	var a=r.start+Vector3.UP*.91
	var x=smoothstep(.096,.374,n)
	var y=smoothstep(.311,.607,n)
	var b=a.lerp(p,.36)+Vector3(-dir*.416,1.318,.714)
	var c=a.lerp(p,.73)+Vector3(dir*.471,1.009,.147)
	mist.curve(a,b,c,p,y,x,1.236,.317*k,8,now)
	silk.curve(a,b,c,p,y,x,.392,.732*k,8,n*2.01)
	var axis=r.dir*.41
	for j in 4:
		var t=clampf((n-.196-j*.082)/.344,.0,1.)
		var m=window(t,.0,.29,.531,1.)
		var basis=Basis(Vector3.BACK,[-.364,1.21,.476,-.873][j]*dir)*Basis(Vector3.RIGHT,.736+.139*j)
		var center=p+Vector3(.13*dir*sin(j*9.6),.17*cos(j*8.71),.043*j)
		var radius=1.33+.09*j+.592*t
		crescent(center,radius,basis,dir*(t*6.419+2.319*j),dir*(3.842+.538*j),.536-.061*j,8 if j%2==0 else 9,t*2.69,m,.51)
	var focus=window(n,.314,.569,.699,.951)
	mist.whirl(p,2.462,2.293,.286*focus,8,2.991*n,.0,false,3)
	var impact=window(n,.657,.698,.723,.988)
	if impact>.012:
		for i in 2:
			var basis=Basis(Vector3.BACK,dir*(.674-1.529*i))*Basis(Vector3.RIGHT,1.267)
			var amt=smoothstep(.665,.95,n)
			crescent(p,1.448+1.351*amt,basis,n*13.43+i*2.69,5.114,.61*(1.-amt),8 if i==0 else 9,2.213*n,impact,.44)
		glow(p,1.21,.937,SILVER,.261*impact)
		bead(p,.389,SILVER,impact,axis)
	for j in 26:
		var t=clampf((n-.642-.082*rand1(j))/.334,.0,1.)
		if t<=.0 or t>=1.:continue
		var d=rand1(j*19.14)
		var theta=j*2.399+1.91*t
		var v=Vector3(cos(theta),sin(theta),.56*cos(j*6.721))
		var q=p+v*(.476+3.06*d)*sqrt(t)
		if j%4==0:butterfly(q,theta,.169,1.-t,2.19,d)
		else:
			var b1=q+v*.33*(1.-t)
			var b2=q+Vector3(-v.y,v.x,.0)*.161*cos(11.*t+j)
			patch(q-v*.116,b1,b2,q,SILVER,.9*(1.-t),.33,false)
			thread(q,b1,.017,SILVER,.844*(1.-t))
func ascent(r,g,n):
	var dir=r.dir
	var p=r.mark
	var wound=Vector3(p.x,p.y+(.512 if r.target!=null and r.target.boss else 1.368),.184)
	var floor1=r.stop+Vector3.UP*.072
	var t=smoothstep(.081,.281,n)
	var wake=window(n,.085,.157,.267,.406)
	if wake>.002:
		var q=r.start.lerp(p,t)+Vector3.UP*.176*(1.-t)
		var c1=r.start+Vector3(-.59*dir,1.26,1.33)
		var c2=Vector3(p.x-dir*.92,.02,.517)
		mist.curve(r.start,c1,c2,q,.0,1.,1.114,wake*.313,8,now)
		silk.curve(r.start,c1,c2,q,.0,1.,.313,wake,8,now)
		mist.whirl(q,1.216,.557,.23*wake,8,t,.0,false,3)
	# The climbing stroke pulls the enemy into the second orbit.
	var s=clampf((n-.157)/.322,.0,1.)
	var u=window(s,.0,.29,.643,1.)
	var pivot=p+Vector3(-dir*.36,.495,.387)
	var basis=Basis(Vector3.UP,.51*dir)*Basis(Vector3.RIGHT,.193)
	crescent(pivot,1.743,basis,dir*(s*5.744-2.19)+(PI if dir<0 else .0),dir*3.763,.805,8,s*1.58,u,.614)
	if n>.267 and n<.771:
		for j in 2:
			var l=clampf((n-.302-.128*j)/.337,.0,1.)
			var k=window(l,.0,.247,.51,1.)
			var swing=Basis(Vector3.BACK,(.596-.982*j)*dir)*Basis(Vector3.RIGHT,.669+j*.361)
			crescent(wound,1.681+.554*l,swing,(-1. if j==0 else 1.)*dir*(l*6.741+2.1),4.322,.521,9 if j==0 else 8,l*1.533,k,.733)
		var m=window(n,.299,.467,.694,.774)
		mist.whirl(wound,2.671,1.69,m*.211,8,n*3.124,.327*dir,false,3)
		for i in 17:
			var k=rand1(i*6.51)
			var a=i*2.399+dir*n*12.
			var v=Vector3(cos(a),sin(1.55*a)*.43,sin(a))
			var q=wound+v*(1.021+1.453*k)
			if i%2==0:butterfly(q,a,.118+.041*k,m,2.08,k)
			else:bead(q,.059,white,m,a)
	var wind=window(n,.593,.67,.726,.868)
	if wind>.001:
		var center=r.far+Vector3.UP*1.27
		var dive=smoothstep(.633,.802,n)
		var lead=r.far+Vector3(-.871*dir,2.186,.73)
		var hook=floor1+Vector3(-1.784*dir,2.113,.422)
		mist.curve(center,lead,hook,floor1,.0,dive,1.248,.281*wind,8,now*1.712)
		silk.curve(center,lead,hook,floor1,.0,dive,.741,wind,8,now*2.432)
		crescent(wound+Vector3(.06,.306,.551),1.612,Basis(Vector3.RIGHT,.326),dir*(1.543+dive*4.732)+(PI if dir<0 else .0),dir*3.637,.676,8,dive*2.821,wind,.786)
	if n>.785:
		var u1=(n-.785)/.215
		var a1=window(u1,.0,.084,.521,1.)
		spray(floor1,u1,3.63,a1,8)
		mist.whirl(floor1,.592+3.477*sqrt(u1),.84+2.61*sqrt(u1),a1*.541,8,u1,.0,true,2)
		mist.whirl(floor1+Vector3.UP*.321,2.73,1.27,a1*.342,8,u1,.0,false,3)
func landing_guide(p,n,dir):
	var k=window(n,.374,.463,.734,.805)
	if k<.008:return
	var floor1=p+Vector3.UP*.062
	var size=(.76-.26*smoothstep(.578,.79,n))*(1.+.04*sin(27.*n))
	for i in 4:
		var a=i*PI*.5+dir*.63*n
		var prev=floor1
		for j in 12:
			var angle=a+.119*j
			var q=floor1+Vector3(cos(angle)*size,.0,sin(angle)*size*.69)
			if j:thread(prev,q,.022,SILVER,k*.88,.73,.7)
			prev=q
	for sign1 in [-1.,1.]:
		var endpt=floor1+Vector3.RIGHT*sign1*(size+.102)
		diamond(endpt,Vector3.RIGHT,.097,k)
	var bead_at=floor1+Vector3.UP*(.126+.142*(1.-smoothstep(.44,.794,n)))
	gem(bead_at,.043,.117,gold,k)
	glow(bead_at,.238,.137,ice,.4*k)
func display(g):
	pool(g)
	start();silk.clear();mist.clear();flock.begin()
	now=g.clock
	var r=g.relay
	# The V5 trails have their own lives. Finishing play control on arrival
	# must not erase a return cut or the second half of a teleport.
	if g.act!="soar" and not r.afterfall.is_empty():ascent(r.afterfall,g,r.fall_age/g.duration.soar)
	if g.act!="rift" and r.scar_age<g.duration.rift:
		slice_space({"mark":r.scar,"dir":r.scar_sign,"start":r.scar_start},g,r.rift_visual(r.scar_age/g.duration.rift))
	if g.act!="warp" and r.slip_age<g.duration.warp:
		blink({"start":r.slip_from,"stop":r.slip_to,"dir":r.slip_dir},r.slip_age/g.duration.warp,g)
	if r.active():moon(g,r)
	if r.armed(g):brand(r,g)
	if g.act in r.MOVES:
		var n=g.elapsed/g.duration[g.act]
		match g.act:
			"warp":blink(r,n,g)
			"rift":slice_space(r,g,r.rift_visual(n))
			"soar":
				ascent(r,g,n)
				landing_guide(r.landing,n,r.dir)
	flock.finish();silk.finish();mist.finish();end()
var sample_hand=Vector3.ZERO
var sample_held=false
