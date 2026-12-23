extends Node3D
const Q_SCALE=preload("res://scripts/star_blade.gd").FX_SCALE
# Lise's cloth, palms, hit events and ornaments have the same 60 Hz playhead.
const Brush=preload("res://scripts/tide_brush.gd")
const Whale=preload("res://scripts/leviathan.gd")
const AZURE=Color(.173,.678,.98)
var charged=false
var charge_level=.0
const GOLD=Color(1.,.543,.128)
const FROST=Color(.183,.85,1.)
const BLUE=Color(.063,.364,.947)
const PALE=Color(.963,.924,.816)
const PEARL=Color(.542,.966,1.)
const Z=Vector3.BACK
const Y=Vector3.UP
var X=Vector3.RIGHT
var glint=.0
var t=-1.
var serial=-1
var air=Brush.new()
var fore=Brush.new()
var beast=Whale.new()
var lamp=OmniLight3D.new()
var time=.0
var side=1
var start=Vector3.ZERO
var aim=Vector3.ZERO
var angle=.0
var floor_y=.0
var A=Vector3.ZERO
var B=Vector3.ZERO
var wrist=Vector3.ZERO
var palms=[[],[]]
var leave=[Vector3.ZERO,Vector3.ZERO]
var rings=[]
var phase_out=false
var grain=PackedFloat32Array()
var lip=Vector3.ZERO
var notched=Vector3.ZERO
var last_clock=-1.
var visible_weight=1.
var fade_rate=.0
func setup():
	name="Cadenza"
	for p in [air,fore]:add_child(p)
	air.mount(-2)
	fore.mount(6,true)
	add_child(beast)
	beast.build()
	add_child(lamp)
	lamp.shadow_enabled=false
	lamp.omni_range=5.31
	lamp.light_energy=.0
	lamp.light_specular=.128
	lamp.omni_attenuation=1.61
	var seed_bank=RandomNumberGenerator.new()
	seed_bank.seed=26551
	for k in 1024:grain.append(seed_bank.randf())
	clear()
func clear():
	empty()
	rings.clear()
	for p in palms:p.clear()
	glint=0.
func empty():
	t=-1.
	serial=-1
	phase_out=false
	beast.visible=false
	lamp.light_energy=.0
	air.empty();fore.empty()
func release(forced):
	if serial<0:return
	phase_out=true
	fade_rate=8.3 if forced else 2.56
func launch(s):
	empty()
	serial=s.id
	side=s.dir
	X=Vector3(side,0,0)
	start=s.start
	aim=s.aim
	t=.0;visible_weight=1.
	lip=start
	for p in palms:p.clear()
func tick(dt):
	time+=dt
	glint=maxf(.0,glint-dt*5.)
	for b in rings:b[0]+=dt
	while not rings.is_empty() and rings[0][0]>.61:rings.pop_front()
	if phase_out:
		t+=dt*60.
		visible_weight=maxf(.0,visible_weight-dt*fade_rate)
		if visible_weight<=.0:empty()
func burst(pos,idx,j,heavy,direction,full=false):
	glint=1.33 if heavy else .72
	rings.append([.0,pos,idx,j,heavy,direction,full])
	if rings.size()>14:rings.pop_front()
func pose(g,s):
	t=s.frame
	aim=s.aim
	angle=s.bend
	charged=s.charged
	charge_level=s.arch_power()
	floor_y=maxf(.0,g.height_at(aim.x))
	var left=g.girl.arms[0 if side>0 else 1][2]
	var right=g.girl.arms[1 if side>0 else 0][2]
	A=left.to_global(Vector3(0,-40,3))
	B=right.to_global(Vector3(0,-40,3))
	wrist=right.global_position
	for j in 2:
		var p=A if j==0 else B
		if t<=[32.,57.][j]+.51 or palms[j].is_empty():leave[j]=p
		if palms[j].is_empty() or t-palms[j][-1][0]>.9:
			palms[j].append([t,p])
			if palms[j].size()>24:palms[j].pop_front()
	if serial==1 and t<134.:
		lip=B.lerp(wrist,.52)+X*.086+Y*.018+Z*.01
		notched=A
