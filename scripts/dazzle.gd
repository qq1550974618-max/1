extends "res://scripts/foil.gd"
# All transient cues are in stage coordinates. No overpaint in the HUD.
var inkwork=preload("res://scripts/brocade.gd").new()
func _ready():
	super()
	add_child(inkwork)
	material_override.render_priority=2
var now=.0
func point(r,ang,z=.0):
	return Vector3(r*cos(ang),r*sin(ang),z)
func calligraphy(p,r,c,amp,t,n=7):
	ellipse(p,r,r,.0,.0,.0,.0085,c,amp,38)
	ellipse(p,r*.901,r*.901,.0,.0,.0,.005,c,amp*.88,38)
	for i in n:
		var a=TAU*i/n+t
		var q=p+point(r,a)
		var b=p+point(r*.529,a+PI/n)
		var end=p+point(r,a+TAU/n)
		thread(q,b,.008,c,.48*amp,1.,.74)
		thread(b,end,.008,c,.45*amp,1.,.77)
		gem(q,.071*r,.026*r,white,amp,a)
func gaze(enemy,g):
	var k=enemy.cadence()
	var mode=enemy.mode
	var pulse=.63+.34*sin(24.*k)
	var main=enemy.focus(0)
	var count=2 if enemy.boss else 1
	var colour=flame if mode!=2 else rose
	for j in count:
		var p=enemy.focus(j)
		var radius=(.21+.31*(1.-k))*(1.19 if enemy.boss else 1.)
		var power=smoothstep(.0,.23,k)
		calligraphy(p,radius,colour,power*.91,k*3.6,5)
		glow(p,.572,.416,colour,k*.283)
		bead(p,.076+.103*k,colour,power,-k*3.)
		for n in 8:
			var a=TAU*n/8.+3.*k
			var r=radius*(1.24+fposmod(.427*n-1.8*k,1.))
			var pos=p+point(r,a,.12)
			thread(pos,pos+point(.128,a-.23),.014,gold,k,.0)
	if mode==3:
		var mark=Vector3(enemy.position.x,.408,.0)
		var ribbon=smoothstep(.0,.273,k)
		for s in [-1.,1.]:
			var palm=enemy.focus(0 if s<.0 else 1)
			var down=mark+Vector3(.868*s,.07,.17)
			thread(palm,down,.047,rose,k,.14,.136)
			var tip=down+Vector3.RIGHT*s*10.63*ribbon
			thread(down,tip,.038,rose,.51*k,.36,1.)
			thread(down+Vector3.UP*.31,tip+Vector3.UP*.31,.013,flame,.554*k,.28,1.)
			for j in 14:
				var point1=down.lerp(tip,fposmod(k*.304+j/14.,1.))
				for h in [-1.,1.]:
					thread(point1,point1+Vector3(-.217*s,.127*h,.0),.027,rose,.87*ribbon,.12,.32)
			bead(down,.121+.059*k,flame,ribbon,now)
			glow(down,2.85,.321,rose,.34*k)
		return
	if mode==4:
		for i in 5:
			var x=enemy.target+[.0,-1.934,1.934,-3.878,3.878][i]
			var start=Vector3(x,.074,.0)
			var header=Vector3(x,5.374,.31)
			var power=smoothstep(.073*i,.286+.068*i,k)
			thread(start,header,.012,rose,.533*power,.43,.861)
			ellipse(start,.47,.579,.0,12.,.0,.022,flame,power,24)
			ellipse(header,.58-.28*k,.23,.0,.0,.0,.018,gold,power,22)
			feather(header+Vector3.UP*(1.-k),-PI*.5,.81*power,power)
			for j in 4:
				var needle=start.lerp(header,fposmod(.25*j-k*.486,1.))
				gem(needle,.017,.116,rose,power)
		return
	if mode==2:
		for offset in enemy.supports():
			var p=Vector3(enemy.target+offset,.052,.0)
			var w=.588
			ellipse(p,w,w,.0,18.,.0,.034,rose,.767,30)
			ellipse(p,w*(1.44-k*.42),w,.0,18.,.0,.022,flame,.81,26)
			glow(p,.91,.206,flame,.613*k)
			for i in 8:
				var a=TAU*i/8.+k*1.6
				var origin=p+Vector3(cos(a)*w,0.,sin(a)*w)
				var h=2.43*k*(.65+.35*sin(float(i)))
				thread(origin,origin+Vector3.UP*h,.066,rose,.56*k,.0,.3)
				gem(origin+Vector3.UP*h,.018,.076,flame,k,.0)
			bead(p+Vector3.UP*(2.51-2.*k),.15,rose,k,now)
		return
	# Traveling lozenges converge along the same launch directions as the shot.
	var spread=enemy.fan_angles() if mode==1 else [.0]
	for off in spread:
		var dest=Vector3(enemy.target,enemy.goal_y+off,.0)
		var origin=enemy.focus(1) if off>.0 else enemy.focus(0).lerp(enemy.focus(1),.5) if off==.0 else main
		if mode==0:
			origin=enemy.gem.global_position
			dest=origin+Vector3(enemy.dir*enemy.threat,.81-origin.y,-origin.z)
		var axis=dest-origin
		var theta=atan2(axis.y,axis.x)
		thread(origin,dest,.036,flame,.194*k,.82,.35)
		for i in 9:
			var u=fposmod(float(i)/9.+k*.37,1.)
			var pos=origin+axis*u
			gem(pos,.077,.013,flame,k*(.71+.22*sin(u*9.)),theta)
		if mode==1:
			ellipse(dest,.136,.136,.0,.0,.0,.014,flame,pulse*k,21)
			glow(dest,.39,.36,rose,.21*k)
			bead(dest,.095,gold,k,.0)
