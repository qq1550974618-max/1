extends Node3D
const F=preload("res://scripts/forge.gd")
const Heads=preload("res://scripts/heads.gd")
const Fabric=preload("res://shaders/velvet.gdshader")
const Ink=preload("res://shaders/porcelain.gdshader")

const Attire=preload("res://scripts/attire.gd")
# Angle in radians from the camera. x is pelvis, y is sternum, z is gaze.
const LOOK_BACK=Vector3(.963,.697,.334)
var footing=0.
var streamers=[]
var heads=Heads.new()
var dance=preload("res://scripts/motion_score.gd").new()
const Steps=preload("res://scripts/silver_gait.gd")
var ink=[]
var silk=[]
var edge
var gold
var ivory
var skin
var fall_pose=preload("res://scripts/fallen.gd").new()
var tides=preload("res://scripts/tide_motion.gd").new()
var stem
var torso
var cranium
var nape
var turn_neck=0.
var neck_pitch=0.
var neck_roll=0.
var arms=[]
var legs=[]
var locks=[]
var face_turn=.7
var heading=.7
var torso_yaw=.7
var air=0.
var motion=0.
var phase=0.
var lean=.0
var shift=.0
var turn_speed=.0
var roll=.0
var flash=0.
var grip=Vector3.ZERO
var aim_pitch=0.
var stepping=false
var recovery_stride=false
var old_arm=[Vector3.ZERO,Vector3.ZERO]
var blend_arm=[Vector3.ZERO,Vector3.ZERO]
var blend_time=0.
var arm_ready=false
var planted=[false,false]
var follow_through=[Vector3.ZERO,Vector3.ZERO]
var supports=[Vector3.ZERO,Vector3.ZERO]
var ground_level=Callable()
var foot_points=[Vector3.ZERO,Vector3.ZERO]
var gesture="idle"
var stride=1.64
var sock_width=1.
var preview=false
var flick=0.
var travel=0.
var flex=0.
var clock=0.
var turn_offset=0.
var ik_error=0.

func v(x,y,z):
	return Vector3(x,y,z)
func toon(a,b,outline=.19,gloss=.0,lines=.0):
	var m=F.shader(Ink,{"light_tone":Color(a),"shadow_tone":Color(b),"edge":outline,"pearl":gloss,"lines":lines})
	m.next_pass=F.shader(preload("res://shaders/ink.gdshader"),{"width":.739,"color":Color("5b435e")})
	ink.append(m)
	return m
var palette={}
func setup():
	name="Lise"
	stem=F.joint(self)
	stem.name="Pelvis"
	stem.scale=Vector3.ONE*.002
	torso=F.joint(stem)
	torso.name="Spine"
	ivory=toon("fffaf6","d9bfd3",.067,.041)
	skin=toon("ffebdf","e18e88",.099)
	edge=toon("2b2232","100d1b",.156)
	gold=toon("ffe2a1","a15733",.107,.46)
	palette=Attire.palette(self)
	Attire.torso(self)
	for f in [-1,1]:
		legs.append(Attire.leg(self,f))
		arms.append(Attire.arm(self,f))
	nape=F.joint(torso,v(0,209,-5))
	nape.name="CervicalPivot"
	nape.add_child(heads)
	heads.setup(self)
	cranium=heads
	cranium.position=v(0,79,-3.5)

static func solve(a,b,la,lb,bend):
	var d=b-a
	var u=d.normalized()
	var l=maxf(d.length(),.001)
	var f=clampf((la*la-lb*lb+l*l)*.5/l,.0,la)
	return a+u*f+(bend-bend.dot(u)*u).normalized()*sqrt(maxf(0.,la*la-f*f))

func place_leg(i,f,a:Vector3,tip:Vector3,lift,twist,knee_out=.0):
	var ar=legs[i]
	var shoe=ar[3]
	shoe.position=tip
	shoe.rotation=Vector3(lift,twist,0)
	var ankle=shoe.transform*v(0,63,-5)
	var phi=twist*.74+f*.081
	var forward=v(sin(phi),0.,cos(phi))
	var knee=solve(a,ankle,200.5,197.62,forward+Vector3.RIGHT*knee_out)
	var normal=(knee-ankle).normalized()
	var across=normal.cross(forward).normalized()
	if across.length_squared()<.02:across=v(cos(phi),0.,-sin(phi))
	var local_frame=Basis(across,normal,across.cross(normal))
	var length=maxf(.1,knee.distance_to(ankle))
	ar[2].transform=Transform3D(local_frame.scaled_local(v(1.,length/198.,1.)),knee)
	var high=(a-knee).normalized()
	var z_axis=across.cross(high).normalized()
	var m=ar[0].material_override
	ar[0].position=knee
	m.set_shader_parameter("above",Basis(high.cross(z_axis),high,z_axis))
	m.set_shader_parameter("below",local_frame)
	m.set_shader_parameter("fit",Vector2(maxf(.82,a.distance_to(knee)/200.),length/198.))
	ar[1].position=knee
	foot_points[i]=shoe.global_position
func span_body(node,a,b,length):
	var up=(b-a).normalized()
	var side=up.cross(Vector3.BACK)
	if side.length_squared()<.0001:side=up.cross(Vector3.RIGHT)
	side=side.normalized()
	node.transform=Transform3D(Basis(side,up,side.cross(up)).scaled_local(Vector3(1.,a.distance_to(b)/length,1.)),(a+b)*.5)
func place_arm(i,f,shoulder,target,out):
	var arm=arms[i]
	target=shoulder+(target-shoulder).limit_length(217.9)
	var elbow=solve(shoulder,target,107.,111.,out)
	span_body(arm[0],elbow,shoulder,107.)
	span_body(arm[1],target,elbow,111.)
	var hand=arm[2]
	hand.position=target
	var down=(elbow-target).normalized()
	var dir=down.cross(Vector3.BACK)
	if dir.length_squared()<.006:dir=down.cross(Vector3.RIGHT)
	dir=dir.normalized()
	hand.basis=Basis(dir,down,dir.cross(down))*Basis(Vector3.UP,-f*.89)*Basis(Vector3.BACK,f*.184)
	for k in 4:
		var digit=hand.get_child(k+1)
		digit.rotation=v(.05*k-.092,.0,-f*(.056+.037*k))
	hand.get_child(5).rotation=v(-.17,.0,.0)

# Shape-preserving tangents carry velocity through intermediate poses.
# A reversal has a single extremum; joints do not pause on every marker.
static func slope(a,b,c,j):
	var left=(b[j]-a[j])/maxf(.00001,b[0]-a[0])
	var right=(c[j]-b[j])/maxf(.00001,c[0]-b[0])
	if left*right<=.0:return .0
	return 2.*left*right/(left+right)