func win(a,b,c,d):
	return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))*visible_weight
func shimmer(k):
	return grain[k&1023]
func shine(at:Vector3,hue:Color,energy):
	lamp.position=at+Z*.84
	lamp.light_color=hue
	lamp.light_energy=energy*visible_weight
	glint=maxf(glint,energy*.71)
func display(g,s):
	if serial<0 and not s.bolt and rings.is_empty() and not s.blade.live():
		if air.visible or fore.visible:empty()
		return
	if is_equal_approx(last_clock,time):return
	last_clock=time
	air.begin(time)
	fore.begin(time)
	lamp.light_energy=.0
	if serial==0:threads()
	elif serial==1:archery()
	elif serial==2:marine()
	if s.bolt:arrow_flight(s.bolt)
	s.blade.draw(self)
	for b in rings:blossom(b)
	air.finish();fore.finish()
# A gold-white shaft breaks through the target. Two alternating fans
# expand across its axis and fade before the next follow-through.
func arrow_light(p,dir,beat,life,full):
	var age=clampf(life/.337,.0,1.)
	if age>=1.:return
	var high=[1.18,.61,.96][beat]*(1. if full else .49)
	var flash=high*(1.-smoothstep(.011,.176,life))
	var ray=Vector3(dir,.082*(1.-beat),.046).normalized()
	var cross_dir=Vector3(-ray.y,ray.x,.0)
	var open=1.-pow(1.-age,4.)
	var tail=high*(1.-age)*(1.-age)
	fore.glow(p,3.83+1.81*open,1.26+.41*open,GOLD,flash*(.62-.17*float(beat==0)))
	fore.glow(p+Z*.07,1.68,1.74,PALE,flash*(.64-.23*float(beat==0)))
	fore.ray(p-ray*(.6+open*.85),p+ray*(1.29+open*2.03),.071*high,PALE,flash*1.95)
	for side in [-1.,1.]:
		var wing=side*(1.03+.46*high)
		var center=p+Z*.12
		var arc_base=center-ray*(.18+.47*open)
		var end=center+ray*(.28+open*1.19)+cross_dir*wing*(.21+open)
		var belly=arc_base+cross_dir*wing*(.32+open)
		fore.bow(arc_base,belly,belly.lerp(end,.57)+cross_dir*wing*.21,end,.054*high,GOLD,tail*1.76,.0,.71,18)
		fore.bow(arc_base,belly,belly.lerp(end,.57)+cross_dir*wing*.21,end,.019,PALE,tail*2.4,.0,.68,18)
		for i in 5:
			var a=.21+i*.192+beat*.139
			var branch=ray*cos(a)+cross_dir*sin(a)*side+Z*shimmer(i+beat)*.31
			var tip=p+branch*(.29+open*(1.25+1.58*shimmer(19*i+beat+4)))
			fore.ray(tip-branch*(1.-age)*.79,tip,.021*high,PALE if i%2 else GOLD,tail*1.86)
			if i%2:fore.star(tip,.137*high,PALE,tail,.16*i)
