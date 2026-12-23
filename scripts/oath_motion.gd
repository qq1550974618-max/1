extends RefCounted

# Authored at 60 Hz. The file contains two skeleton studies and one deflection take.
# Interpolate the controls first, then solve the plate armour against both grips.
const STRIDE=21
const SCALE=1.534
static var poses=PackedVector3Array()
var points=PackedVector3Array()
var start_pose=[]
var joints=[]
var locks=[null,null]
var x0=.0
var displacement=.0
var facing=-1.
var velocity=.0
var lift=.0
var trailing=.0
var cape_yaw=.0
var drive=.0
var hit_x=.0
var block_clock=-1.
var blend_age=.0
var unblend=.0
var trailing_pose=[]

func init(e):
	if poses.is_empty():
		var bytes=FileAccess.get_file_as_bytes("res://scripts/oath.bin")
		assert(bytes.size()==1527*STRIDE*12)
		var data=bytes.to_float32_array()
		poses.resize(1527*STRIDE)
		for i in poses.size():poses[i]=Vector3(data[i*3],data[i*3+1],data[i*3+2])
	points.resize(STRIDE)
	var m=e.motor
	joints=[e.pelvis,e.body,e.mask,e.paddle,m.rig.Cloak,m.rig.Plume]
	for i in 2:joints.append_array([m.rig["Shoulder"+str(i)],m.upper[i],m.lower[i],m.hand[i],m.thigh[i],m.leg[i],m.shoe[i],m.rig["Poleyn"+str(i)]])

func remember(out):
	out.clear()
	for joint in joints:out.append(joint.transform)

func crossfade(saved,w):
	if w>=.9999 or saved.is_empty():return
	for i in joints.size():
		var joint=joints[i]
		joint.transform=saved[i].interpolate_with(joint.transform,w)

func read_key(f):
	var i=int(floorf(f))
	var k=f-i
	var a=i*STRIDE
	var b=mini(a+STRIDE,poses.size()-STRIDE)
	for j in STRIDE:
		var p=poses[a+j].lerp(poses[b+j],k)
		p.x*=-facing
		points[j]=p

var turning=false
var pivot_key=123.
var wave_turn=-1.
var wave_root=null
var sprint=[]
func start(e,frame,gap,incoming):
	remember(start_pose)
	block_clock=-1.;unblend=.0
	locks=[null,null];blend_age=.0
	wave_turn=-1.;wave_root=null
	facing=incoming
	turning=e.mode==15 and incoming!=e.dir
	pivot_key=frame
	trailing=.0;velocity=.0
	cape_yaw=e.motor.rig.Cloak.rotation.y
	read_key(frame+(780 if e.mode>=10 and e.mode<=14 else 0))
	x0=points[0].x
	hit_x=e.position.x
	var distances=[5.27,2.36,9.36,7.85,4.32,4.39,.82,3.09]
	var reach=[1.99,2.,2.15,1.98,2.19,1.97,1.8,2.18]
	var j=e.mode-8
	drive=clampf((gap-reach[j])/distances[j],.27,1.07)
	if e.mode==14:drive=.5

func pushback(e):
	remember(start_pose)
	blend_age=.0;block_clock=.0
	locks=[null,null];hit_x=e.position.x
	read_key(1410.)
	x0=points[0].x