func ease_frames(u,keys):
	var i=1
	while i<keys.size()-1 and keys[i][0]<u:i+=1
	var a=keys[maxi(0,i-2)]
	var b=keys[i-1]
	var c=keys[i]
	var d=keys[mini(i+1,keys.size()-1)]
	var h=c[0]-b[0]
	var s=clampf((u-b[0])/h,.0,1.)
	var v=s*s
	var w=v*s
	var result=PackedFloat32Array()
	for j in range(1,b.size()):
		var m0=slope(a,b,c,j)
		var m1=slope(b,c,d,j)
		result.append(b[j]+(c[j]-b[j])*(3.*v-2.*w)+h*(m0*(w-2.*v+s)+m1*(w-v)))
	return result
const STEP=1.286
const RUN=2.64
const PACE=1.19
const SPEED=4.146
# Each leg is solved against the stage in stance and lifted in a distinct
# heel / passing / forward extension arc through swing.

const SPRINT_ARMS=[
 [-.115,-158.,-3.,-142.],[.0,-142.,5.,-161.],[.088,-121.,3.,-139.],
 [.183,-115.,-12.,-66.],[.285,-111.,26.,104.],[.391,-73.,111.,183.],
 [.483,-58.,181.,179.],[.58,-69.,153.,174.],[.692,-117.,38.,90.],
 [.803,-136.,-19.,-67.],[.885,-158.,-3.,-142.],[1.,-142.,5.,-161.],[1.088,-121.,3.,-139.]]