# The core opens at impact, then splits along three curved paths.
func blossom(b):
	var life=b[0]
	var p=b[1]+Z*.16
	var id=b[2]
	var dir=b[5]
	if id==1:arrow_light(p,dir,b[3],life,b[6])
	var paint_scale=Q_SCALE if id==0 else 1.
	var k=(1.26 if b[4] else .75)*(Q_SCALE if id==0 else 1.64 if id==2 or b[6] else 1.24)
	var hue=[AZURE,GOLD,FROST][id]
	var hot=[PEARL,PALE,PEARL][id]
	var age=clampf(life/.56,.0,1.)
	var size=1.-pow(1.-age,3.)
	var amount=pow(1.-age,2.)
	if amount<.002:return
	var alpha=1.-smoothstep(.0,.12,life)
	fore.glow(p,k*.91,k*.74,hue,(.635 if id==1 else .912)*amount)
	fore.star(p+Z*.02,k*(.28+.69*alpha),hot,alpha+.387*amount,dir*(.29+b[3]*1.8))
	for i in (24 if b[4] else 13):
		var j=i*3+b[3]*109
		var q=(shimmer(j)*2.-1.)*3.11
		var vel=Vector3(dir*(cos(q)+.413),sin(q),-.18+shimmer(j+1)*.64)
		var end=p+vel*(k*(.12+1.13*shimmer(j+2))*size)-Y*age*age*.368*paint_scale
		var tail=end-vel*(1.-age)*minf(size,.28)*k
		fore.ray(tail,end,(.008+.017*shimmer(j+2))*k,hot if i%3 else hue,amount*1.41)
	for i in 2:
		var a=i*PI-time*3.
		fore.arc(p,X*k*(.13+size*.71),Y*k*(.14+size*.82)+Z*.31*paint_scale,a,a+2.57,.052*paint_scale*(1.-age),hue,amount*.94,1.,.7,18)
func wake(gap,span,amount,hue,gain=1.):
	if amount<.002:return
	var p=start+X*gap+Z*.06
	for i in 4:
		var a=i*1.76-t*.016
		air.arc(p,X*span*gain,(Y*(.08+.08*span)+Z*span*.91)*gain,a,a+2.31,(.022+.012*i)*gain,hue,amount*(1.-i*.173),.0,.9,26)
	for i in 23:
		var k=i*4
		var u=fposmod(t*.011+shimmer(k+1),1.)
		var ang=shimmer(k)*TAU
		var dir=(X*cos(ang)+Z*sin(ang))*(.51+.52*shimmer(k+2))
		var h=p+(dir*span*u+Y*4.*u*(1.-u)*(.023+.169*shimmer(k+3)))*gain
		fore.ray(h,h+(-dir*.13+Y*.03)*gain,.012*gain,hue,amount*.64*sin(u*PI))
func plume(j,w,hue,opacity):
	if palms[j].size()<3 or opacity<.001:return
	var p=PackedVector3Array()
	for h in palms[j]:
		if t-h[0]<13.5:p.append(h[1])
	if p.size()>2:
		air.stroke(p,w,hue,opacity,1.,.7,.86)
		air.stroke(p,w*.23,PALE,opacity*.46)
func threads():
	var k=win(3.,19.,32.,47.)
	if k<.001:return
	wake(.24,.8,k,PEARL,Q_SCALE)
	plume(0,.169*Q_SCALE,AZURE,k)
	plume(1,.058*Q_SCALE,PEARL,.58*k)
	fore.arc(A,(X*.46+Y*.11)*Q_SCALE,(Y*.48+Z*.25)*Q_SCALE,t*.152,t*.152+4.,.112*Q_SCALE,AZURE,k*1.48,1.)
	fore.arc(A,(X*.456+Y*.12)*Q_SCALE,(Y*.472+Z*.25)*Q_SCALE,t*.152+.21,t*.152+3.83,.018*Q_SCALE,PEARL,k*1.52)
	fore.star(A,(.067+.107*k)*Q_SCALE,PEARL,k,t*.16)
	shine(A,AZURE,k*.54)