func pivot_wave(u):
	# Look first, plant and turn the pelvis, then carry the blade through.
	# Rotate joint locations about the hips and basis vectors about zero.
	var yaw=-facing*PI
	var base=points[0]
	var lead=Basis(Vector3.UP,yaw*smoothstep(.0,.69,u))
	var spine=Basis(Vector3.UP,yaw*smoothstep(.085,.9,u))
	var pelvis=Basis(Vector3.UP,yaw*smoothstep(.0,.85,u))
	var sword=Basis(Vector3.UP,yaw*smoothstep(.21,1.,u))
	for j in [1,2]:points[j]=spine*points[j]
	for j in [3,4]:points[j]=lead*points[j]
	points[5]=pelvis*points[5]
	points[6]=base+sword*(points[6]-base)+Vector3.UP*(.16*sin(PI*u))
	points[7]=sword*points[7];points[8]=sword*points[8]
	for foot in [9,15]:
		var step=smoothstep(.0,.57,u) if foot==9 else smoothstep(.41,1.,u)
		var planted=Basis(Vector3.UP,yaw*step)
		points[foot]=base+planted*(points[foot]-base)+Vector3.UP*(.13*sin(PI*step))
		points[foot+1]=planted*points[foot+1]
		points[foot+2]=planted*points[foot+2]
		points[foot+3]=base+pelvis*(points[foot+3]-base)
		for j in [foot+4,foot+5]:
			points[j]=base+sword*(points[j]-base)

func locate(e,frame,dt):
	read_key(frame+(780 if e.mode>=10 and e.mode<=14 else 0))
	var next=clampf(hit_x+(points[0].x-x0)*SCALE*drive*e.STATURE*facing*e.dir,38.15,65.68)
	if wave_turn>=.0:
		# Mirror only displacement after the planted step. Flipping the
		# complete clip would teleport the actor back across the arena.
		if wave_root==null:wave_root=points[0].x
		next=clampf(hit_x+(2.*wave_root-x0-points[0].x)*SCALE*drive*e.STATURE,38.15,65.68)
		pivot_wave(wave_turn)
	if turning:
		var spin=Basis(Vector3.UP,-facing*PI*smoothstep(pivot_key,150.,frame))
		for j in range(1,STRIDE):
			var pivot=points[0] if j in [6,9,12,13,14,15,18,19,20] else Vector3.ZERO
			points[j]=pivot+spin*(points[j]-pivot)
	if e.mode==10:
		var step=e.charge_fraction(e.drive(clampf((frame+183.)/39.,.0,1.),.533,.46,.437))
		var close=clampf(absf(e.target-hit_x)*.17,.09,.92)
		next=clampf(lerpf(hit_x,e.target,step)+e.dir*close*smoothstep(-144.,-128.,frame),38.15,65.68)
	velocity=lerpf(velocity,(next-e.position.x)/maxf(.001,dt),1.-exp(-dt*23.))
	e.position.x=next
	# Only airborne height moves the gameplay target. Compression belongs to the legs.
	var height=maxf(.0,minf(points[9].y,points[15].y))
	lift=height*SCALE*smoothstep(.085,.59,height)
	e.position.y=e.HEIGHT+lift*e.STATURE

func axes(up,front):
	up=up.normalized()
	var right=up.cross(front).normalized()
	return Basis(right,up,right.cross(up))

func fit_leg(m,e,i,k,hip,_dt):
	var sole=points[k];var fwd=points[k+1].normalized()
	var foot=hip+(sole-points[0])*Vector3(SCALE,SCALE,1.609)
	var world=e.position.x+foot.x*e.STATURE
	if sole.y<.023 and block_clock<.0:
		# World-space foot lock, release when the toe lifts or the body passes the support.
		if locks[i]==null:locks[i]=world
		var slip=clampf(locks[i]-world,-.204,.204)
		foot.x+=slip/e.STATURE
		foot.y=-lift
		locks[i]=world+slip
	else:locks[i]=null
	var base=e.pelvis.transform*Vector3(.189*(i*2.-1.),-.027,.0)
	var rot=axes(points[k+2],fwd).scaled_local(m.BOOT_SIZE)
	var heel=rot*Vector3(.0,.184,.0)
	var reach=foot+heel-base
	if reach.length()>1.706:
		var r=sqrt(maxf(.0,1.706*1.706-reach.y*reach.y))
		var planar=Vector2(reach.x,reach.z).limit_length(r)
		foot.x=base.x-heel.x+planar.x;foot.z=base.z-heel.z+planar.y
	m.shoe[i].transform=Transform3D(rot,foot)
	var ankle=foot+heel
	var pole=hip+(points[k+3]-points[0])*SCALE-base.lerp(ankle,.522)
	var knee=m.hinge(base,ankle,pole.normalized()+fwd*.42,.872,.796)
	m.link(m.thigh[i],base,knee,.773,m.THIGH_RADIUS)
	m.link(m.leg[i],knee,ankle,.703,m.CALF_RADIUS)
	var up=m.leg[i].basis.y.normalized()
	var ridge=fwd.slide(up)
	if ridge.length_squared()>.01:
		ridge=ridge.normalized()
		m.leg[i].basis=Basis(up.cross(ridge)*m.CALF_RADIUS,m.leg[i].basis.y,ridge*m.CALF_RADIUS)
	var axis=((knee-base).normalized()+up).normalized()
	if axis.cross(fwd).length_squared()<.01:fwd=m.leg[i].basis.z.normalized()
	m.rig["Poleyn"+str(i)].transform=Transform3D(axes(axis,fwd).scaled_local(m.KNEE_SIZE),knee)