func shot(w):
	var p=w[0]
	var owner=w[3]
	var t=w[2]
	var power=smoothstep(.0,.053,t)
	var vel=w[1]
	var a=atan2(vel.y,vel.x)
	var dir=vel.normalized()
	var side=Vector3(-sin(a),cos(a),.0)
	var color=flame if owner==1 else blue
	var accent=rose if owner==1 else lilac
	if owner==1 and vel.y< -6.:feather(p,a,.871,power)
	var l=(1.02 if owner else 1.92)*power
	var r=.15 if owner else .106
	var b=p-dir*l
	if owner==0 or owner==2:
		var dr=(1.124 if owner==0 else 1.324)*power
		var shade=5 if owner==0 else 2
		var n=Vector3.BACK
		var angle=t*7.
		# Two tips leave independent braids that twist around the flight path.
		for j in [-1.,1.]:
			var root=p+dir*.136
			var a1=root+side*dr*.938*j
			var a2=root+side*dr*1.38*j-dir*dr*1.05
			var tail=p-dir*dr*(1.83+.274*j)+side*dr*j*(.47+.31*sin(angle))
			inkwork.curve(tail,a2,a1,root,.0,1.,dr*.274,power,3 if j<0. else shade,t*4.,n,22)
			for k in 12:
				var f=fmod(k*.271+t*1.87,1.)
				var s1=f*7.9+angle*j
				var b1=p-dir*(f*2.46)+side*(j*.39*cos(s1)+(1.-f)*.51*j)+n*.48*sin(s1)
				gem(b1,(1.-f)*.115,.019,gold if k%3==1 else ice,power*(1.-f),a+sin(s1)*.42)
		inkwork.begin(shade,t*2.5)
		for j in 43:
			var u=j/42.
			var v=u*2.-1.
			var o=side*v*dr
			var bow=p+o-dir*((1.14-.21*v)*v*v*dr-.143)+n*.213*v
			var wid=pow(maxf(.0,sin(u*PI)),.836)*dr
			inkwork.pair(bow+dir*wid*.139,bow-dir*wid*.824,u,power)
		glow(p,.37,.718,accent,.238*power,a)
		bead(p,.137,gold,.83*power,t*9.)
		return
	glow(p,.623,.51,color,.311*power,a)
	glow(p-dir*l*.35,l,r*1.21,accent,.74*power,a)
	thread(p,b,r*.92,color,.94*power,.0,.074)
	thread(p,b,.025,white,power,.0,.22)
	gem(p,.276,.077,white,power,a)
	gem(p,.252,.054,ice,power,a)
	bead(p,r*1.03,color,power,t*8.)
	for side1 in [-1,1]:
		var u=p+dir*.157
		for i in range(1,15):
			var x=float(i)/14.
			var theta=side1*1.57+t*17.-x*7.
			var sw=(.41+x*.74)*r*side1*sin(PI*x)
			var pp=p-dir*(x*l-.164)+side*(sw+r*x*sin(theta))+.22*Vector3.BACK*x*cos(theta)
			thread(u,pp,.013,color,power*(1.-x),.92,1.)
			u=pp
		patch(p+dir*.056,p+side*side1*.046,p-dir*.226+side*.163*side1,p-dir*.428+side*.125*side1,flame,power,.42,false)