# The released shaft keeps its own coordinate system after a dash,
# a turned shot, or a different skill. No dependency on the bow pose.
const STRING_FREE=138.
func arrow_flight(b):
	var k=b.key
	var axis=Vector3(b.dir,b.slope,.009).normalized()
	var rise=Vector3(-b.dir*b.slope,1.,.0).normalized()
	var strength=1.-smoothstep(148.,154.,k)
	var head=b.tip
	var full=b.full
	if strength>.001:
		var span=minf(b.origin.distance_to(head),5.56 if full else 3.94)
		var tail=head-axis*span
		var size=1.36 if full else 1.
		var roll=(k-134.)*.38
		air.bow(tail,tail.lerp(head,.24)+rise*.073,tail.lerp(head,.77)-rise*.06,head,.402*size,GOLD,strength*1.22,1.,.91)
		fore.ray(tail,head,.078*size,GOLD,1.48*strength,2.)
		fore.ray(tail.lerp(head,.12),head,.029*size,PALE,1.71*strength)
		for sign_y in [-1.,1.]:
			var wing=rise*sign_y*size
			var root=head-axis*.41
			fore.bow(head,root+wing*.06,root-axis*.31+wing*.36,root-axis*.78+wing*.31,.104,PALE,strength*1.76,1.)
			fore.bow(head,root+wing*.07,root-axis*.39+wing*.39,root-axis*1.21+wing*.17,.064,GOLD,strength*1.58)
			if full:
				fore.bow(root,root+wing*.54,tail.lerp(head,.64)+wing*.73,tail.lerp(head,.28)+wing*.41,.097,GOLD,strength*1.58,1.)
			var plume=PackedVector3Array()
			for j in 24:
				var u=j/23.
				var theta=roll-u*6.18
				plume.append(head.lerp(tail,u)+(wing*cos(theta)+Z*sign_y*sin(theta))*(.245*size*sin(u*PI)))
			air.stroke(plume,.125*size,GOLD,strength*1.45,1.)
			fore.stroke(plume,.027,PALE,strength*1.22)
		fore.glow(head,.97*size,.59*size,GOLD,.88*strength)
		fore.star(head,.36*size,PALE,1.8*strength,b.slope*b.dir)
		for j in 3:
			var u=clampf((k-134.-j*1.5)/10.5,.0,1.)
			if u<=.0 or u>=1.:continue
			var p=b.origin+axis*(.12+u*u*(1.34+.18*j))
			var start_angle=roll+j*PI
			fore.arc(p,(axis*.3+Z*.91)*u,rise*(1.26*u*size),start_angle,start_angle+5.27,.062,GOLD,sin(u*PI)*1.31)
	if not b.caught:return
	for j in 2:
		var u=clampf((k-156.-11.*j+8.)/16.,.0,1.)
		if u<=.0 or u>=1.:continue
		var cross_axis=(axis*.61+rise*(.94 if j==0 else -.94))*(1.59 if full else 1.18)
		var a=cross_axis*(1.54*smoothstep(.0,.7,u))
		var p=b.mark+Z*.09+cross_axis*(1.47-2.94*smoothstep(.02,.91,u))
		fore.bow(p,p+a*.45-axis*.252,p+a*.93-axis*.081,p+a*1.21,.213,GOLD,1.82*sin(u*PI),1.)
		fore.bow(p,p+a*.45-axis*.252,p+a*.93-axis*.081,p+a*1.21,.055,PALE,1.76*sin(u*PI))
		fore.star(p,.292,PALE,sin(PI*u)*1.6,k*.082)