func fit_arm(m,e,i,k,hip,grip,shaft,loose):
	var sign_side=2.*i-1.
	var humerus=e.body.transform*Vector3(sign_side*.351,.763,.0)
	var hand=hip+(points[k+4]-points[0])*1.258
	var grasp=grip+shaft*(.158 if k==9 else -.154)
	grasp=grasp.lerp(humerus+(hand-humerus).limit_length(1.024),loose)
	var out=hip+(points[k+5]-points[0])*1.238-humerus.lerp(grasp,.52)
	var cloak_side=e.body.basis.x.normalized()*sign_side
	out=out.normalized()+cloak_side*.31-Vector3.UP*.14
	var elbow=m.hinge(humerus,grasp,out,.536,.491)
	m.link(m.upper[i],humerus,elbow,.53,m.ARM_RADIUS)
	m.link(m.lower[i],elbow,grasp,.468,m.WRIST_RADIUS)
	var dome_axis=(Vector3.DOWN*.897+m.upper[i].basis.y.normalized()*.257+cloak_side*.629).normalized()
	m.rig["Shoulder"+str(i)].transform=Transform3D(axes(dome_axis,e.body.basis.z).scaled_local(m.SHOULDER_SIZE),humerus+cloak_side*m.SHOULDER_OUT+Vector3.UP*.015)
	var glove=e.paddle.basis.orthonormalized().slerp(axes((grasp-elbow).normalized(),e.body.basis.x),loose)
	m.hand[i].transform=Transform3D(glove.scaled_local(m.HAND_SIZE),grasp)

func run_in(e,t,dt,frame):
	# Share the charge's full-body motor, including opposing arms and contact anchors.
	var action=e.action_time
	var timer=e.timer
	e.mode=4
	e.action_time=39./60.
	if e.state=="cleave":e.timer=clampf((frame+183.)/60.,.0,e.action_time)
	e.motor.play(t,dt)
	e.mode=10
	e.timer=timer
	e.action_time=action
	remember(sprint)