func blast(pos,r,c,power,side,angle,u):
	var k=pow(1.-u,1.63)
	var a=angle if side>=0 else PI-angle
	var d=point(1.,a)
	var h=point(1.,a+PI*.5)
	var q=sqrt(u)
	var s=r*(.56+.53*q)
	# The leading chip and the curved spray inherit the direction of the hit.
	glow(pos,s*1.19,s*.76,c,.21*k,a)
	glow(pos,s*1.93,s*.047,white,.831*k,a)
	for i in 10:
		var theta=TAU*i/10.+.93*sin(4.16*i)+a*.41
		var v=point(1.,theta,sin(7.*i)*.25)
		var stretch=.56+.37*sin(5.46*i)+.72*pow(absf(v.dot(d)),3.1)
		var root=pos+v*s*(.06+.96*q)*stretch
		var tip=pos+v*s*(.63+1.11*q)*stretch
		var wide=.024*k+.017
		thread(root,tip,wide,c,k,.14,.02)
		thread(root,tip,wide*.385,white,k,.2,.04)
	for j in [-1.,1.]:
		var root=pos+h*j*s*.041
		var l=root+(h*j*.341+d*.95)*s
		var m=root+(h*j*1.05+d*.72)*s
		var p=root+(h*j*1.29-d*.57)*s
		inkwork.curve(root,l,m,p,q*.92,minf(1.,.25+q*1.63),s*.186,k,2 if j>0. else 1,u*.52,Vector3.BACK,12)
		gem(pos+h*j*s*(.374+.89*q),s*.135,.027,gold,k,a+1.31)
func burst(a):
	var kind=a[0]
	var pos=a[1]
	var t=a[6]
	var size=a[4]
	var side=a[5]
	var col=a[3]
	var u=clampf(t/a[2],.0,1.)
	var k=1.-u
	var seed_a=a[8]
	var mass=a[9]
	var vel=a[7]
	var s=sin(PI*u)
	match kind:
		"burst":blast(pos,size,col,k,side,seed_a,u)
		"star":
			bead(pos,size*(1.-.32*u),gold,k*k*.67,.092+u*.53)
			glow(pos,1.26*size,1.11*size,col,.173*k)
		"spark","drop","dust","mist","shard":
			var shard=kind=="shard"
			var spark=kind=="spark"
			var g=7.3 if spark else 4.52 if shard else 11.43
			var v=vel*((1.47 if spark else .63 if shard else .817)*size)
			if kind=="dust" or kind=="mist":v.y*=.32;g=1.87
			var st=t+(.019+mass*.011 if spark else .021 if shard else .0)
			var p=pos+v*st/(1.+st*(2.72 if spark else 1.54))+Vector3.DOWN*g*t*t
			if p.y<.007 and not spark:p.y=.013-.24*p.y
			if p.y<-.15:return
			if spark or kind=="drop":
				var h=(v/(1.+t*(2.72 if spark else 1.54))-Vector3.UP*t*g*2.)
				var dir=h.normalized()
				var q=p-dir*minf((.43 if spark else .113)*size,h.length()*(.054 if spark else .025))*k
				thread(p,q,(.019 if spark else .013)*mass*size,col,(.94 if spark else .79)*k,.15,.23)
				if spark:glow(p,.081*size*k,.074*size*k,col,.193*k)
				if seed_a>.0:gem(p,.018*k*size,.009*k*size,white,k,seed_a)
			elif shard:
				var angle=seed_a+mass*t*7.
				var r=mass*size*(.032+.07*s)*k
				var v1=point(r,angle)
				var v2=point(r*.316,angle+PI/2)*cos(t*14.+seed_a)
				patch(p-v1,p+v2,p+v1,p-v2,col,k,.26,false)
				thread(p-v1,p+v2,.008,white,k,.92)
				if mass>1.25:glow(p,.11,.1,col,.39*k)
			else:
				var r=(.134+.293*sqrt(u))*mass*size
				glow(p,r*1.64,r,col,k*.157,seed_a*.14)
				ellipse(p,r*.84,r*.53,.0,.0,.047*side,.012,ice,k*.37,9,seed_a+.7*u,1.213)
		"ring","ground":
			var r=(.173+.91*sqrt(u))*size
			var splash=kind=="ground" or pos.y<.53
			var z=9.11 if splash else .51
			ellipse(pos,r,r,.0,z,.0,.02*k+.006,col,.822*k,41)
			ellipse(pos,r*.79,r*.795,.0,z,.0,.091,col,.281*k,42)
			if splash:
				for i in [-1.,1.]:
					glow(pos+Vector3.RIGHT*i*r,.811,.052,col,k)
					thread(pos+Vector3.RIGHT*r*i*.71,pos+Vector3.RIGHT*r*i*1.42,.023,col,k,.03,.1)
		"dash":
			for i in 18:
				var origin=pos+Vector3(side*(1.07*u+.28*sin(i*7.)),-.64+.047*i,.26*cos(i*2.7))
				var end=origin+Vector3(side*(.35+u*2.67+.56*sin(i*6.72)),.13*sin(i*21.7)*sin(u*PI),.02)
				thread(origin,end,.023 if i%4 else .071,col,.072*k,6.,.4)
			for i in 3:
				var w=.56+.031*i+.301*sqrt(u)
				ellipse(pos+Vector3(side*(.436*i+.827*u),.0,.14),w,w,2.71,.0,-.13*side,.023,col,k*.71,26,u*1.8+i*1.83,3.38)
		"bloom":
			var radius=.59+5.91*pow(u,.57)
			var center=pos+Vector3.FORWARD*.72
			ellipse(center,radius,radius,.0,1.78,.12,.097*k,flame,k*.54,57)
			for i in 16:
				var theta=TAU*i/16.+u*.77
				var edge=center+point(radius,theta)
				edge.z+=sin(theta*3.)*.89
				gem(edge,radius*.13,.049*size,gold,k,theta)
				bead(edge,.213,gold,k,theta)
				thread(center.lerp(edge,.693),edge,.016,white,k,.52)
				thread(center.lerp(edge,.463),edge,.18,gold,k*.24,.16)
		"pillar":
			var origin=Vector3(pos.x,.014,pos.z)
			var r=size*(.174*k+.077) if col.b>.5 else size*(.327*k+.113)
			var high=6.64
			glow(origin+Vector3.UP*2.,r*2.37,high,col,.343*k)
			thread(origin,origin+Vector3.UP*high,r*.31,col,.712*k,.32,.761)
			ellipse(origin,r*1.6,r*1.6,.0,11.,.0,.045,col,k,24)
			for i in 10:
				var a1=TAU*i/10.+u*5.
				var low=origin+Vector3(cos(a1)*r,sqrt(u)*1.69*absf(sin(5.*i)),sin(a1)*r)
				var top=low+Vector3.UP*(2.31+3.19*absf(sin(5.1*i)))
				thread(low,top,.015,col,k*.71,.14,.45)
				bead(low,.11,white,k,u*4.)