func archery():
	var deploy=win(19.,51.,138.,177.)
	var charge=smoothstep(43.,133.,t)
	var aim_dir=(X+Y*angle+Z*.009).normalized()
	var rise=(Y-X*angle).normalized()
	var middle=B.lerp(wrist,.52)+X*.086+Y*.018+Z*.01
	if t>=134.:middle=lip.lerp(middle,smoothstep(137.,169.,t))
	var scal=(.755+.296*charge)*deploy*(1.+.18*charge_level)
	var cord=A.lerp(middle+aim_dir*.014,smoothstep(133.,STRING_FREE,t))
	if t>=STRING_FREE and t<=154.:
		cord+=aim_dir*(.067*sin((t-STRING_FREE)*1.67)*(1.-smoothstep(STRING_FREE,154.,t)))
	var string_flash=win(124.,134.,136.,147.)
	if deploy>.001:
		var pin=middle+aim_dir*(.242*scal)-Z*.24
		# Layered recurve limbs in the wrist's moving frame. The nock point is
		# attached to the other hand until the five-frame string release.
		for signum in [-1.,1.]:
			var pp=PackedVector3Array()
			var inside=PackedVector3Array()
			for k in 33:
				var r=k/32.
				var dx=.067*sin(r*PI*1.731)-.427*pow(r,1.481)+.091*pow(r,7.)
				var p=middle+(aim_dir*dx+rise*(r*signum)+Z*(.02*sin(r*PI)))*scal
				pp.append(p)
				inside.append(p+(aim_dir*(.064-.139*sin(r*6.78))*scal)*sin(PI*r))
			fore.stroke(pp,.096,GOLD,1.78*deploy,1.,.413)
			fore.stroke(pp,.031,PALE,1.86*deploy,.0,.411)
			fore.stroke(inside,.021,GOLD,1.11*deploy,.0,.36)
			for k in [12,19,28,32]:
				fore.star(pp[k],(.097 if k<32 else .159)*scal,PALE,.85*deploy,t*.034*signum)
			var h=(pp[-1]-cord)
			fore.bow(cord,cord+h*.32,cord+h*.8,pp[-1],.011+.012*charge,GOLD,(.9+.55*charge)*deploy,.0,.046,12)
			# Feather vanes behind the limb are tapered at both ends.
			for k in 3:
				var a=pp[18+k*3]
				var end=a+(rise*signum*(.31-.06*k)-aim_dir*(.45-.101*k))*scal
				air.bow(a,a-aim_dir*.043,end+aim_dir*.153-Y*.083*signum,end,.047-k*.009,GOLD,.784*deploy,1.)
		var circle_size=(.765+.219*charge)*deploy
		for j in 4:
			var a=PI*.5*j+t*.021
			var upright=rise*circle_size
			var sideways=(aim_dir*.37+Z*.818)*circle_size
			air.arc(pin,sideways,upright,a,a+1.19,.036,GOLD,.73*deploy)
			air.arc(pin,sideways*1.064,upright*1.064,a+.17,a+1.362,.011,PALE,.83*deploy)
		var gem=pin+Z*.239
		fore.glow(gem,.52,.56,GOLD,(.19+.33*charge)*deploy)
		var nock=win(48.,55.,131.,135.)
		fore.glow(cord,.277,.19,GOLD,nock*.87)
		fore.star(cord,.16+.13*charge,PALE,nock)
		for i in 56:
			var a=TAU*shimmer(i)+t*.016
			var u=fposmod(t*.015+shimmer(i+101),1.)
			var h=1.841*(1.-u)
			var p=gem+((aim_dir*.83+Z*.76)*cos(a)+rise*sin(a))*h-aim_dir*h*.57
			air.ray(p,p.lerp(gem,.19),.008+.012*shimmer(i+219),GOLD,charge*deploy*.96*sin(PI*u))
			if i%7==0:air.star(p,.077,PALE,charge*deploy*sin(PI*u),a)
		wake(.12,1.+charge*.52,deploy*.68,GOLD)
	if charge_level>.39:
		var weight=smoothstep(.39,.94,charge_level)*win(45.,103.,134.,148.)
		for d in [-1.,1.]:
			var flare=middle+rise*d*.921*scal-aim_dir*.257
			var out=flare+rise*d*.52-aim_dir*.591
			fore.bow(middle,middle+aim_dir*.285+rise*d*.583,flare,out,.085,GOLD,weight*1.42,1.)
			fore.bow(flare+aim_dir*.039,flare+rise*d*.23,out,out-aim_dir*.384,.033,PALE,weight*1.05)
			fore.star(flare,.147,PALE,weight*1.27,t*.028)
		fore.star(middle+aim_dir*.34,.256+.28*string_flash,PALE,weight*1.53,angle)
		shine(middle,GOLD,.92*weight)
	if t>44. and t<134.:
		var nock=smoothstep(44.,65.,t)*visible_weight
		var head=middle+aim_dir*.51
		fore.ray(cord,head,.064,GOLD,1.58*nock,2.)
		fore.ray(cord,head,.021,PALE,1.78*nock)
		for d in [-1.,1.]:
			var fletch=head-aim_dir*.303+rise*d*.105
			fore.ray(fletch,head,.052,PALE,nock*1.52,2.)
		fore.star(head,.245+.28*string_flash,PALE,nock*1.27,angle)
	fore.glow(lip,1.47,1.18,GOLD,string_flash*.87)
	wake(.136,1.37,win(128.,136.,142.,167.),GOLD)
	shine(middle,GOLD,deploy*(.519+.601*charge)+string_flash*1.098)
