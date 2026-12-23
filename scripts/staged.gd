extends RefCounted
const CounterTiming=preload("res://scripts/riposte.gd")
const Measures=preload("res://scripts/studio_curve.gd")
var sheet=Measures.new()
var u_link=false
var air=false
var active=""
var counter_reach=4.29
var sample_time=.0
var follow_pitch=.0
var spin_strength=.0
var air_aim=.0
var pivot=.0
var displaced=0
var displace_phase=.0
var was=""
const J=["cut","rise","spin"]
func own(act):
	return act in J or act=="riposte" or (act=="hurt" and displaced>0)
func mirror(d,f):return Vector3(d.x*f,d.y,d.z)
func axes(q,f):
	var z=mirror(q.x,f)
	var y=mirror(q.y,f)
	return Basis(y.cross(z),y,z).orthonormalized()
func sample(g,act,u,side):
	spin_strength=.0
	var p
	var idx=J.find(act)
	pivot=.0
	if idx>=0:
		sample_time=sheet.curve(u,Measures.J_PHASE[idx])[0]
		if air:p=sheet.in_flight(idx,u)
		else:
			p=sheet.corrected(2,sample_time)
			pivot=Measures.ANCHOR[idx]+Measures.j_step(idx,u)
		if idx==2:spin_strength=sheet.gate(u,.02,.222,.603,.964)
		if air:
			for j in 2:p.arms[j].y+=air_aim*.141*sheet.gate(u,.12,.4,.669,.94)
	elif act=="riposte":
		sample_time=CounterTiming.clip_time(u*CounterTiming.LENGTH)
		p=sheet.corrected(1,sample_time)
		var x=clampf((sample_time-.315)/.212,.0,1.)
		var release=sheet.curve(sample_time,[[.0,-1.68],[.314,-1.68],[.367,-1.49],[.409,-1.101],[.457,-.46],[.496,.04],[.527,.291]])[0]
		pivot=release
		var s=counter_reach/1.971
		for j in 2:
			var f=p.feet[j]
			if air:
				var k=sheet.gate(sample_time,.0,.287,.42,.611)
				var out=sheet.gate(sample_time,.397,.545,.76,1.1)
				var h=.14+(.36 if j else .27)*k-.094*out
				p.feet[j]=sheet.foot(pivot+(.135 if j else -.218)+(.08 if j else -.114)*out,h,(-1. if j else 1.)*.133,p.pel*.7,-34.-18.*k)
			else:
				# Compress the stride about each planted toe, never the body or hand arc.
				var base=-1.68
				var dest=.291
				var compensate=lerpf(base,dest,smoothstep(.403 if not j else .32,.533 if not j else .515,sample_time))
				f[0].x+=clampf((compensate-pivot)*(s-1.),-.265,.265)
		if air:
			p.hip.y=lerpf(p.hip.y,.84+.087*x,.86)
			p.chest-=18.*sheet.gate(sample_time,.08,.28,.357,.536)
		spin_strength=.32*sheet.gate(sample_time,.226,.403,.603,.89)
	else:
		sample_time=displace_phase
		p=stagger(sample_time,displaced)
	p.hip.x-=pivot
	for foot in p.feet:foot[0].x-=pivot
	return p