# Normalized action times, hip compression, spine pitch, yaw wound around support,
# lead wrist out / up / ahead of thorax, free wrist depth, hem flare.
const Aria=preload("res://scripts/aria.gd")
const REST=[0.,0.,0.,0.,-139.,-69.,27.,34.,0.]
const END=[1.,0.,0.,0.,-139.,-69.,27.,34.,0.]
const KEYS={
	"cut":[REST,[.116,37.,.26,-.64,-162.,89.,-76.,135.,.18],[.25,108.,.512,-.99,-126.,217.,-109.,136.,.45],[.342,93.,.53,-.64,-94.,245.,118.,63.,.69],[.438,88.,.49,.13,-37.,181.,239.,-96.,.85],[.56,121.,.625,.72,64.,42.,151.,-173.,1.09],[.712,107.,.458,.983,114.,13.,59.,-103.,.86],[.834,56.,.189,.622,49.,23.,122.,-37.,.43],END],
	"rise":[REST,[.116,82.,.53,.55,89.,34.,118.,-96.,.44],[.277,172.,.764,-.21,-83.,-57.,-62.,75.,.47],[.387,124.,.53,-.61,-154.,12.,127.,69.,.63],[.482,47.,.158,-.27,-81.,139.,232.,-106.,.925],[.59,21.,-.172,.338,-78.,281.,194.,-172.,1.114],[.698,12.,-.287,.852,-143.,352.,18.,-137.,1.22],[.798,48.,-.026,1.071,-166.,244.,-98.,-26.,.947],[.883,90.,.321,.556,-151.,63.,-36.,51.,.41],END],
	"spin":[REST,[.095,61.,.301,-.676,-136.,148.,23.,128.,.338],[.202,147.,.75,-1.29,-123.,68.,-95.,173.,.57],[.285,72.,.329,-1.102,-212.,92.,-88.,171.,.77],[.377,21.,-.177,-.16,-271.,128.,64.,111.,1.036],[.459,14.,-.295,1.707,-244.,252.,-51.,-56.,1.19],[.528,26.,-.249,3.698,-136.,339.,-11.,94.,1.33],[.573,37.,-.126,4.86,-84.,367.,38.,96.,1.412],[.641,84.,.308,5.91,-74.,201.,206.,-84.,1.397],[.699,162.,.742,6.594,-48.,8.,163.,-154.,1.14],[.765,196.,.777,6.864,44.,-29.,131.,-161.,.83],[.849,113.,.552,6.821,132.,18.,51.,-49.,.645],[.937,38.,.134,6.556,-46.,62.,158.,89.,.37],[1.,0.,.0,6.283185,-139.,-69.,27.,34.,.0]],
	"dash":[REST,[.097,29.,-.095,-.247,-118.,106.,126.,41.,.224],[.182,57.,.129,-.486,-58.,221.,121.,122.,.44],[.321,83.,.341,-1.091,-184.,245.,-39.,196.,.931],[.519,34.,-.14,-3.23,-214.,209.,-78.,144.,1.122],[.652,54.,-.158,-5.094,-154.,256.,84.,123.,1.11],[.769,64.,.17,-5.986,-194.,186.,165.,-124.,.834],[.872,88.,.373,-6.564,-211.,35.,-16.,94.,.664],[.951,43.,.214,-6.39,-171.,-35.,-17.,115.,.387],[1.,.0,.0,-6.283185,-139.,-69.,27.,34.,.0]],
	"brace":[REST,[.134,47.,.323,-.474,-176.,41.,31.,96.,.37],[.297,98.,.352,-.51,-67.,197.,168.,76.,.692],[.387,63.,.043,-.493,-29.,206.,161.,87.,.74],[.534,123.,.49,-.722,-27.,186.,147.,-148.,.98],[.672,107.,.372,-.389,-74.,147.,206.,-142.,.829],[.832,87.,.127,-.104,-168.,47.,146.,-86.,.594],END],
	"bow":[REST,[.173,61.,.229,-.37,-114.,183.,37.,132.,.527],[.313,32.,-.111,-.731,-127.,264.,148.,91.,.741],[.422,68.,.271,.362,-93.,73.,231.,-121.,.928],[.539,36.,-.114,.124,-194.,47.,69.,81.,.618],[.624,17.,-.077,-.766,-76.,127.,95.,127.,.32],[.764,29.,.211,-.831,-106.,78.,46.,211.,.323],[.857,24.,.177,-.762,-117.,41.,17.,182.,.227],END],
	"pass":[[0.,38.,-.096,-3.04,-207.,196.,-58.,164.,1.07],[.097,62.,.184,-1.672,-188.,154.,-118.,142.,1.13],[.181,112.,.512,-.876,-99.,62.,-207.,187.,.92],[.264,171.,.793,-.634,-126.,-41.,-173.,208.,.74],[.338,149.,.923,.075,-194.,-43.,98.,-165.,1.033],[.396,133.,.68,1.417,-137.,-16.,214.,-218.,1.347],[.494,91.,.397,2.855,-184.,169.,196.,-119.,1.523],[.57,64.,.014,3.395,-211.,258.,66.,95.,1.443],[.672,106.,-.135,4.516,-133.,204.,159.,-72.,1.222],[.746,142.,.296,5.679,86.,113.,192.,-134.,.995],[.826,87.,.184,6.14,105.,147.,109.,81.,.841],[.918,27.,-.078,6.504,-71.,62.,146.,96.,.497],[1.,0.,0.,6.283185,-139.,-69.,27.,34.,0.]],
	"vault":[REST,[.09,75.,.354,-.52,-167.,61.,-65.,186.,.28],[.197,152.,.682,-.839,-155.,32.,-146.,145.,.53],[.274,33.,.119,-.582,-126.,197.,189.,76.,.85],[.365,12.,-.053,.061,-62.,349.,77.,-62.,1.14],[.463,64.,.296,.39,-167.,187.,124.,177.,1.3],[.563,104.,.391,.516,-168.,138.,79.,97.,1.46],[.646,44.,.177,.198,-212.,242.,-92.,116.,1.24],[.711,26.,.179,-.218,-118.,176.,206.,-125.,.962],[.781,163.,.68,.371,-27.,8.,188.,-143.,.891],[.838,177.,.717,.77,36.,7.,118.,-87.,.81],[.931,62.,.31,.36,-82.,-13.,42.,127.,.351],END],
	"bloom":[REST,[.08,35.,.031,-.34,-42.,95.,128.,114.,.19],[.165,93.,.33,-.61,-28.,127.,124.,127.,.46],[.235,38.,-.083,-1.16,-198.,168.,154.,172.,.77],[.32,17.,-.131,-3.24,-272.,198.,54.,-32.,.94],[.398,25.,-.147,-5.47,-204.,262.,71.,52.,1.16],[.489,20.,-.237,-6.94,-119.,356.,40.,118.,1.22],[.565,17.,-.261,-7.04,-93.,369.,71.,146.,1.21],[.63,31.,-.072,-6.685,-79.,279.,187.,-78.,1.34],
		[0.649754,21.,-0.118,-7.062,-181.,189.,119.,57.,1.],
		[0.669664,13.,-0.092,-7.267,-129.,137.,217.,19.,0.72],
		[0.686963,26.,-0.169,-7.43,-143.,232.,136.,-86.,0.75],
		[0.705133,48.,0.147,-6.701,-212.,174.,168.,-142.,1.13],
		[0.721949,89.,0.459,-5.988,-108.,17.,269.,-166.,1.47],
		[0.741085,67.,0.239,-5.782,98.,85.,182.,44.,1.18],
		[0.763894,19.,-0.192,-6.628,-26.,197.,193.,114.,0.71],
		[0.777424,32.,-0.249,-7.262,-267.,178.,54.,96.,1.33],
		[0.801682,36.,-0.05,-9.06,-317.,87.,12.,-22.,1.69],
		[0.826424,16.,-0.193,-12.527,-154.,272.,141.,54.,1.59],
		[0.845366,28.,-0.334,-13.236,-88.,366.,65.,88.,1.09],
		[0.866145,14.,-0.212,-13.282,-144.,331.,99.,43.,1.271],
		[0.876873,63.,0.135,-12.747,-101.,201.,208.,-68.,1.39],
		[0.885378,121.,0.608,-12.212,-41.,53.,245.,-188.,1.37],
		[0.902581,154.,0.686,-12.061,146.,16.,168.,-131.,1.04],
		[0.918817,161.,0.59,-11.967,187.,32.,98.,-102.,0.83],
		[0.941336,97.,0.37,-12.124,73.,62.,157.,-57.,0.598],
		[0.970040,21.,0.027,-12.73,-101.,134.,92.,84.,0.341],
		[1.000000,0.,0.,-12.566371,-139.,-69.,27.,34.,0.]],
	"hurt":[REST,[.21,30.,-.41,.41,-183.,66.,28.,115.,.63],[.46,58.,-.11,.23,-133.,32.,96.,77.,.46],END],
	"warp":[REST,[.109,67.,.24,-.518,-82.,121.,172.,88.,.463],
		[.223,128.,.616,-.811,-14.,95.,164.,125.,.835],
		[.336,33.,.101,-2.647,-162.,246.,81.,32.,1.26],
		[.484,22.,-.138,-5.761,-241.,113.,133.,-76.,1.517],
		[.627,48.,.283,-6.507,-146.,57.,201.,81.,1.07],
		[.779,57.,.224,-6.72,-199.,32.,87.,62.,.67],
		[1.,.0,.0,-6.283185,-139.,-69.,27.,34.,.0]],
	"rift":[REST,[.108,109.,.501,-.886,-97.,127.,125.,137.,.501],
		[.221,71.,.863,-1.135,-224.,71.,-114.,163.,1.03],
		[.346,79.,.56,-.301,-108.,231.,154.,-33.,1.27],
		[.438,39.,.121,1.147,101.,169.,177.,-149.,1.424],
		[.519,38.,-.231,3.536,-197.,237.,76.,-64.,1.471],
		[.606,48.,-.127,5.531,-287.,159.,62.,63.,1.211],
		[.694,72.,.437,6.397,-58.,18.,221.,-137.,1.137],
		[.798,134.,.56,6.774,103.,6.,167.,-153.,.916],
		[.909,66.,.23,6.318,-112.,24.,121.,73.,.51],
		[1.,.0,.0,6.283185,-139.,-69.,27.,34.,.0]],
	"soar":[REST,[.083,119.,.523,-.61,-151.,19.,-93.,178.,.46],
		[.172,135.,.753,-.96,-231.,32.,-133.,171.,.831],
		[.238,96.,.443,-.41,-129.,11.,177.,104.,1.097],
		[.293,42.,.15,.192,-29.,231.,216.,-66.,1.271],
		[.355,33.,-.234,-.431,-124.,366.,94.,-49.,1.39],
		[.426,71.,.076,-1.972,-241.,102.,153.,124.,1.449],
		[.484,64.,.24,-2.604,-142.,24.,183.,166.,1.237],
		[.541,92.,.04,-3.238,-192.,16.,-49.,47.,1.214],
		[.587,46.,.281,-2.528,-96.,147.,247.,-53.,1.306],
		[.632,29.,-.214,-2.211,-147.,339.,58.,-26.,1.162],
		[.702,54.,.321,-2.986,-147.,148.,113.,51.,1.389],
		[.76,41.,.437,-4.81,-196.,291.,12.,134.,1.473],
		[.804,164.,.754,-6.04,-66.,11.,208.,-112.,1.512],
		[.873,148.,.694,-5.91,107.,31.,168.,-157.,1.028],
		[.937,69.,.301,-6.229,-83.,62.,122.,57.,.526],
		[1.,.0,.0,-6.283185,-139.,-69.,27.,34.,.0]],
	"cast":[REST,[.22,29.,-.11,-.54,-175.,124.,-97.,141.,.18],[.44,23.,.20,.27,-48.,182.,210.,81.,.46],[.62,36.,.28,.52,22.,109.,207.,-114.,.83],END],
}
var cast_ink=[[],[]]
var cuffs=[[],[]]
var walking=.0
var cuff_depth=[.0,.0]

# Render bias in the two orthographic character passes. The rig, hit positions,
# cloth simulation and silhouette in screen space are all left untouched.
func clear_walk_hands(eye):
	var near_side=stem.global_basis.x.normalized().dot(eye)
	for i in 2:
		var layer=walking*smoothstep(.04,.54,near_side*(2*i-1))
		var front=(arms[i][2].global_position-stem.global_position).dot(eye)
		var bias=layer*clampf(.41-front,.0,.367)
		if absf(bias-cuff_depth[i])<.00001:continue
		cuff_depth[i]=bias
		for surface in cuffs[i]:surface.set_instance_shader_parameter("cuff_depth",bias)