func marine():
	var swell=win(3.,42.,298.,369.)
	var surge=win(47.,90.,186.,267.)
	var descent=win(246.,283.,297.,327.)
	var center=aim+Y*.34-Z*.98
	var hands=A.lerp(B,.5)
	var prayer=win(6.,26.,68.,107.)
	# Light held in the palms travels out in conchoidal arcs, then the
	# outer spray folds back into the upward breach.
	var tide=win(12.,54.,97.,156.)
	if tide>.001:
		for j in range(3):
			var f=clampf((t-11.-12.*j)/103.,.0,1.)
			var radius=.19+(1.-pow(1.-f,2.8))*(2.9+.62*j)
			var a=.034*t+j*1.97
			var at=start+Y*(.038+.127*j+pow(f,3.)*.76)
			var r=X*radius
			var u=(Y*.146+Z*.719)*radius
			air.arc(at,r,u,a,a+4.95,.153,FROST,tide*.56,1.,.86,46)
			air.arc(at,r*.987,u*.984,a+.34,a+4.73,.029,PEARL,tide*.947,.0,.7,46)
			var crest=at+r*cos(a+4.24)+u*sin(a+4.24)
			air.star(crest,.091,GOLD,tide*.75,a)
			for d in [-1.,1.]:
				var low=start+X*radius*d+Y*.082
				var tip=hands+X*d*(.38+.125*j)+Y*(.67+1.61*f)
				air.bow(low,low+Y*(1.1+.15*j)-X*d*.2,tip+X*d*1.56-Y*1.34,tip,.083 if j==1 else .027,PEARL if j!=1 else BLUE,tide*(.619+.2*sin(j*3.+t*.04)),1.)

	fore.glow(hands,.716,.747,PEARL,prayer*.602)
	fore.star(hands,.336,PALE,prayer*.95,t*.057)
	var ground=start+X*.114
	var sink=aim
	sink.y=floor_y
	beast.travel(t,start,aim,side,floor_y,visible_weight)
	var ring=win(43.,122.,267.,306.)
	var spread=2.27*smoothstep(16.,104.,t)+1.15*ring-.634*descent
	# A tide pearl. The two partial orbits are thin, broken by luminous
	# droplets over a diffuse circular underwater penumbra.
	if ring>.001:
		var l=X*spread
		var h=Y*spread
		var p=center+Y*(.124*sin(t*.056))+.17*Z
		air.glow(p,spread*1.265,spread*1.265,BLUE,.216*ring)
		for j in 5:
			var ang=j*TAU/5.+t*.0072
			air.arc(p,l,h,ang,ang+1.13,.024,FROST,ring*.831,.0,.33,27)
			air.arc(p,l*1.046,h*1.046,ang-.54,ang+.566,.009,GOLD,ring*.684,.0,.55,19)
			air.arc(p,l*.917,h*.917,ang+.11,ang+1.31,.132,BLUE,ring*.365,1.,.37,25)
			air.star(p+l*cos(ang)+h*sin(ang),.109,PALE,ring*.794,ang)
		for j in 53:
			var q=fposmod(shimmer(j+406)+t*.00745,1.)
			var a=t*.0096+j*2.35
			var v=(l*cos(a)+h*sin(a))*(.59+.497*shimmer(j+785))
			var dot_pos=p+v*(.75+q*.283)+Y*(.83*q-.39)+Z*.45
			air.glow(dot_pos,.009+.043*shimmer(j+15),.046,PEARL,ring*sin(q*3.14)*.69)
	# The working water plane is always registered to terrain, even on stairs.
	wake(.127,(.65+1.88*swell),swell*1.15,FROST)
	if swell>.001:
		var from_x=start-X*2.89
		for j in 16:
			var h=shimmer(j+511)
			var z=shimmer(j+219)
			var a=TAU*shimmer(37*j)-t*.016
			var c=ground.lerp(sink,h)+X*(shimmer(j+84)*3.-1.4)+Z*(1.-2.*z)+Y*.019
			var size=.38+shimmer(j+701)*1.62
			air.arc(c,X*size,(Y*.133+Z*.758)*size*.583,a,a+3.94,.022,PEARL if j%3==0 else FROST,swell*.45,.0,.6,26)
		for j in 7:
			var p=start+X*(-2.4+1.66*j)+Y*.057-Z*.12
			p.y=lerpf(ground.y,sink.y,smoothstep(.0,5.,j))+.041
			air.glow(p,2.831,.37+.116*j/7.,BLUE,.32*swell)
		wave(from_x,.0,1.41,3.12,win(106.,157.,170.,216.),.75)
		wave(ground,1.,.75,1.59,win(44.,66.,85.,133.),.46)
		wave(sink,2.,.43,3.27,win(113.,127.,153.,185.),.38)
		wave(sink,3.,.796,2.49,win(148.,167.,176.,218.),.48)
	if surge>.003:
		for j in 8:
			var h=t*.061+j*TAU/8.
			var f=X*cos(h)+Z*sin(h)
			var d=X*-sin(h)+Z*cos(h)
			var v=ground+f*.17
			var n=ground+f*1.31+d*.66+Y*(1.45+.78*cos(h*.74))
			air.bow(v,v+d*1.35+Y*.13,ground+d*1.6+Y*1.69,n,.031+.037*shimmer(41+j),FROST,surge*.48,1.)
		for j in 35:
			var f=fposmod(shimmer(j*2+11)+t*.0093,1.)
			var a=j*.86+t*.037
			var pos=ground+(X*cos(a)+Z*sin(a))*(.765+f*.79)+Y*2.78*f
			air.glow(pos,.028,.039,PEARL,surge*sin(f*PI)*.843)
	# The whale trail is shed from the flukes, not from an arbitrary point
	# on the screen. Ocean foam should sit below the real character's feet.
	if beast.visible:
		var cur=win(153.,194.,277.,311.)
		var up=beast.basis.y
		var aft=-beast.basis.x
		var w=beast.position
		for i in 5:
			var v=(i-2)*.262
			var a=w+aft*1.53+up*(.38*v)-Z*.58
			var b=a+aft*(.72+.52*shimmer(i+82))+up*(v+.176*sin(.107*t+i))
			var c=b+aft*.88+up*(v-.098+.36*cos(i+t*.111))
			var e=c+aft*(.66+.74*shimmer(i+341))+up*(v-.393)
			air.bow(a,b,c,e,.051+.039*shimmer(i+135),FROST if i!=3 else GOLD,cur*(.232+.09*sin(t*.08+i)))
			for k in 4:
				var u=fposmod(shimmer(41+i*5+k)+t*.017,1.)
				var p=a.bezier_interpolate(b,c,e,u)+up*(u*.34*sin(t*.04+i+k))
				air.glow(p,.06,.047,PEARL,cur*.57*sin(PI*u))
		for j in 69:
			var k=shimmer(j+63)
			var f=fposmod(k+t*.0121,1.)
			var d=cos(t*.055+shimmer(j+155)*23.)
			var pos=w+aft*(.259+f*3.91)+up*(.413+.573*f)*d+Z*(.661*shimmer(j+314))
			if pos.y>floor_y:
				air.glow(pos,.021+.032*k,.032,PEARL,cur*.81*sin(PI*f))
				if j%10==0:air.star(pos,.072,GOLD,cur*.76,t*.031)
	# Only the plunge leaves a full-height rotating sheet of water.
	var impact=win(282.,299.,322.,365.)
	if impact>.001 or descent>.001:
		for j in 5:
			var pts=PackedVector3Array()
			var a=t*.157+j*1.257
			var low=.031+.61*(1.-smoothstep(271.,293.,t))
			for i in 37:
				var q=i/36.
				var r=(.13+q*.98+.12*sin(i*.11+j))*(.61+impact*1.02)
				pts.append(sink+Y*(q*5.45+low)+(X*cos(a+q*4.8)+Z*sin(a+q*4.8))*r)
			air.stroke(pts,.344,BLUE,(.51*impact+.121*descent)*(1.-smoothstep(303.,319.,t)),1.,.7,.471)
		wave(sink,4.,3.36,6.77,win(286.,303.,315.,356.),1.07)
		wave(sink,5.,2.3,8.32,win(296.,319.,333.,384.),.72)
		fore.glow(sink+Y*.326,5.513,1.084,FROST,.76*win(286.,298.,302.,328.))
		fore.star(sink+Y*.389,.912,PEARL,win(294.,298.,300.,314.),.036)
	wave(ground,6.,.347,1.621,win(325.,336.,345.,377.),.39)
	shine(hands.lerp(sink+Y*.42,smoothstep(174.,289.,t)),FROST,swell*.671+surge*.712+impact*2.1)