func present(e,t,dt,frame,fade):
	var m=e.motor
	var blocked=block_clock>=.0
	if blocked:
		block_clock=minf(116.,block_clock+dt*60.)
		read_key(1410.+block_clock)
		fade=1.-smoothstep(65.,110.,block_clock)
		lift=.0
	var pose=e.state in ["wind","cleave","rest"] and e.alive
	if not pose and not (blocked and e.state=="break"):
		block_clock=-1.
		if unblend>0.:
			unblend=maxf(.0,unblend-dt)
			m.play(t,dt)
			crossfade(trailing_pose,1.-smoothstep(.0,.145,unblend))
		else:m.play(t,dt)
		return
	blend_age+=dt
	var run=pose and e.mode==10 and frame<-137.
	if run:
		run_in(e,t,dt,frame)
		if frame<=-155.:
			remember(trailing_pose)
			unblend=.145
			return
	m.last_x=e.position.x
	if fade<1.:
		var state=e.state
		if not blocked:e.state="seek"
		m.play(t,dt)
		e.state=state
		if fade<.0001:
			unblend=.0
			return
		remember(trailing_pose)
	# Fit the rigid body chain before solving the flexible limbs.
	var hip=Vector3(.0,points[0].y*SCALE-lift,.0)
	if blocked:hip.x=(points[0].x-x0)*1.08
	var up=points[1].normalized()
	var pelvis_dir=points[5]
	var torso=axes(up,points[2])
	e.pelvis.transform=Transform3D(axes(Vector3.UP.lerp(up,.22),pelvis_dir).scaled_local(Vector3(.933,.94,.937)),hip)
	e.body.transform=Transform3D(torso.scaled_local(m.TORSO_SIZE),hip)
	var neck=e.body.transform*Vector3(.0,1.202,.022)
	var glance=points[3].lerp(Vector3.BACK,.071)
	e.mask.transform=Transform3D(axes(points[4],glance).scaled_local(m.HELM_SIZE),neck)
	trailing=lerpf(trailing,clampf(velocity*e.dir/13.,-.16,1.),1.-exp(-dt*8.6))
	m.rig.Plume.rotation=Vector3(.089*sin(8.7*t)+.49*trailing,.192*cos(5.1*t),.059*sin(t*6.2))
	m.rig.Cloak.position=e.body.transform*Vector3(.0,.873,-.139)
	cape_yaw=lerp_angle(cape_yaw,atan2(torso.z.x,torso.z.z),1.-exp(-dt*13.7))
	var veil=.201+.679*trailing+.29*clampf(lift,.0,1.)+.064*sin(t*5.9)
	var height_lock=clampf((m.rig.Cloak.position.y-.08)/(2.457*cos(veil)-.411*sin(veil)),.641,1.)
	m.rig.Cloak.basis=Basis(Vector3.UP,cape_yaw)*Basis(Vector3.RIGHT,veil)*Basis(Vector3.BACK,.046*sin(6.*t)).scaled_local(Vector3(1.135,height_lock,1.116))
	var loose=.0
	if e.mode==13 and not blocked:loose=smoothstep(272.,277.,frame)*(1.-smoothstep(294.,300.,frame))
	var shaft=points[7].normalized()
	var edge=points[8].slide(shaft).normalized()
	var grip=hip+(points[6]-points[0])*Vector3(1.205,1.191,1.266)
	var center=e.body.transform*Vector3(.0,.763,.0)
	grip=center+(grip-center).limit_length(1.055)
	# During a cast the sword follows an independent world-space trajectory.
	if loose>0.:
		var free=hip+(points[6]-points[0])*SCALE
		free.x+=(points[0].x-x0)*(1.-drive)*SCALE*smoothstep(276.,284.,frame)*(1.-smoothstep(290.,300.,frame))
		grip=grip.lerp(free,loose)
	var span=3.29
	var sink=grip.y+lift+shaft.y*span
	if sink<-.031 and shaft.y<-.06:
		span=clampf((grip.y+lift+.031)/-shaft.y,2.61,3.29)
		grip.y+=maxf(.0,-.114-grip.y-lift-shaft.y*span)
	e.paddle.transform=Transform3D(Basis(edge,shaft,edge.cross(shaft)).scaled_local(Vector3(1.,span/3.29,1.)),grip)
	for i in 2:
		var k=9+(i if facing>.0 else 1-i)*6
		fit_leg(m,e,i,k,hip,dt)
		fit_arm(m,e,i,k,hip,grip,shaft,loose)
	crossfade(start_pose,smoothstep(.0,.147 if blocked else .121,blend_age))
	if run:crossfade(sprint,smoothstep(-155.,-137.,frame))
	if fade<1.:crossfade(trailing_pose,fade)
	remember(trailing_pose)
	unblend=.145*fade