func feather(o,a,r,k):
	var s=Vector3(cos(a),sin(a),0.)*r
	var n=Vector3(-sin(a),cos(a),.0)*r
	var root=o-s
	thread(root,o+s*.212,.025,white,k,.94,.34)
	for d in [-1.,1.]:
		var left=root
		var right=root
		for j in 13:
			var u=j/12.
			var p=root.lerp(o+s*.145,u)
			var q=p+n*d*(.016+.149*pow(maxf(.0,sin(PI*u)),.878))-.113*s
			if j>0:
				patch(left,right,q,p,flame,k*.778,1.,false)
				thread(right,q,.014,rose,k,1.,1.)
				if j%2==0:thread(p,q-s*.151,.012,gold,k,.41,.24)
			left=p;right=q
func tidal(e):
	var t=clampf(e.timer/.792,.0,1.)
	var k=1.-smoothstep(.65,.971,t)
	var r=1.209+12.041*t
	for s in [-1.,1.]:
		var center=Vector3(e.combo+s*r,.427,.0)
		var back=center-Vector3.RIGHT*s*minf(4.13,r)
		var a=back;var b=back
		# Low curling crest. Projectiles, foam and slope share the hit radius.
		for j in 41:
			var u=j/40.
			var v=pow(u,2.)
			var p=back.lerp(center,u)+Vector3(.0,-.352+.19*u+.133*sin(PI*u*3.-now*6.),.016)
			var curve=p+Vector3(s*(u-1.)*.223,v*(1.07+.13*sin(PI*u*2.5)),.013)
			if j>0:
				patch(a,b,curve,p,rose,.446*k*v,1.,false)
				thread(b,curve,.037,flame,k*u,1.,1.)
				thread(a,p,.07,rose,k*v,1.,1.)
			a=p;b=curve
		bead(center,.136,flame,k,now*.73)
		glow(center,.641,.741,rose,k*.257)
		for j in 9:
			var at=center+Vector3(-s*fposmod(j*.313+now*7.,1.)*1.821,sin(4.372*j+now*7.1)*.275,.11)
			thread(at,at+Vector3(-s*.64,.26,.0),.024,gold,k,.0,.21)