func shade_limb(parent,i,is_cuff=false):
	if parent is MeshInstance3D and parent.material_override is ShaderMaterial:
		var m=parent.material_override.duplicate()
		parent.material_override=m
		cast_ink[i].append(m)
		if is_cuff:cuffs[i].append(parent)
	for node in parent.get_children():shade_limb(node,i,is_cuff)
var test_motion=false
var idle_age=0.
var relaxed_age=.0
var weight=0.
var sprint=0.
var walk_left=0.
var lean_q=0.
var gaze=0.
var bob_t=0.
var float_height=.0
var dissolve=.0
var acting_phase=.0
var relax=0.
var last_root=0.
var sole_angles=[0.,0.]
var braking=0.
var turn_weight=0.
var hem=0.
var last_facing=1.
var stand=0.
var poise=0.
var settled_lead=1.
func window(t,a,b,c,d):
	return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))
func pose(dt,dx,face,act,u,jump,vy,land,swing,inspect=0.,slow_walk=false):
	tides.begin_frame()
	clock+=dt
	# Hand a live pose to the next action. Only interrupted returns use this
	# short joint blend. Never advance or retime the destination clip.
	if act!=gesture and not preview and arm_ready and gesture!="" and acting_phase<.965:
		blend_arm[0]=old_arm[0];blend_arm[1]=old_arm[1]
		blend_time=.061
	blend_time=maxf(.0,blend_time-dt)
	if act=="lost" and gesture!="lost":fall_pose.capture(self)
	if act!="lost" and gesture=="lost":
		for m in silk:m.set_shader_parameter("ground_fit",Vector4.ZERO)
	gesture=act
	acting_phase=u
	var aria_time=u*Aria.DURATION
	if act=="bloom":u=Aria.gesture(aria_time)
	dissolve=.0
	var root_forward=.0
	var spin_lean=.0
	var ankle_flick=.0
	var dstep=absf(dx)
	var casting=act=="cast"
	var basic=act in ["cut","rise","spin"]
	var stride_ok=act=="" or casting or (basic and recovery_stride)
	var moving=stride_ok and (not preview or test_motion) and dstep>.00001
	stepping=moving and jump<.08
	var speed=dstep/maxf(dt,.0001) if moving else 0.
	var go=clampf(speed/PACE,0.,1.)
	var airborne=jump>.1
	motion=move_toward(motion,go,dt*(7.4 if go>motion else 5.9))
	sprint=move_toward(sprint,smoothstep(1.57,3.96,speed) if not airborne else sprint,dt*6.62)
	air=move_toward(air,jump,dt*8.7)
	var run=motion*(1.-air)
	var f=1. if face>=0 else -1.
	if act=="" and jump<.08 and speed<.07:
		idle_age+=dt
	else:idle_age=0.
	var recover=smoothstep(.756,1.,u) if act not in ["","lost"] else .0
	var relaxed=(1.-motion)*(1.-air) if act=="" else recover*(1.-air)
	# Keep breathing and weight shifts running in guard. Only the off-duty
	# gestures start their own timer when the character relaxes.
	relaxed_age=relaxed_age+dt if idle_age>.0 and dance.combat<=.0 else .0
	var time=fmod(idle_age if preview else relaxed_age,17.8)
	# Listen, smooth the ribbon, glance up, then stretch one ankle.
	relax=lerpf(relax,window(time,3.13,3.87,4.84,5.61)*relaxed,1.-exp(-dt*10.))
	gaze=lerpf(gaze,window(time,7.31,8.11,9.17,10.1)*relaxed,1.-exp(-dt*9.))
	stand=lerpf(stand,window(time,11.6,12.6,14.73,15.71)*relaxed,1.-exp(-dt*9.))
	poise=lerpf(poise,relaxed*(1.-stand)*(1.-gaze),1.-exp(-dt*(7.7+15.*recover)))
	var listen=window(time,1.78,2.24,2.61,2.95)*relaxed
	var breathe=sin(clock*2.92)
	var facing_blend=clampf(maxf(run,air),0.,1.)
	footing=move_toward(footing,relaxed,dt*(7.74 if act=="" else 13.24))
	var dest=f*lerpf(LOOK_BACK.x,lerpf(1.308,1.469,sprint),facing_blend)+(.055*relax-.091*stand)*f
	if act!="":dest=lerpf(f*1.375,dest,recover)
	var prev=heading
	if preview:heading=inspect
	else:heading=rotate_toward(heading,dest,dt*(16.6 if act!="" else 11.86))
	turn_speed=lerpf(turn_speed,wrapf(heading-prev,-PI,PI)/maxf(.002,dt),1.-exp(-dt*13.8))
	turn_weight=lerpf(turn_weight,clampf(absf(turn_speed)*.085,0.,1.),1.-exp(-dt*22.))
	if moving and jump<.08 and (preview or absf(heading-dest)<.78):
		stride=lerpf(STEP,RUN,sprint)
		phase=fposmod(phase+dstep/stride,1.)
	settled_lead=lerpf(settled_lead,clampf(sin(heading)*2.45,-1.,1.),1.-exp(-dt*12.))
	var st=phase*TAU
	var torso_rhythm=cos(st-.12)
	var pass_through=cos(st*2.-.49)
	var locomoting=act=="" and not airborne
	var duty=lerpf(.552,Steps.CONTACT,sprint)
	var locomotion=sin(st*2.+.19)
	var b=sin(st+.14)
	var sway=sin(clock*1.37)
	var shift_body=run*(-b*(11.-5.*sprint))+(1.-run)*(5.*sway+17.*stand-8.*relax-12.*poise)
	var tick=fposmod(phase,.5)
	var sprint_core=ease_frames(tick,Steps.RISE)
	var comp=(1.-run)*(4.92+breathe*1.32)+run*lerpf(25.2+17.3*pass_through,sprint_core[0],sprint)+land+turn_weight*16.
	var side_view=clampf(sin(heading)*1.229,-1.,1.)
	var posture=.038*footing+run*lerpf(.023,sprint_core[1]+.079,sprint)+.16*air+.11*turn_weight+.041*relax
	var open_chest=lerpf(LOOK_BACK.y-LOOK_BACK.x,-.152,facing_blend)*side_view
	var theta=-run*(.111+.147*sprint)*torso_rhythm-.049*(1.-run)*breathe-.113*relax-.129*gaze
	theta+=open_chest*clampf(footing+run,.0,1.)
	var wrist=v(-164.+sway*6.,-55.+4.*breathe,58.+7.*sway)
	var other=v(133.+sway*4.,-45.+6.*breathe,95.-7.*sway)
	var roll=run*(.052*b-.03*sprint)+.03*breathe+.078*relax-.062*stand+.073*poise
	var elbows=0.
	wrist=wrist.lerp(v(-154.,-56.,71.),stand)
	wrist=wrist.lerp(v(-152.+sway*6.,-68.+2.6*breathe,-68.+sway*6.),poise)
	other=other.lerp(v(67.+6.*sway,66.+5.*breathe,153.+7.*sway),poise)
	if side_view<.0 and poise>.0 and act in ["","hurt","lost"]:
		var palm=wrist
		wrist=wrist.lerp(v(-other.x,other.y,other.z),poise*absf(side_view))
		other=other.lerp(v(-palm.x,palm.y,palm.z),poise*absf(side_view))
	other=other.lerp(v(36.+8.*sin(clock*7.),110.+7.*sin(clock*7.),119.),relax)
	wrist=wrist.lerp(v(-93.,54.,139.),gaze*.84)
	var flare=.116*run+.32*air
	var snap=0.
	var heel=0.
	var k=clampf(vy*.178,-1.,1.)
	var sw=-cos(st-.221-.124*sprint)
	var trail=0.
	if run>.001:
		var arm_a=v(-149.,-64.+25.*sw*sw,39.+88.*sw)
		var arm_b=v(144.,-61.+24.*sw*sw,38.-85.*sw)
		var right=ease_frames(phase,SPRINT_ARMS)
		var left=ease_frames(fposmod(phase+.5,1.),SPRINT_ARMS)
		var runner_a=v(right[0],right[1],right[2])
		var runner_b=v(-left[0],left[1],left[2])
		wrist=wrist.lerp(arm_a.lerp(runner_a,sprint),run)
		other=other.lerp(arm_b.lerp(runner_b,sprint),run)
		elbows=sprint*run
	if air:
		wrist=wrist.lerp(v(-179.,89.-57.*k,-73.-59.*k),air)
		other=other.lerp(v(111.,135.+103.*k,116.),air)
		theta-=.46*air*k
	if KEYS.has(act):
		var ch=ease_frames(u,KEYS[act])
		snap=window(u,.0,.168,.813,1.)
		if act=="bloom":snap=window(aria_time,.0,.558,5.36,Aria.DURATION)
		if act in ["warp","rift","soar"]:snap=window(u,.0,.094,.882,1.)
		if act=="pass":snap=1.-smoothstep(.818,1.,u)
		# V5's torso turn drives the hand through depth. On the ground
		# the load shifts through the ankles instead of launching the root.
		comp+=ch[0]*(.34 if basic else 1.)
		posture+=ch[1]*(.49 if basic else 1.)
		theta+=f*ch[2]
		var lead_hand=v(ch[3],ch[4],ch[5])
		var free_hand=v(146.,57.+38.*sin(u*PI),ch[6])
		if basic:
			# An open hand follows a high diagonal, an underhand reverse, then
			# the outside arc of the pirouette. Bend the free elbow into the chest.
			var gather=window(u,.012,.22,.71,.953)
			var counter_hand=v(62.,115.,113.) if act=="cut" else v(112.,58.,97.) if act=="rise" else v(80.,129.,112.)
			free_hand=free_hand.lerp(counter_hand,gather*.67)
			if act=="spin":lead_hand.y=lerpf(lead_hand.y,170.+44.*sin(u*TAU-.76),.47*gather)
		wrist=wrist.lerp(lead_hand,snap)
		other=other.lerp(free_hand,snap)
		flare+=ch[7]
		if act=="warp":
			dissolve=window(u,.061,.202,.447,.652)
			heel=.26*window(u,.088,.284,.434,.722)
			other=other.lerp(v(41.,124.,144.),window(u,.0,.11,.247,.424))
			other=other.lerp(v(231.,146.,-44.),window(u,.231,.515,.616,.91))
			roll+=.293*f*sin(u*TAU)*snap
			ankle_flick=window(u,.081,.282,.532,.762)
		if act=="rift":
			dissolve=.83*window(u,.124,.216,.269,.381)
			other=other.lerp(v(57.,162.,162.),window(u,.0,.131,.239,.41))
			other=other.lerp(v(258.,106.,-112.),window(u,.35,.516,.618,.813))
			other=other.lerp(v(217.,12.,-124.),window(u,.61,.697,.787,.961))
			roll+=.323*f*sin(2.17*TAU*u)*snap
			ankle_flick=window(u,.131,.325,.621,.838)
			spin_lean=.26*window(u,.162,.336,.476,.618)
			root_forward=.176*window(u,.12,.25,.419,.561)
		if act=="soar":
			other=other.lerp(v(111.,149.,165.),window(u,.0,.137,.231,.301))
			other=other.lerp(v(264.,92.,-96.),window(u,.214,.342,.429,.549))
			other=other.lerp(v(56.,131.,132.),window(u,.411,.514,.628,.749))
			other=other.lerp(v(273.,159.,-151.),window(u,.672,.778,.838,.973))
			roll+=f*(.28*sin(3.*u*TAU)-.14*window(u,.061,.187,.227,.271))*snap
			root_forward=.26*window(u,.08,.157,.204,.254)-.186*window(u,.439,.537,.642,.75)
			ankle_flick=window(u,.208,.348,.714,.828)
			spin_lean=-TAU*smoothstep(.602,.798,u)
		if act=="bloom":
			other=other.lerp(v(29.,142.,118.),window(u,.0,.08,.17,.28))
			other=other.lerp(v(257.,161.,62.),window(u,.15,.28,.36,.43))
			other=other.lerp(v(102.,188.,155.),window(u,.34,.44,.53,.641))
			other=other.lerp(v(229.,52.,-95.),window(u,.534,.663,.795,.92))
			var t=aria_time
			other=other.lerp(v(107.,94.,161.),window(t,2.21,2.53,2.892,3.216))
			other=other.lerp(v(296.,116.,-35.),window(t,3.13,3.42,3.93,4.37))
			other=other.lerp(v(74.,151.,117.),window(t,4.038,4.39,4.558,4.701))
			other=other.lerp(v(236.,113.,-162.),window(t,4.461,4.78,4.965,5.367))
			heel=1.38*window(t,.544,1.398,1.866,2.846)
			heel+=.417*window(t,2.04,2.543,2.742,3.311)
			heel+=1.749*window(t,3.193,4.198,4.506,5.059)
			var pirouette=window(t,3.451,3.871,4.172,4.532)
			roll+=f*(.33*sin(TAU*u)-.14)*snap*(1.-smoothstep(2.11,2.577,t))
			roll+=f*(.217*window(t,2.267,2.724,2.786,3.064)-.297*window(t,2.89,3.123,3.236,3.516)+.21*pirouette-.337*window(t,4.54,4.776,4.936,5.338))
			ankle_flick=window(t,.541,1.296,1.961,3.184)+window(t,3.239,3.74,4.528,5.048)
			root_forward=.11*snap*sin(PI*2.*u)
			root_forward+=.218*window(t,2.616,3.056,3.189,3.63)-.14*pirouette+.224*window(t,4.494,4.772,5.114,5.542)
			spin_lean=-.266*pirouette
		if act=="vault":
			spin_lean=smoothstep(.218,.737,u)*TAU
			heel=1.72*pow(maxf(.0,sin(PI*clampf((u-.203)/.586,.0,1.))),1.06)
			other=other.lerp(v(262.,56.,-96.),window(u,.21,.34,.611,.79))
			other=other.lerp(v(118.,53.,127.),window(u,.271,.455,.536,.696))
			roll+=f*.17*sin(u*TAU)*snap
			ankle_flick=window(u,.19,.34,.648,.794)
		if act=="cut":
			other=other.lerp(v(82.,116.,138.),window(u,.01,.19,.275,.457))
			other=other.lerp(v(195.,21.,-100.),window(u,.33,.495,.63,.853))
			roll-=.298*sin(PI*u)*f
			root_forward=.078*window(u,.24,.532,.618,.95)-.041*window(u,.0,.166,.236,.358)
		if act=="rise":
			roll+=.285*sin(TAU*u)*f
			root_forward=.067*window(u,.18,.414,.511,.832)
			ankle_flick=window(u,.32,.56,.718,.84)*(.536 if airborne else .0)
		if act=="dash":
			other=other.lerp(v(93.,136.,126.),window(u,.02,.146,.191,.34))
			other=other.lerp(v(204.,57.,-133.),window(u,.276,.55,.74,.88))
			roll-=.293*sin(PI*u)*f
			heel=.332*window(u,.126,.341,.62,.866)
			dissolve=window(u,.163,.308,.638,.832)
			ankle_flick=window(u,.08,.25,.71,.891)
		if act=="brace":
			roll-=.154*f*window(u,.086,.278,.639,.88)
			other=other.lerp(v(223.,125.,-117.),window(u,.239,.396,.717,.833))
		if act=="bow":
			other=other.lerp(v(49.,109.,107.),window(u,.424,.604,.854,.938))
			roll+=.094*f*window(u,.61,.848,.87,.964)
		if act=="pass":
			var plunge=window(u,.117,.303,.397,.651)
			roll+=f*(.321*sin(6.*u)-.162)*snap
			root_forward=.246*plunge-.074*window(u,.469,.556,.678,.823)
			other=other.lerp(v(229.,133.,-129.),window(u,.113,.293,.439,.584))
			other=other.lerp(v(79.,185.,107.),window(u,.61,.776,.813,.951))
			dissolve=1.-smoothstep(.004,.164,u)
			heel=.297*(1.-smoothstep(.03,.218,u))+.177*window(u,.227,.388,.446,.602)
			ankle_flick=1.-smoothstep(.404,.74,u)
			spin_lean=.197*plunge
		if act=="spin":
			roll+=.267*sin(TAU*u)*f
			other=other.lerp(v(196.,127.,43.),window(u,.24,.39,.65,.88))
			ankle_flick=window(u,.216,.346,.579,.757)*(.62 if airborne else .0)
			spin_lean=.194*window(u,.283,.434,.499,.67) if airborne else .0
	float_height=heel
	var twist=theta*.576 if act not in ["spin","dash","bloom","pass","warp","rift","soar"] else theta-.383*f*sin(u*TAU)*snap
	var hip_swing=-run*(.167+.164*sprint)*torso_rhythm
	var pelvis_yaw=heading+twist-hip_swing
	var rest_pose=footing*(1.-air)*(1.-run)
	comp+=rest_pose*(16.6+1.17*breathe)
	var bank=Basis(Vector3.UP,heading)*Basis(Vector3.RIGHT,spin_lean)*Basis(Vector3.UP,-heading)
	stem.basis=(bank*Basis(Vector3.UP,pelvis_yaw)*Basis(Vector3.BACK,-.052*run*b-.032*stand)).scaled(Vector3.ONE*.002)
	stem.position=v(shift_body*.002*cos(heading),(.002*(467.-comp))+heel,.002*(-shift_body*sin(heading)+11.*run*b))
	stem.position+=v(sin(heading),0.,cos(heading))*(root_forward+rest_pose*(.029+.009*sway))
	torso.position=v(0.,39.+breathe*1.71,0.)
	torso.rotation=Vector3(posture,theta-twist+hip_swing,roll)
	var aim=side_view*lerpf(LOOK_BACK.z-LOOK_BACK.y,-.161,facing_blend)-.40*(theta-open_chest)
	if act!="":aim=clampf(-wrapf(theta,-PI,PI)*.46,-.45,.45) if act not in ["spin","dash","bloom","pass","warp","rift","soar"] else .31*f*sin(TAU*u)*snap
	aim+=f*(gaze*.42+.172*listen)
	if preview and act=="":aim=lerpf(aim,-.082*sin(heading)*run,smoothstep(1.41,2.73,absf(wrapf(heading,-PI,PI))))
	if recover>.0:aim=lerpf(aim,side_view*(LOOK_BACK.z-LOOK_BACK.y),recover)
	var look=clampf(aim+turn_speed*.017,-.65,.65)
	var balance=lerpf(.79,.877,run*sprint)
	if act=="" and not airborne:balance=lerpf(balance,.18,run)
	var counter=clampf(-posture*balance,-.65,.29)
	var neck_bank=.036*sin(2.46*clock)-side_view*.084*(1.-run)-.143*listen+.11*relax+.132*stand+.031*run*sin(st)-roll*.39
	var response=1.-exp(-dt*22.)
	turn_neck=lerpf(turn_neck,look,response)
	neck_pitch=lerpf(neck_pitch,counter+.014+.015*breathe+.16*relax-.162*gaze,response)
	neck_roll=lerpf(neck_roll,neck_bank,response)
	nape.rotation=Vector3(neck_pitch,turn_neck,neck_roll)
	var blink=absf(fmod(clock+.48,3.71)-1.92)
	var wink=1.-smoothstep(.013,.102,blink)
	# A glance is driven by the offered hand, never by camera azimuth.
	var eye_aim=.0 if preview else f*.64*dance.offering*(1.-run)
	var resolve=.0
	var breath_out=.0
	var gaze_y=.0
	var expression=.0
	if act=="bloom":
		# Use the same local clock as the two close shots and the final cast.
		# No random double-blink when V is pressed halfway through the idle cycle.
		var s=aria_time
		var hush=window(s,1.32,1.547,1.682,1.884)
		var gather=window(s,4.166,4.302,4.476,4.615)
		var look_in=window(s,.196,.507,.774,1.374)
		var look_out=window(s,4.488,4.65,4.989,5.483)
		wink=wink*(1.-window(s,.0,.109,5.39,5.78))+hush+gather
		resolve=.84*look_in+.48*hush+.72*window(s,1.693,1.991,3.75,4.25)+.62*gather+.65*look_out
		breath_out=.51*window(s,.629,.913,1.166,1.395)+.68*window(s,1.723,1.971,2.076,2.408)+.96*window(s,4.563,4.735,4.931,5.112)
		expression=.44*hush+.35*gather+.45*window(s,5.018,5.35,5.52,5.894)
		gaze_y=.56*look_in-.54*hush+.85*window(s,1.647,1.84,2.304,2.722)-.41*gather+.17*look_out
		eye_aim=lerpf(eye_aim,f*(.72-.91*look_in-.6*hush+.274*look_out),window(s,.0,.259,5.174,5.721))
		nape.rotation.x+=.048*look_in-.124*hush+.056*window(s,1.726,1.975,2.18,2.58)-.092*gather+.036*look_out
	var hair_pitch=deg_to_rad(dance.neck_follow) if act=="" and not airborne else posture+neck_pitch
	if dance.staged.own(act):
		hair_pitch=dance.staged.follow_pitch
	if dance.mending and act=="":
		var close=smoothstep(.127,.277,dance.mend_phase)*(1.-smoothstep(.617,1.,dance.mend_phase))
		wink=maxf(wink,close*(1.-.76*run))
	if act=="lost":
		wink=maxf(wink,smoothstep(.037,.174,u))
		hair_pitch+=.13*window(u,.291,.467,.507,.711)-.092*window(u,.59,.73,.74,.91)
	heads.react(clock,wink,flash,run,turn_speed,hair_pitch,eye_aim,st)
	heads.portrait.set_shader_parameter("smile",expression)
	heads.portrait.set_shader_parameter("look_up",gaze_y)
	heads.portrait.set_shader_parameter("resolve",resolve)
	heads.portrait.set_shader_parameter("breath",breath_out)
	for i in 2:
		var j=i*2-1
		var primary=0 if f>0. else 1
		var main_arm=i==primary if act!="" and act!="hurt" and act!="lost" else i==0
		var shoulder=torso.transform*v(55*j,146.,0.)
		var goal=(wrist if main_arm else other)
		if act!="" and act!="hurt" and act!="lost":goal.x*=f
		var target=torso.transform*goal
		if casting and main_arm and not preview and absf(aim_pitch)>.001:
			var lift=window(u,.102,.406,.577,.913)
			var release=Vector3(f*cos(aim_pitch),sin(aim_pitch),.0)
			var along=stem.global_basis.orthonormalized().inverse()*release
			target=target.lerp(shoulder+along*225.+v(j*11.,.0,11.),lift)
		if blend_time>.0 and not preview:
			target=target.lerp(blend_arm[i],smoothstep(.0,.061,blend_time))
		old_arm[i]=target
		if basic:
			var span=211. if main_arm else 177.
			var dist=target-shoulder
			var reach=lerpf(245.,span,window(u,.0,.163,.796,.991))
			target=shoulder+dist.limit_length(reach)
		place_arm(i,j,shoulder,target,torso.basis*v(j*.54,-.37-elbows*.222,-.87-.35*elbows))
		var away=smoothstep(-.079,.115,global_position.z-stem.to_global(v(j*36.,-43.,0.)).z)
		var palm_depth=smoothstep(-.104,.22,global_position.z-stem.to_global(shoulder.lerp(target,.43)).z)
		var occlusion=Vector2(palm_depth,away)
		if occlusion.distance_squared_to(last_depth[i])>.000025 or flash!=last_flash:
			for idx in cast_ink[i].size():
				var mat=cast_ink[i][idx]
				mat.set_shader_parameter("depth",palm_depth if idx<arm_count[i] else away)
				if flash!=last_flash:mat.set_shader_parameter("flash",flash)
			last_depth[i]=occlusion
		var hand_pose=arms[i][2]
		if basic:
			var wave=window(u,.052,.249,.742,.964)
			var roll_wrist=(.29 if act=="cut" else -.38 if act=="rise" else .19)
			var wrist_arc=.26*sin(u*TAU-.78)+roll_wrist
			hand_pose.basis=hand_pose.basis*Basis(Vector3.BACK,j*wrist_arc*wave*(1. if main_arm else -.51))*Basis(Vector3.UP,.39*wave*j)
		var offered=poise*smoothstep(-.15,.71,j*side_view)
		if offered>.0:
			var palm_turn=Basis(Vector3.BACK,-j*1.917)*Basis(Vector3.UP,-j*.711)*Basis(Vector3.RIGHT,-.441)
			hand_pose.basis=hand_pose.basis.orthonormalized().slerp(palm_turn,.671*offered).orthonormalized()
		var flex=clampf(sprint*run*.744+snap*(.174 if act in ["bloom","dash"] else (.59 if main_arm else .37)),.0,1.)
		if basic:flex=lerpf(flex,.125 if main_arm else .28,snap)
		for h in 4:
			var digit=hand_pose.get_child(h+1)
			digit.position=v(0.,-26.,10.6-h*7.2)
			if i==1:digit.rotation.x=h*.09-.11
			digit.rotation.z=lerpf(-j*(.089+.072*h)*poise,-j*1.13,flex)
			digit.position.y=-26.+flex*(3.+.38*h)
			digit.position.x=-j*flex*3.6
		if run>.0:
			hand_pose.basis=hand_pose.basis*Basis(Vector3.UP,-j*run*.461)*Basis(Vector3.RIGHT,.19*run)
		if main_arm:grip=arms[i][2].to_global(v(0,-31,8))
		arm_ready=true
		var q=fposmod(phase+i*.5,1.)
		var zeta=clampf((q-duty)/(1.-duty),0.,1.)
		var arc=sin(PI*zeta)
		var zz=(.276-q)*STEP*500.
		var toe_off=clampf((q-.552)/.448,0.,1.)
		if q>.552:
			zz+=STEP*500.*smoothstep(.0,1.,toe_off)
			zz*=1.-.228*sin(toe_off*PI)
		var tilt=.0
		var yy=.0
		var rf=ease_frames(q,Steps.LINE)
		var wf=ease_frames(toe_off,Steps.WALK)
		zz=lerpf(zz,rf[0],sprint)
		tilt=lerpf(wf[1],rf[2],sprint)
		yy=lerpf(wf[0],rf[1],sprint)
		var leg=v(j*(31.+9.*footing),0.,j*(31.+65.*footing)*settled_lead-7.)
		if i==0:leg+=v(-21.*stand,24.*stand,24.*stand)
		leg=leg.lerp(v(j*(31.+arc*(5.+6.*sprint)),yy,zz),run)
		leg=leg.lerp(v(j*41.,115.+j*56.*k,j*141.+51.*k-34.),air)
		var plant_yaw=heading
		if snap:
			var lead_leg=f
			var step_len=89.+(105.*window(u,.129,.356,.647,.939) if act=="vault" else .0)
			if basic:step_len=67.+34.*window(u,.104,.297,.634,.961)
			var stance=v(j*49.,0.,j*lead_leg*step_len-9.)
			var back=j*f<0.
			var folded=v(j*57.,191.,-241.) if back else v(j*43.,76.,125.)
			if act=="dash":
				stance=v(j*36.,0.,j*f*86.)
				folded=v(j*61.,193.,-164.) if back else v(j*37.,27.,37.)
			if act=="rise":
				folded=v(j*48.,102.,-262.) if back else v(j*43.,157.,63.)
			if act=="spin":
				folded=v(j*71.,152.,-301.) if back else v(j*41.,101.,126.)
			if act=="vault":
				var curl=window(u,.3,.435,.576,.692)
				folded=(v(j*52.,135.,-251.) if back else v(j*48.,57.,111.)).lerp(v(j*64.,234. if back else 266.,-94. if back else 84.),curl)
			if act=="warp":
				stance=v(j*42.,.0,j*f*108.)
				folded=v(j*53.,144.,-216.) if back else v(j*33.,38.,64.)
			if act=="rift":
				stance=v(j*59.,.0,j*f*162.)
				var extend=window(u,.304,.442,.538,.693)
				folded=v(j*56.,162.-49.*extend,-179.-154.*extend) if back else v(j*39.,121.-83.*extend,127.+47.*extend)
			if act=="soar":
				var dive=window(u,.617,.706,.735,.804)
				var catch=window(u,.323,.429,.453,.53)
				stance=v(j*63.,.0,j*f*(129.+87.*window(u,.046,.164,.261,.33)))
				folded=v(j*52.,152.+49.*catch,-319.) if back else v(j*42.,177.-96.*catch,146.+54.*catch)
				folded=folded.lerp(v(j*67.,231. if back else 269.,-147. if back else 77.),dive)
			if act=="bloom":
				folded=v(j*41.,169.,-164.) if back else v(j*24.,2.,25.)
				var twirl=window(aria_time,3.274,3.77,4.215,4.768)
				folded=folded.lerp(v(j*77.,211.,-284.) if back else v(j*47.,96.,121.),twirl)
				var sweep=window(aria_time,4.46,4.996,5.242,5.62)
				stance=stance.lerp(v(j*62.,.0,j*f*196.-23.),sweep)
			if act=="pass":
				folded=v(j*75.,76.,-405.) if back else v(j*51.,42.,204.)
				stance=v(j*65.,0.,j*f*151.)
			if act in ["spin","dash","vault","bloom","pass","warp","rift","soar"]:
				plant_yaw=pelvis_yaw
			stance=stance.lerp(folded,ankle_flick)
			if basic and not airborne:
				var on_toe=window(u,.206,.427,.645,.887) if act=="spin" else window(u,.348,.546,.65,.847) if act=="rise" else .0
				if back:
					stance.y+=on_toe*(43. if act=="spin" else 17.)
					stance.z-=on_toe*23.
				if act=="spin":
					# One foot bears the weight while the free foot travels the turn.
					stance.z*=1.-on_toe*(.14 if back else .81)
			var lower=snap*(1.-air*(1.-ankle_flick))
			if casting or (recovery_stride and basic):lower*=1.-run
			leg=leg.lerp(stance,lower)
		leg.y-=467.-comp
		var foot=global_position+Basis(Vector3.UP,plant_yaw)*v(leg.x,(leg.y+467.-comp),leg.z)*.002
		var supporting=not preview and q<duty and stride_ok and air<.02 and run>.6 and moving and absf(heading-dest)<.23
		if locomoting:supporting=supporting and yy<.18 and absf(tilt)<.007
		var toe=j*(.112-.069*run)+.081*j*arc
		# Open the rear shoe towards the viewer while settling, keeping both knees bent.
		toe+=j*footing*(.068+.746*smoothstep(.0,.73,-j*side_view))
		var angle=plant_yaw+toe
		if not supporting and planted[i]:
			follow_through[i]=foot_points[i]-foot
			follow_through[i].y=0.
		if supporting and not planted[i]:
			supports[i]=foot+follow_through[i]
			sole_angles[i]=angle
			follow_through[i]=Vector3.ZERO
		if not supporting:
			follow_through[i]=follow_through[i].lerp(Vector3.ZERO,1.-exp(-dt*23.))
			foot+=follow_through[i]
		planted[i]=supporting
		if supporting:
			foot.x=supports[i].x;foot.z=supports[i].z;angle=sole_angles[i]
		if ground_level.is_valid() and not preview and air<.12 and jump<.01:
			var surface=float(ground_level.call(foot.x))
			if surface>=0:foot.y+=surface-global_position.y
		foot.y+=heel
		if absf(spin_lean)>.00001:foot=stem.global_position+bank*(foot-stem.global_position)
		leg=stem.to_local(foot)
		var pitch=tilt*run*(1.-snap)+air*(.76 if i==0 else .19)+(.31*stand if not i else .0)
		pitch+=ankle_flick*(.78 if j*f<0. else .413)
		var leg_twist=wrapf(angle-pelvis_yaw,-PI,PI)
		place_leg(i,j,v(j*33,0,0),leg,pitch,leg_twist)
	dance.pose(self,dt,act,u,f,run,airborne,st,sprint,land)
	if act=="lost":
		fall_pose.pose(self,u,f)
		for m in silk:m.set_shader_parameter("ground_fit",fall_pose.cloth)
	flare=maxf(flare,dance.spin)
	for idx in streamers.size():
		var strm=streamers[idx]
		var tilt=(1.-2.*idx)
		strm.rotation=Vector3(-.074-.158*run-.047*sin(clock*4.72+idx)-.307*flare,.081*tilt*sin(5.32*clock),tilt*(.121*run+.051*flare)+.028*sin(clock*4.12+idx)+.009*turn_speed)
	flare=maxf(flare,tides.perform(self,dt,act,u,face))
	if flash!=last_flash:
		for m in ink:m.set_shader_parameter("flash",flash)
		last_flash=flash
	walking=smoothstep(.02,.53,run)*(1.-smoothstep(.01,.58,sprint)) if locomoting else .0
	for m in silk:
		m.set_shader_parameter("t",clock)
		m.set_shader_parameter("stride",st)
		m.set_shader_parameter("waist",torso.basis)
		m.set_shader_parameter("adjust_y",torso.position.y-39.)
		m.set_shader_parameter("knee_a",legs[0][1].position)
		m.set_shader_parameter("knee_b",legs[1][1].position)
		m.set_shader_parameter("gather_knees",dance.gather_knees)
		m.set_shader_parameter("move",minf(1.,run+air*.75))
		m.set_shader_parameter("sweep",run*(.42+.78*sprint)+.48*air+.7*flare)
		m.set_shader_parameter("spin",clampf(turn_speed*.042+theta*.54+f*dance.spin*.61,-1.5,1.5))
		m.set_shader_parameter("flare",minf(1.29,flare))
		m.set_shader_parameter("hit",flash)

var arm_count=[0,0]
var last_flash=-1.
var last_depth=[Vector2(-2.,-2.),Vector2(-2.,-2.)]
func accessories():
	for i in 2:
		for n in arms[i]:shade_limb(n,i,n!=arms[i][0])
		arm_count[i]=cast_ink[i].size()
		for n in legs[i]:shade_limb(n,i)