func apply(d,g,dt,act,u,f,airborne):
	var side=f
	var p=sample(g,act,u,side)
	var DEG=PI/180.
	var orient=p.get("orient",.0)
	var bank=sheet.yaw(orient)*Basis(Vector3.BACK,-p.lean*DEG)*Basis(Vector3.RIGHT,p.bank*DEG)
	var rib=axes(bank*sheet.yaw(p.chest-orient),side)
	var pelvis=axes(sheet.yaw(p.pel),side)
	# Limit the gaze relative to the moving shoulders in local space.
	var look=axes(sheet.yaw(p.look)*Basis(Vector3.BACK,(p.nod-.26*p.lean)*DEG)*Basis(Vector3.RIGHT,p.bank*DEG*.27),side)
	var cervical=(rib.inverse()*look).orthonormalized()
	var angle=cervical.get_rotation_quaternion().get_angle()
	angle=minf(angle,TAU-angle)
	if angle>1.01:cervical=Basis.IDENTITY.slerp(cervical,1.01/angle).orthonormalized()
	var hip=mirror(p.hip,side)+Vector3.UP*.053
	var shoes=[]
	for ii in 2:
		var i=ii if side>.0 else 1-ii
		var foot=p.feet[ii]
		var pos=mirror(foot[0],side)
		var a=side*(PI*.5+foot[1]*DEG)
		var pitch=-foot[2]*DEG
		# Pivot about the ball of the shoe or the heel rather than rotating through stone.
		var off=.151 if pitch>.0 else -.063
		var yaw=d.yaw(a)
		pos+=yaw*(Vector3.BACK*off-d.tilt(pitch)*(Vector3.BACK*off))
		if not airborne and g.ground_level.is_valid():
			var h=g.ground_level.call(g.position.x+pos.x)
			if h>=.0:pos.y+=h-g.position.y
		var ankle=pos+yaw*d.tilt(pitch)*Vector3(.0,.126,-.01)
		var v=hip+pelvis*Vector3(.066*(i*2-1),.0,.0)-ankle
		if not airborne and foot[0].y<.025:
			hip.y=minf(hip.y,ankle.y+sqrt(maxf(.062,.793*.793-v.x*v.x-v.z*v.z)))
		shoes.append([pos,a,pitch])
	g.stem.position=hip
	g.stem.basis=pelvis.scaled(Vector3.ONE*.002)
	g.torso.basis=pelvis.inverse()*rib
	g.torso.position=g.torso.basis.y*39.
	g.nape.basis=cervical
	g.planted=[false,false]
	for ii in 2:
		var i=ii if side>.0 else 1-ii
		var sign0=i*2-1
		var shoulder=g.torso.transform*Vector3(55.*sign0,146.,.0)
		var upper=p.arms[ii]-Vector3(.0,.012,.181 if not ii else -.181)
		var target=shoulder+(g.torso.basis*d.local(upper,side)*411.).limit_length(217.1)
		var pole=g.torso.basis*d.local(p.poles[ii],side)
		g.place_arm(i,sign0,shoulder,target,pole)
		g.old_arm[i]=target
		var hand=g.arms[i][2]
		var elbow=g.solve(shoulder,target,107.,111.,pole)
		var pointing=(target-elbow).normalized()
		if p.has("tips"):
			pointing=pointing.lerp(g.torso.basis*d.local(p.tips[ii],side),.763).normalized()
		else:
			pointing=(pointing+g.torso.basis*Vector3(.012*sign0,.112*sin(u*PI*2.-.4*ii),.126)).normalized()
		var across=pole.slide(pointing)
		if across.length_squared()<.001:across=g.torso.basis.z.slide(pointing)
		if across.length_squared()<.001:across=g.torso.basis.y.slide(pointing)
		hand.basis=d.axes(-pointing,across.normalized())*d.yaw(-sign0*(.78+.261*sin(PI*u)))
		for j in 4:
			var finger=hand.get_child(j+1)
			finger.position=Vector3(.0,-26.,10.6-7.2*j)
			finger.rotation=Vector3(.042*j-.061,.0,-sign0*(.016+.031*j+.091*spin_strength))
		var shoe=shoes[ii]
		var pos=pelvis.inverse()*(shoe[0]-hip)*500.
		var delta=wrapf(shoe[1]-atan2(pelvis.z.x,pelvis.z.z),-PI,PI)
		g.place_leg(i,sign0,Vector3(sign0*33.,0.,0.),pos,shoe[2],delta)
	d.spin=spin_strength
	follow_pitch=lerpf(follow_pitch,p.lean*DEG,1.-exp(-dt*16.))
	d.hold(g,dt,act)
	var primary=0 if side>.0 else 1
	g.grip=g.arms[primary][2].to_global(Vector3(0.,-44.,6.))
	d.hand_position=g.arms[1-primary][2].to_global(Vector3(.0,-44.,.0))
	g.torso_yaw=atan2(rib.z.x,rib.z.z)

# Recovery and loss of support after a heavy hit. Y and X travel belong to the controller.
func stagger(t,kind):
	var p=sheet.init_pose()
	var curve
	if kind==1:
		curve=sheet.curve(t,[[0.,.84,-8,-16,4,7,0,0],[.146,.659,-31,-52,-37,2,.043,.231],[.386,.714,-18,-24,-15,-9,.12,.061],[.741,.759,-13,-18,13,-6,.073,-.063],[1.,.849,-8,-21,2,0,.0,.0]])
	elif kind==2:
		curve=sheet.curve(t,[[0.,.81,-8,-13,0,0,0,0],[.18,.87,-33,-48,-41,11,.25,.24],[.49,.83,-39,-71,-58,-16,.32,.35],[.86,.764,-12,-19,-37,-8,.19,.18],[1.,.70,3,1,-26,-10,.13,.08]])
	else:
		curve=sheet.curve(t,[[0.,.67,-5,-8,-24,-7,.1,.13],[.18,.265,3,-11,-54,-16,.09,-.13],[.37,.202,14,-24,-58,-8,.01,-.21],[.58,.26,12,-27,-22,-9,.12,-.19],[.78,.467,-17,-41,26,-5,.06,-.21],[1.,.84,-8,-17,3,0,0,0]])
	p.hip.y=curve[0];p.pel=curve[1];p.chest=curve[2];p.look=p.chest*.59;p.lean=curve[3];p.nod=-p.lean*.2;p.bank=curve[4]
	var q=(1. if kind==2 else sheet.gate(t,.0,.19,.5,1.))
	p.feet=[sheet.foot(-.149+q*(.55 if kind==3 else -.11),curve[5],.123,-13.,-44.*q),sheet.foot(.164+.31*q,maxf(.0,curve[6]),-.147,12.,-26.*q)]
	p.arms[0]=p.arms[0].lerp(Vector3(-.21,-.379,.425) if kind!=2 else Vector3(.412,.065,.347),q)
	p.arms[1]=p.arms[1].lerp(Vector3(.32,-.193,-.093) if kind!=2 else Vector3(-.234,.33,-.398),q)
	return p