func sigil(e):
	var point=e.gem.global_position
	var r=.89+.042*sin(now*3.17)
	for j in 3:
		var a=j*TAU/3.+now*.836
		var aim=point+Vector3(.0,.0,.299)
		ellipse(aim,r,r,.121,.139,.0,.022,mint,.861,32,a,1.651)
		gem(aim+Vector3(cos(a),sin(a),0.)*r,.043,.148,ice,.71,a)
# Collect small reflected lights from around the hem into the two moving palms.
# The orbit lives in stage space, and the floor glint sits on the walking plane.
func restoration(g):
	var dance=g.girl.dance
	var w=smoothstep(.0,.96,dance.mend_weight)
	if w<.006:return
	var t=dance.mend_phase
	var wave=.5+.5*sin(t*3.12-.66)
	var tint=Color(.53,1.,.883)
	var warm=Color(1.,.92,.68)
	var origin=g.girl.position
	var heart=g.girl.grip.lerp(dance.hand_position,.69)+Vector3(.101*g.facing,.039,.133)
	var heel=origin+Vector3.UP*.028
	glow(heel,.654,.092,tint,.286*w)
	for i in 3:
		var rad=.461+.034*cos(t*2.93+i*1.62)
		ellipse(heel,rad,rad,.0,14.,.0,.009,tint,.48*w,17,i*TAU/3.+t*.836,1.287)
	glow(heart,.132,.146,tint,(.178+.082*wave)*w)
	# A little folded butterfly dances over the cupped hand. Its outer wings
	# face slightly away from the lens, and open on a quicker beat than breathing.
	var beat=.5+.5*sin(t*11.4+.434*sin(t*3.12))
	var span=.58+.42*beat
	for side in [-1.,1.]:
		var angle=side*(.47+.41*beat)
		var center=heart+Vector3(.07*sin(angle),.069*cos(angle),-.024)
		ellipse(center,.029*span,.074,-side*.42,-.26,-angle,.006,tint,.58*w,15)
		gem(center,.022*span,.069,tint,.27*w,-angle)
		gem(center,.008,.053,warm,.55*w,-angle+.06*side)
		var low=heart+Vector3(side*.041*span,-.009,.0)
		ellipse(low,.023*span,.046,side*.244,-.16,-side*1.958,.005,tint,.6*w,12)
		gem(low,.015,.045,warm,.28*w,-side*1.958)
		gem(heart+Vector3(.141*sin(angle),.126*cos(angle),-.022),.008,.013,white,.79*w,-angle)
	bead(heart,.03+.008*wave,white,.55*w,t*.48)
	for i in 19:
		var s=fposmod(i*.618034+t*(.453+.142*sin(i*1.7)),1.)
		var a=3.213*i+s*3.62+t*.86
		var rise=smoothstep(.0,1.,s)
		var gather=smoothstep(.442,1.,s)
		var reach=(.396+.142*sin(i*4.7)+.161*sin(PI*s))*(1.-gather)
		var q=origin.lerp(heart,rise)+Vector3(cos(a)*reach,.046+.113*sin(s*PI*1.32+i*.9)*(1.-s),sin(a)*reach)
		var intensity=w*sin(s*PI)*(.55+.23*wave)*(1.-smoothstep(.64,.94,s))
		var hue=warm if i%3==0 else tint
		if i%4==0:bead(q,.031+.012*cos(a),hue,intensity,a*.49)
		else:
			gem(q,.008,.026,hue,intensity,.26*cos(a))
			glow(q,.045,.059,hue,.106*intensity)
func display(g):
	start()
	inkwork.clear()
	now=g.clock
	if g.girl.dance.mend_weight>.0 and g.score.cue=="":restoration(g)
	for e in g.enemies:
		if not e.alive or absf(e.position.x-g.camx)>14.:continue
		if e.ward>0:sigil(e)
		if e.state=="sweep" and not e.boss:tidal(e)
		if e.state=="wind" and not e.boss:gaze(e,g)
		elif e.state=="dive":
			var pos=e.focus(0)
			for j in 9:
				var offset=Vector3(-.11*e.dir,.14*(j-4),sin(j*4.)*.39)
				var origin=pos+offset
				var end=origin+Vector3(-e.dir*(1.+.72*cos(j*3.12)),.38,.0)
				thread(origin,end,.025,flame,.61,.0)
				glow(origin,.221,.071,flame,.43,-.23*e.dir)
	for w in g.waves:shot(w)
	for a in g.events:burst(a)
	inkwork.finish()
	end()