func wave(p:Vector3,token:float,height:float,span:float,gain:float,power:float):
	if gain<=.001:return
	var seed_index=int(token*113.)
	var u=clampf((t-[108.,44.,111.,149.,284.,295.,322.][int(token)])/[109.,88.,76.,69.,76.,96.,61.][int(token)],.0,1.)
	var expand=1.-pow(1.-u,2.62)
	for signum in [-1.,1.]:
		var forward=X*signum
		var slope=height*gain*(.91+.134*signum)
		var width=span*(.137+.84*expand)
		var crest=PackedVector3Array()
		var floor_points=PackedVector3Array()
		var curl=PackedVector3Array()
		var phase=float(seed_index)+signum*.962
		for i in 57:
			var f=float(i)/56.
			var h=maxf(.0,sin(f*PI))
			var current=f*11.48+phase-u*3.1
			var pressure=.774+.238*sin(current)+.079*sin(current*2.84+.74)+.038*sin(current*7.897+u)
			var y=pow(h,.79)*(.21+1.39*f)*pressure
			var z=Z*(-.21+.41*cos(f*4.+phase))
			var root=p+forward*width*f+z
			var tip=root+forward*(.252*y+.075*sin(f*14.-u*5.))*slope+Y*(.021+y*slope)
			crest.append(tip)
			floor_points.append(root+Y*.023)
			curl.append(tip+Y*(.04+sin(current*.776)*.054)*h)
		air.ribbon(floor_points,crest,BLUE,gain*power*1.46)
		air.stroke(crest,.064*power,PEARL,gain*power*1.08,.0,.42)
		fore.stroke(curl,.022*power,FROST,gain*power*.63,.0,.63)
		for j in 6:
			var l=crest[7+j*7]
			var w=slope*(.23+.427*shimmer(seed_index+j))
			var b=l+Y*w+forward*(.12*width)
			var c=l+Y*w*.91+forward*(.24*width)
			var end=c+forward*.071*width-Y*.373*w
			var ink=fore if j%3==2 else air
			ink.bow(l,b,c,end,.021+w*.047,PEARL if j%2 else FROST,gain*power*.93,1.,.69,12)
		for j in (54 if height>1. else 22):
			var index=seed_index+j*5+int(17*signum)
			var r=shimmer(index)
			var age=clampf((u-shimmer(index+1)*.234)/(.53+shimmer(index+2)*.392),.0,1.)
			if age<=.001 or age>=.999:continue
			var vel=span*(.41+.86*r)
			var high=height*(.327+1.123*shimmer(index+4))
			var dest=p+forward*(.12+vel*age)+Y*high*4.*age*(1.-age)+Z*(shimmer(index+3)-.42)
			var delta=forward*vel+Y*high*4.*(1.-2.*age)
			var ink=air if j%4 else fore
			ink.ray(dest,dest-delta*minf(.043,.283/vel),.01+.018*r,PEARL,gain*.914*sin(PI*age))
			ink.glow(dest,.017+r*.027,.034,FROST,gain*.82,delta.y)
			if j%17==0:ink.star(dest,.094,PALE,gain*.974,t*.042+index)
