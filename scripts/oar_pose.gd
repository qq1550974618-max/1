extends RefCounted
# Pose tracks are independent of terrain displacement. Each row has time, pelvis settle,
# lean, ribcage yaw, grip translation xyz, then azimuth and elevation of the sword.
# A trailing one-hand guard. The guard hand and the blade are both behind
# the ribcage in camera depth. Neither the direction nor hilt is screen-aligned.
const Stand=[.0,-.029,.006,.938, .437,.093,-.643,-2.754,-.617]
const Crouch=[.0,.457,.523,1.117,.286,.19,-.51,-2.233,-.329]
const Still=[.0,.007,-.093,.816,.13,.67,-.466,-2.658,.965]
const Break=[.0,.52,-.31,.53,.125,.205,-.62,-2.622,-.317]
# The neutral guard and the three passing poses share a single moving hilt.
# World-forward is p[4], depth is p[6]. The blade passes the far side of the helm.
const WAIT=Stand
const MARCH_BASE=[.0,.005,.067,.751,.478,.197,-.658,-2.814,-.564]
# Fit the existing shells on the V5.14 frame. Both animation paths use
# the same dimensions. Long bones still span the two solved joint centres.
const TORSO_SIZE=Vector3(.890,.88,.893)
const HELM_SIZE=Vector3(.794,.856,.779)
const SHOULDER_SIZE=Vector3(.724,.727,.742)
const SHOULDER_OUT=.014
const ARM_RADIUS=.793
const WRIST_RADIUS=.839
const HAND_SIZE=Vector3.ONE*.824
const THIGH_RADIUS=.821
const CALF_RADIUS=.699
const KNEE_SIZE=Vector3(.748,.758,.762)
const BOOT_SIZE=Vector3(.874,.931,.891)
const GUARD=[.0,.117,.052,.888,.809,.797,.081,-2.969,1.749]
const GATHER=[.0,.127,.061,.956,.78,.947,.035,-2.917,1.243]
const HEIGHTEN=[.0,.114,.027,1.013,.664,1.174,-.123,-2.746,.611]
const CARRY=[.0,.139,.103,1.071,.722,1.093,-.216,-2.655,.285]

func backswing(f,attack):
	var gather=blend(GUARD,GATHER,smoothstep(.0,.313,f))
	var lift=blend(gather,HEIGHTEN,smoothstep(.228,.695,f))
	var p=blend(lift,CARRY,smoothstep(.626,.926,f))
	p[1]+=.048*sin(f*PI*1.35)-.048*sin(1.35*PI)*f
	if attack==1:
		p[5]+=.113*smoothstep(.591,.951,f)
		p[8]+=.216*smoothstep(.678,.958,f)
	return p

const LOAD=[
 CARRY,
 [0,.176,.125,1.134,.531,1.284,-.337,-2.754,.496],
 [0,.458,.268,1.412,.354,.185,-.512,-.953,-.329],
 [0,.318,.272,1.312,.708,.261,-.364,-.477,-.362],
 [0,.349,.456,1.633,-.409,.295,-.589,-2.985,-.14]
]
const TRACES=[
 # Low guard to a high backswing, step through, breastplate opens as the
 # cut passes behind, through, then in front of the playable lane.
 [
  [.141,.214,.091,1.539,.343,1.116,-.46,-2.845,.272],
  [.263,.226,.153,1.632,.233,1.074,-.548,-2.516,.293],
  [.359,.239,.232,1.342,.672,.926,-.504,-1.533,.156],
  [.453,.311,.377,.888,.981,.551,-.15,.017,-.139],
  [.545,.347,.359,.364,.79,.376,.421,1.366,-.168],
  [.676,.356,.282,.022,.233,.392,.691,2.527,-.076],
  [.804,.318,.171,.095,-.104,.429,.678,2.922,.012],
  [1.,.213,.103,.427,-.092,.367,.482,2.981,-.116]
 ],
 # Leaping overhead, timing the diagonal downstroke against the landing.
 [
  [.134,.091,-.082,1.535,.335,1.286,-.379,-2.828,.513],
  [.379,.017,-.16,1.685,.146,1.411,-.342,-2.426,.934],
  [.554,.046,.062,1.364,.438,1.279,-.466,-1.385,1.318],
  [.681,.107,.34,1.171,.729,1.039,-.318,-.337,.894],
  [.739,.271,.515,1.078,.918,.651,-.176,.008,.09],
  [.797,.549,.665,.988,.895,.21,.054,.12,-.498],
  [.892,.593,.671,1.111,.884,.231,.057,.2,-.553],
  [1.,.555,.626,1.215,.822,.21,.034,.194,-.373]
 ],
 [
  [.136,.511,.385,1.592,.339,.146,-.496,-.963,-.341],
  [.288,.469,.463,1.391,.583,.133,-.446,-.592,-.283],
  [.431,.167,.362,1.154,.897,.543,-.197,-.078,-.119],
  [.563,.009,-.042,.834,.71,1.095,.045,.237,.618],
  [.736,.02,-.225,.556,.476,1.415,.207,.816,1.197],
  [.879,.043,-.213,.387,.389,1.339,.175,1.633,1.218],
  [1.,.113,-.074,.478,.46,1.097,.097,2.161,1.129]
 ],
 # Two independent impulses (source 3.84 and 4.57). The reverse cut
 # rolls over the other shoulder, stops, then the hips lead the return.
 [
  [.065,.356,.373,1.428,.651,.223,-.411,-.594,-.427],
  [.149,.291,.23,1.326,.739,.542,-.479,-.467,-.101],
  [.206,.198,.035,.974,.792,.681,-.148,.169,.168],
  [.264,.216,-.036,.422,.514,.811,.472,1.429,.253],
  [.316,.302,-.217,.037,.018,.688,.691,2.615,.057],
  [.397,.361,-.329,-.413,-.57,.467,.591,3.298,-.106],
  [.474,.376,-.315,-.306,-.632,.415,.49,3.296,-.113],
  [.553,.278,-.206,.019,-.471,.491,.647,3.117,.129],
  [.642,.191,-.132,.327,-.298,.853,.568,2.864,.312],
  [.709,.133,-.073,.629,.051,1.157,.462,2.53,.492],
  [.774,.142,.071,1.129,.461,1.243,.183,1.55,.798],
  [.836,.307,.361,1.45,.932,.638,-.196,.066,-.177],
  [.894,.446,.569,1.558,.91,.248,-.367,-.551,-.388],
  [1.,.417,.506,1.619,.829,.224,-.425,-.43,-.409]
 ],
 # Shoulder drives the attack. Longsword remains behind the far hip.
 [
  [.104,.276,.524,1.731,-.438,.32,-.637,-2.984,-.173],
  [.232,.182,.587,1.524,-.55,.201,-.557,-2.873,-.107],
  [.405,.251,.526,1.312,-.368,.298,-.542,-2.923,-.034],
  [.532,.267,.564,1.345,-.408,.285,-.573,-2.945,-.15],
  [.697,.143,.603,1.496,-.513,.296,-.548,-2.991,-.158],
  [.807,.223,.638,1.744,-.501,.356,-.57,-3.045,-.086],
  [.869,.385,.552,1.858,-.397,.337,-.497,-2.939,.042],
  [.939,.408,.339,1.541,-.236,.211,-.586,-2.829,.057],
  [1.,.312,.201,1.333,-.134,.116,-.614,-2.899,-.159]
 ]
]
var rig
var owner
var last_frame=WAIT.duplicate()
var from=WAIT.duplicate()
var last_mode=""
# A planted march and a bounding sword run have different trajectories.
const MARCH_STRIDE=2.046
const PURSUIT_STRIDE=2.656
var step_span=MARCH_STRIDE
var running=false
var contact_end=.536
var heel=.256
var direction=1.
const TRACK=.236
var progress=.0
var swerve=.0
var last_x=.0
var toe=[Vector3.ZERO,Vector3.ZERO]
var gait=[false,false]
var entry_sole=[Transform3D.IDENTITY,Transform3D.IDENTITY]
var push_off=[Vector3.ZERO,Vector3.ZERO]
var foot_turn=[.0,.0]
var was_walking=false
var cloak_angle=.0
var veil=.33
var hand=[]
var upper=[]
var lower=[]
var thigh=[]
var leg=[]
var shoe=[]
var smoothed_yaw=.0
var ready_blend=1.
var guard_entry=1.
var trailing=.0
var finger=[Vector3.ZERO,Vector3.ZERO]
var visible_pose=[]
var first=true
var two_hands=.0


func setup(obj,nodes):
	owner=obj
	rig=nodes
	last_x=obj.position.x
	for i in 2:
		hand.append(rig["Grip"+str(i)])
		upper.append(rig["Arm"+str(i)])
		lower.append(rig["Vambrace"+str(i)])
		thigh.append(rig["Thigh"+str(i)])
		leg.append(rig["Greave"+str(i)])
		shoe.append(rig["Sabatons"+str(i)])

func blend(a,b,t):
	var q=[]
	for i in a.size():q.append(lerpf(a[i],b[i],clampf(t,.0,1.)))
	# Use the short way round when the recovery crosses the back azimuth.
	q[7]=lerp_angle(a[7],b[7],clampf(t,.0,1.))
	return q

func trace(mode,u):
	var path=TRACES[mode]
	var l=LOAD[mode]
	for j in path.size():
		var r=path[j]
		if u<=r[0]:
			var t=clampf((u-l[0])/(r[0]-l[0]),.0,1.)
			var a=path[j-2] if j>1 else LOAD[mode]
			var b=path[mini(path.size()-1,j+1)]
			var p=[]
			for k in 9:p.append(cubic_interpolate(l[k],r[k],a[k],b[k],t))
			return p
		l=r
	return path[-1].duplicate()

# A one-handed moulinet in a plane tilted away from the camera. Elevation and
# depth change together, and the outer edge tracks the grip continuously.
const RAISE=[.0,.112,-.071,1.037,.706,1.211,-.526,1.391,-.779]
const LATCH=[.0,.064,.185,1.201,.713,1.717,-.529,1.391,-1.570796]
const BURY=[.0,.438,.527,1.411,.731,.733,-.539,1.391,-1.570796]
func wheel_pose(e):
	if e.state=="wind":
		var f=e.cadence()
		var part=smoothstep(.245,.688,f)
		var catch_up=smoothstep(.696,.853,f)
		var reel=TAU*part
		var vertical=Vector3(-.126,.705,-.698).normalized()
		var lateral=Vector3(1.,.12,-.061).slide(vertical).normalized()
		var axis=lateral*sin(reel)-vertical*cos(reel)
		var r=RAISE.duplicate()
		r[1]+=.093*sin(f*PI)-.062*sin(reel)
		r[2]+=.143*sin(reel+.39)
		r[3]+=.323*sin(reel+.735)
		r[4]+=.047*cos(reel)
		r[5]+=.048*cos(reel)
		r[6]+=.108*sin(reel)
		r[7]=atan2(axis.z,axis.x)
		r[8]=asin(clampf(axis.y,-1.,1.))
		return blend(blend(from,r,smoothstep(.0,.215,f)),LATCH,catch_up)
	if e.state=="cleave":
		var f=e.attack_phase()
		var r=blend(LATCH,BURY,smoothstep(.035,.224,f))
		r[1]+=.048*sin(smoothstep(.201,.39,f)*PI)
		r[3]-=.079*sin(smoothstep(.22,.69,f)*PI)
		return r
	var f=clampf(e.timer/e.recovery,.0,1.)
	var raised=blend(from,LATCH,smoothstep(.056,.346,f))
	var pull=RAISE.duplicate()
	pull[7]=2.831
	pull[8]=-.409
	return blend(blend(raised,pull,smoothstep(.361,.721,f)),Stand,smoothstep(.672,1.,f))

func pose(t):
	var e=owner
	if e.state!=last_mode:
		guard_entry=ready_blend
		from=last_frame.duplicate()
		last_mode=e.state
	if e.mode==e.PLUNGE and e.state in ["wind","cleave","rest"]:return wheel_pose(e)
	if e.mode==e.THROW and e.state in ["wind","cleave"]:return e.dive.pose(e,self,from)
	var idle=WAIT.duplicate()
	if e.state=="sleep":return idle
	idle[1]+=.008*sin(t*2.49);idle[5]+=.027*cos(t*2.49);idle[8]+=.042*sin(t*2.12)
	if e.state=="arrive":return e.rite.arrival_pose(e,self)
	if e.state=="vow" and e.rite.final_pose>=.0:
		# Preserve the last combat sample. The grip sags before the shoulders,
		# then the breastplate folds over the planted forward knee.
		var end_at=e.rite.final_pose
		var recoil=[.0,.138,-.163,.687,.211,.308,-.606,-2.574,-.282]
		var surrender=[.0,.638,.439,1.114,.475,-.113,-.431,-2.858,-.752]
		var snap=blend(e.rite.final_from,recoil,smoothstep(.0,.109,end_at))
		var last=blend(snap,surrender,smoothstep(.106,.271,end_at))
		var sink=smoothstep(.157,.289,end_at)
		last[2]+=.139*smoothstep(.235,.394,end_at)
		last[3]-=.172*smoothstep(.244,.383,end_at)
		last[1]+=.032*sin(PI*sink)
		last[8]=lerpf(snap[8],surrender[8],smoothstep(.093,.186,end_at))
		return last
	if e.state=="vow" and e.rite.playing:return e.rite.oath_pose(self,from)
	if e.state=="wind":
		if e.mode in [0,1]:
			var f=e.cadence()
			var guard=backswing(clampf((f-.391)/.609,.0,1.),e.mode)
			# The blade stays behind the body on the approach. Draw it round the 
			# outside of the far shoulder before bringing the second hand in.
			var carry=blend(from,GUARD,smoothstep(.0,.376,f))
			var pull=sin(PI*smoothstep(.0,.389,f))
			carry[4]+=.07*pull
			carry[5]+=.187*pull
			carry[6]-=.357*pull
			carry[7]+=.589*pull
			carry[8]=lerpf(from[8],GUARD[8],smoothstep(.066,.414,f))
			return blend(carry,guard,smoothstep(.388,.457,f))
		var wind=LOAD[e.mode].duplicate()
		var f=e.cadence()
		var coil=sin(PI*smoothstep(.225,.967,f))
		var settle=smoothstep(.0,.498,f)
		var p=blend(from,wind,.814*settle+.186*smoothstep(.439,.961,f))
		p[1]+=.073*coil
		p[2]+=(.174 if e.mode==4 else -.156)*coil
		p[3]+=(.233 if e.mode!=3 else -.3)*coil
		p[4]-=.195*coil
		p[5]+=.076*coil
		p[7]+=(.366 if e.mode==2 else -.235)*coil
		return p
	if e.state=="cleave":
		var u=e.attack_phase()
		var sample=trace(e.mode,u)
		var brake=[.598,.837,.711,.885,.897][e.mode]
		var weight=sin(PI*smoothstep(brake-.076,1.,u))
		sample[1]+=[.055,.084,.024,.074,.048][e.mode]*weight
		sample[2]+=[.071,.055,-.043,.096,.093][e.mode]*weight
		if e.momentum>=0:return sample
		return blend(from,sample,smoothstep(.0,.051,e.timer))
	if e.state=="rest":
		var a=idle.duplicate()
		if e.mode in [0,e.THROW]:a[7]+=TAU*roundf((from[7]-a[7])/TAU)
		var halt=clampf(e.timer/e.recovery,.0,1.)
		var r=blend(from,a,smoothstep(.092,.951,halt))
		r[1]+=.052*sin(smoothstep(.0,.787,halt)*PI)
		var lag=sin(PI*smoothstep(.0,.855,halt))
		r[4]+=.066*lag;r[5]-=.095*lag
		r[8]-=.104*lag
		if e.timer>e.recovery*.97:r[7]=idle[7]
		return r
	if e.state=="break":
		var h=Break.duplicate()
		var slump=smoothstep(.124,.456,e.timer)
		h[1]+=.132*slump;h[2]+=.723*slump;h[3]+=.719*slump;h[4]+=.316*slump;h[5]+=.031*slump
		return blend(from,h,smoothstep(.0,.169,e.timer))
	if e.state=="vow":
		var ceremonial=blend(Still,Crouch,e.fold)
		ceremonial[8]+=e.ascend*.326
		return blend(from,ceremonial,smoothstep(.0,.359,e.timer))
	if e.state=="seek":
		var standing=idle.duplicate()
		for k in range(1,idle.size()):idle[k]+=MARCH_BASE[k]-WAIT[k]
		var stride=TAU*progress
		# Rise over the planted leg and settle into heel strike. Shoulders
		# lag the counter-rotating hips, with a smaller arc at the sword.
		idle[1]+=.046*cos(2.*stride-.36)-.005
		idle[2]+=.061+.009*cos(2.*stride)
		idle[3]-=.118*e.dir*cos(stride-.22)
		idle[4]+=.092*e.dir*cos(stride-.32)
		idle[5]+=.021*sin(2.*stride-.74)
		idle[7]+=.057*e.dir*sin(stride-.62)
		idle[8]+=.044*cos(2.*stride-.81)
		idle[6]+=.049*e.dir*sin(stride)
		if running:
			# Load into the support leg, extend into the short flight phase.
			# The breastplate counter-turns as the rear hand trails the sword.
			var compression=sin(2.*stride-.23)
			idle[1]=.006+.072*compression+.014*cos(4.*stride)
			idle[2]=.256+.019*compression
			idle[3]=.936-.176*e.dir*cos(stride-.413)
			idle[4]=.312+.153*e.dir*cos(stride-.583)
			idle[5]=.246+.051*sin(2.*stride-.396)
			idle[6]=-.588+.047*e.dir*sin(stride-.313)
			idle[7]=-2.826+.109*e.dir*sin(stride-.7)
			idle[8]=-.478+.066*sin(2.*stride-.69)
		idle=blend(idle,standing,ready_blend)
	return blend(from,idle,smoothstep(.0,.214,e.timer))

func link(node,a,b,length,radius=1.):
	var axis=(b-a).normalized()
	if axis.length_squared()<.5:return
	var u=axis.cross(Vector3.BACK)
	if u.length_squared()<.001:u=axis.cross(Vector3.RIGHT)
	u=u.normalized()
	node.transform=Transform3D(Basis(u*radius,axis*(a.distance_to(b)/length),u.cross(axis)*radius),a)

func hinge(a,b,bend,u,l):
	var d=maxf(.01,a.distance_to(b))
	var n=(b-a)/d
	var proj=bend-n.dot(bend)*n
	if proj.length_squared()<.001:proj=n.cross(Vector3.BACK)
	var x=(u*u-l*l+d*d)/(.0+2.*d)
	var y=sqrt(maxf(.00024,u*u-x*x))
	return a+n*x+proj.normalized()*y

# Keys are measured in world distance along this rush. During the support
# intervals the shoe anchor is constant, even if the target was clamped to a wall.
func rush_foot(e,front,u):
	var d=absf(e.target-e.origin)/e.STATURE
	var eta=e.charge_fraction(u)*d
	var a=.469 if front else -.469
	var b=e.charge_fraction(.203 if front else .568)*d+(.202 if front else .094)
	var c=d+(.711 if front else -.703)
	var drive=smoothstep(.0,.127,u) if front else smoothstep(.049,.509,u)
	var lift=smoothstep(.272,.917,u) if front else smoothstep(.613,.971,u)
	var foot=lerpf(lerpf(a,b,drive),c,lift)-eta
	var gain=clampf(d*.221,.48,1.)
	var arc=(sin(PI*drive)*(.212 if front else .627)+sin(PI*lift)*(.733 if front else .412))*gain
	var roll=sin(TAU*drive)*(.212 if front else .808)+sin(TAU*lift)*(.923 if front else .414)
	return Vector3(foot*e.dir,arc,roll)

func cut_foot(e,front,u):
	# Each step has its own push-off, travel and lock. Keep the rear foot
	# planted through the loading of the lead leg, then draw it underneath.
	var d=absf(e.target-e.origin)/e.STATURE
	var x=(e.position.x-e.origin)*e.dir/e.STATURE
	var start=(1.054 if front else -.828) if e.mode==0 else (.469 if front else -.469)
	if e.momentum>=0:start=e.boot_anchor[1 if front==(e.dir>.0) else 0]*e.dir
	var side=1. if front else -1.
	var plant=0.
	var support=.0
	support=smoothstep(.024,.43,u) if front else smoothstep(.137 if e.mode==0 else .206,.632 if e.mode==0 else .702,u)
	plant=lerpf(start,d+side*(.701 if front else .74),support)
	var sweep=sin(fposmod(support,1.)*PI)
	return Vector3((plant-x)*e.dir,sweep*(.21 if front else .316),sin(TAU*support)*(.296 if front else .513))

func step_pose(i,point,phase,amount,dx,base,dt,begin_walk):
	var e=owner
	var offset=0.
	var tip=.0
	var home=point
	dx/=e.STATURE
	if e.state=="seek" and amount>.01:
		var u=fposmod(phase+.5*i,1.)
		var last=shoe[i].position-Vector3.RIGHT*dx
		if u<contact_end:
			if not gait[i]:
				# Carry the previous support across the first stride. Subsequent
				# contacts include any overshoot of the phase at this frame rate.
				var plant=(heel-u)*step_span*e.dir
				if not first and begin_walk:
					plant=last.x
					home.z=last.z
				toe[i]=Vector3(e.position.x+plant*e.STATURE,0.,home.z)
				gait[i]=true
			home.x=(toe[i].x-e.position.x)/e.STATURE
			home.z=toe[i].z
		else:
			if gait[i] or begin_walk:
				push_off[i]=last if not first else home
				push_off[i].x+=e.dir*(u-contact_end)*step_span
			gait[i]=false
			# Move both endpoints into the current root frame. The swing
			# starts and ends with zero velocity relative to the paving.
			var t=(u-contact_end)/(1.-contact_end)
			var lift=push_off[i]-Vector3.RIGHT*e.dir*(u-contact_end)*step_span
			home.x=e.dir*(heel+1.-u)*step_span
			home=lift.lerp(home,smoothstep(.0,1.,t))
			var arc=sin(t*PI)
			if running:
				# Peel the rear heel first. The knee leads while the bent leg
				# passes the pelvis, then the lower leg swings out to meet the ground.
				var pull=arc*arc*(.195-.336*smoothstep(.421,.805,t))
				home.x-=e.dir*pull
				offset=arc*arc*(.289+.144*cos(t*PI))
				tip=arc*(.283+.621*cos(t*PI))
			else:
				offset=arc*arc*(.128+.029*cos(t*PI))
				tip=arc*(.12+.204*cos(t*PI))
	else:
		gait[i]=false
		var prev=shoe[i].position
		if not first:
			prev.x-=dx
			var delta=home.x-prev.x
			if e.mode==e.PLUNGE and e.state in ["wind","cleave"]:
				var set_foot=smoothstep(.0,.206,e.cadence()) if e.state=="wind" else 1.
				home=prev.lerp(Vector3((2.*i-1.)*(.896 if (2.*i-1.)*e.dir>0 else .487),.0,point.z),set_foot)
				offset=.044*sin(PI*set_foot)
			elif e.state=="cleave" and e.mode in [0,2,4]:
				var front=(i*2.-1.)*e.dir>.0
				var u=e.attack_phase()
				var mark=rush_foot(e,front,u) if e.mode==4 else cut_foot(e,front,u)
				home.x=mark.x
				offset=mark.y
				tip=mark.z
			elif e.state=="cleave":
				var u=e.attack_phase()
				var front=(i*2.-1.)*e.dir>.0
				var a=smoothstep(.0,.36,u) if front else smoothstep(.26,.85,u)
				var ww=a*(1.-a)*4.
				offset=ww*(.294 if front else .383)
				tip=ww*(.33 if front else .77)
				if absf(delta)<.615 and not front and u<.317:home.x=prev.x
				elif absf(delta)>.016:home.x=lerpf(prev.x,home.x,clampf(dt*18.,.0,1.))
			elif e.state=="wind":
				var lead=(i*2.-1.)*e.dir>.0
				var step=smoothstep(.0,.39,e.cadence()) if lead else smoothstep(.39,.79,e.cadence())
				var contact=entry_sole[i].origin
				var set_down=smoothstep(.0,.124,e.timer)
				var aim=(i*2.-1.)*.469
				if e.mode in [0,1]:
					# Plant from the last moving boot. Only then open up to the
					# overhead guard. This keeps off-frame feet from popping out.
					step=smoothstep(.532,.923,e.cadence()) if lead else smoothstep(.276,.687,e.cadence())
					aim=(i*2.-1.)*(1.054 if lead else .828)
				var load=smoothstep(.0,.289,e.cadence())
				if e.mode in [0,1]:
					var natural=(i*2.-1.)*(e.LEAD_REST if lead else e.TRAIL_REST)
					var settle=minf(.126,absf(natural-contact.x)*.32)*sin(PI*load)
					home.y=settle
					contact.x=lerpf(contact.x,natural,load)
				home.x=lerpf(contact.x,aim,step)
				home.z=lerpf(contact.z,point.z,maxf(load,step))
				home.y+=maxf(.0,contact.y)*(1.-maxf(set_down,step))
				offset=sin(PI*step)*(.134 if e.mode in [0,1] else .126)
				tip=sin(TAU*step)*(.17 if e.mode in [0,1] else .218)
			elif e.state=="rest" and e.mode!=e.PLUNGE:
				var lead=(i*2.-1.)*e.dir>.0
				var u=clampf(e.timer/maxf(e.recovery,.01),.0,1.)
				var step=smoothstep(.0,.511,u) if lead else smoothstep(.398,.929,u)
				var contact=entry_sole[i].origin
				var goal=Vector3((i*2.-1.)*(e.LEAD_REST if lead else e.TRAIL_REST),.0,e.LEAD_DEPTH if lead else e.TRAIL_DEPTH)
				var gap=goal.distance_to(contact)
				home=contact.lerp(goal,step)
				home.y*=1.-smoothstep(.0,.11,e.timer)
				offset=minf(.115,gap*.328)*sin(PI*step)
			elif e.state=="vow" and e.phase==1 and not e.rite.playing:
				# The root already carries the rise. Never feed a lifted boot back
				# into its next target, even during the camera's slow motion.
				var lead=(i*2.-1.)*e.dir>.0
				var spread=(.499 if lead else .414)+e.fold*(.111 if lead else .139)-.094*e.ascend
				var target=Vector3((i*2.-1.)*spread,.0,e.LEAD_DEPTH if lead else e.TRAIL_DEPTH)
				# Open into guard while airborne so the feet stay put on touchdown.
				var plant=(i*2.-1.)*(e.LEAD_REST if lead else e.TRAIL_REST)
				target.x=lerpf(target.x,plant,smoothstep(2.51,3.026,e.timer))
				home=entry_sole[i].origin.lerp(target,smoothstep(.0,.362,e.timer))
			else:home=prev.lerp(home,clampf(dt*15.,.0,1.))
	var swivel=.0
	if e.state=="arrive":
		var stride=e.rite.arrival_foot(e,(i*2.-1.)*e.dir>.0)
		home=stride[0];tip=stride[1]
	if e.rite.playing:
		var lead=(i*2.-1.)*e.dir>.0
		var step=smoothstep(.017,.156,e.rite.progress)
		home.x=lerpf(home.x,(i*2.-1.)*(e.LEAD_REST if lead else e.TRAIL_REST),step)
		home.z=e.LEAD_DEPTH if lead else e.TRAIL_DEPTH
		swivel=-e.dir*e.rite.pivot*(.703 if lead else .426)
	if e.state=="cleave" and e.mode==e.THROW:
		var route=e.dive
		var flight=route.foot(e,(i*2.-1.)*e.dir>.0,e.attack_phase())
		offset=.0
		home=flight[0];tip=flight[1];swivel=flight[2]
	var rising=maxf(.0,e.position.y-e.HEIGHT)
	if e.state=="vow" and e.phase==1 and not e.rite.playing:
		var lead=(i*2.-1.)*e.dir>.0
		var suspension=smoothstep(.0,.96,rising)*smoothstep(.0,.36,e.timer)
		offset+=suspension*(.076 if lead else .144)
		tip+=suspension*(.168 if lead else .443)
	elif rising>.0 and not (e.state=="cleave" and e.mode==e.THROW):
		offset+=minf(relax(rising),.43)*(.45 if (i*2.-1.)*e.dir>.0 else 1.)
		tip+=minf(.623,rising*.376)
	home.y+=offset+absf(tip)*.086
	# The shin folds earlier on the swing. Never slide a planted foot.
	if e.state=="cleave" and e.mode in [0,2,4] and offset>.0001:
		var rest_ankle=home+Vector3(e.dir*.018,.186,.0)
		var overreach=maxf(.0,(rest_ankle-base).length()-1.649)
		var free=smoothstep(.0,.063,offset)
		home+=(base-rest_ankle).normalized()*overreach*free
	shoe[i].transform=Transform3D(Basis(Vector3.UP,e.dir*lerpf(1.468,1.158,ready_blend)+(i*2.-1.)*lerpf(.158,.27,ready_blend)+swivel)*Basis(Vector3.RIGHT,tip).scaled_local(BOOT_SIZE),home)
	if not first and ((e.state=="wind" or e.state=="rest") and e.mode!=e.PLUNGE or e.state=="seek"):
		var x=smoothstep(.0,.104,e.timer)
		if x<1.:
			var boot=shoe[i].basis.orthonormalized()
			var source=entry_sole[i].basis.orthonormalized()
			shoe[i].basis=source.slerp(boot,x).scaled_local(BOOT_SIZE)
	return swivel

func ankle_at(i):
	return shoe[i].transform*Vector3(.0,.184,.0)

func solve_plate(i,base,swivel):
	var e=owner
	var ankle=ankle_at(i)
	var track=.083-(i*2.-1.)*e.dir*.196
	var pole=Vector3(e.dir,.048,track).rotated(Vector3.UP,swivel)
	# The earlier stance sets the knee line. The greave itself always ends
	# at the socket of the fitted boot, even through the first moving step.
	var guard_bend=Vector3(e.dir,.104,.453-(i*2.-1.)*e.dir*.367)
	var guide=shoe[i].position+Vector3(e.dir*.023,.16,.023)
	var knee=hinge(base,ankle.lerp(guide,ready_blend),pole.lerp(guard_bend,ready_blend),.872,.796)
	link(thigh[i],base,knee,.773,THIGH_RADIUS)
	link(leg[i],knee,ankle,.703,CALF_RADIUS)
	# Fit the raised kneecap along the shin's forward meridian, not the screen.
	var up=leg[i].basis.y.normalized()
	var ridge=Vector3(e.dir,0,track).rotated(Vector3.UP,swivel).slide(up)
	if ridge.length_squared()>.01:
		ridge=ridge.normalized()
		leg[i].basis=Basis(up.cross(ridge)*CALF_RADIUS,leg[i].basis.y,ridge*CALF_RADIUS)

	var upper_axis=(knee-base).normalized()
	# Align the moving tassets to the pelvis, projected against the femur,
	# so they never slide through the leg on lunges or side changes.
	var lateral=owner.pelvis.basis.x.slide(upper_axis)
	if lateral.length_squared()>.001:
		lateral=lateral.normalized()
		thigh[i].basis=Basis(lateral*THIGH_RADIUS,thigh[i].basis.y,lateral.cross(upper_axis)*THIGH_RADIUS)
	var axis=(upper_axis+up).normalized()
	var forward=Vector3(e.dir,.0,track).rotated(Vector3.UP,swivel)
	var front=forward.slide(axis).normalized()
	if front.length_squared()<.01:front=leg[i].basis.z.normalized()
	rig["Poleyn"+str(i)].transform=Transform3D(Basis(axis.cross(front),axis,front).scaled_local(KNEE_SIZE),knee)

func relax(r):return smoothstep(.0,1.4,r)*.44

func play(t,dt):
	var e=owner
	var dx=e.position.x-last_x
	if e.state=="seek" and absf(dx)>1.4:
		gait=[false,false]
		was_walking=false
		dx=.0
	var speed=absf(dx)/maxf(.001,dt)
	last_x=e.position.x
	var walking=e.state=="seek" and speed>.01
	var begin_walk=walking and (not was_walking or e.dir!=direction)
	if begin_walk:
		running=speed>2.97
		direction=e.dir
		step_span=PURSUIT_STRIDE if running else MARCH_STRIDE
		contact_end=.421 if running else .536
		heel=.201 if running else .256
	elif not walking:running=false
	if e.state!=last_mode or begin_walk:
		for i in 2:
			entry_sole[i]=shoe[i].transform
			entry_sole[i].origin.x-=dx/e.STATURE
	if begin_walk:
		var release=maxf(.5,contact_end)
		progress=release if e.dir>.0 else release-.5
		gait=[false,false]
	was_walking=walking
	if walking:progress=fposmod(progress+absf(dx)/(step_span*e.STATURE),1.)
	var p=pose(t)
	last_frame=p.duplicate()
	var dir=e.dir
	var surge=e.state=="cleave"
	var u=e.attack_phase() if surge else .0
	var q=sin(u*PI)
	var throwing=e.mode==e.THROW and surge
	var spin=e.dive.turn(u)*e.dir if throwing else .0
	var tuck=smoothstep(.0,.195,e.strike_power)*pow(1.-smoothstep(.0,.229,e.strike_age),2.)
	p[2]-=.131*tuck
	p[3]-=.193*tuck
	var yaw=p[3]*dir+spin
	var lean=-p[2]*dir
	var orbit=.0
	var counterturn=.0
	if surge and e.mode<5:
		var lead=[.452,.714,.417,.214,.808][e.mode]
		counterturn=clampf((lead-u)*7.,-1.,1.)*q*.351
		orbit=sin((u-lead)*PI*1.73)*q*.214
	var origin=Vector3((.053+p[2]*.221+.103*q)*dir,1.786-p[1]*1.119,-.033+orbit)
	if surge and e.mode==0:
		origin.y-=.158*sin(PI*smoothstep(.052,.449,u))
	var heavy=e.mode==0
	var load=e.cadence() if e.state=="wind" else .0
	var rest=smoothstep(.054,e.recovery*.926,e.timer) if e.state=="rest" else .0
	var support=.0
	if heavy:
		if e.state=="wind":support=smoothstep(.057,.346,load)
		elif surge:support=1.
		elif e.state=="rest":support=1.-smoothstep(.0,.471,rest)
	if e.state=="vow" and e.rite.playing:support=smoothstep(.155,.261,e.rite.progress)*(1.-smoothstep(.723,.834,e.rite.progress))
	two_hands=move_toward(two_hands,support,dt*12.76)
	var ready=.0
	if e.state=="rest":ready=smoothstep(.046,e.recovery*.93,e.timer)
	elif e.state=="seek":
		var settled=1.-smoothstep(.0,.68,speed)
		ready=settled if first else move_toward(ready_blend,settled,dt*6.25)
	elif e.state=="sleep":ready=1.
	elif e.state=="arrive":ready=smoothstep(1.768,2.491,e.timer)
	elif e.state=="vow" and e.rite.playing:ready=smoothstep(.831,.982,e.rite.progress)
	elif e.state=="wind":ready=guard_entry*(1.-smoothstep(.0,.189,e.cadence()))
	ready_blend=ready
	origin.x-=dir*.067*ready
	origin.z+=.023*ready
	var plunge=e.mode==e.PLUNGE
	var planted=.0
	if plunge:
		if e.state=="wind":planted=smoothstep(.696,.853,e.cadence())
		elif surge:planted=1.
		elif e.state=="rest":planted=1.-smoothstep(.35,.614,e.timer/e.recovery)
		origin.x+=dir*planted*(.266-.073*q)
	if first:smoothed_yaw=dir
	smoothed_yaw=move_toward(smoothed_yaw,dir,dt*13.)
	if e.state=="seek" and absf(smoothed_yaw-dir)>.003:yaw=p[3]*smoothed_yaw
	# The support feet determine the maximum pelvis height during a long
	# stride. Lower the mass as it passes over the ankle, without moving a
	# planted sole or stretching the hip to meet it.
	if e.state=="arrive":
		var limit=2.
		for i in 2:
			var side=i*2.-1.
			var path=e.rite.arrival_foot(e,side*dir>.0)
			var heel=path[0]+Vector3(.0,.188+absf(path[1])*.086,.0)
			var hip=origin+Vector3(.179*side,-.026,.0).rotated(Vector3.UP,yaw*.71)
			var across=Vector2(heel.x-hip.x,heel.z-hip.z).length_squared()
			limit=minf(limit,heel.y+.026+sqrt(maxf(.129,1.648*1.648-across)))
		var delta=origin.y-limit
		origin.y-=(delta+sqrt(delta*delta+.0016))*.5
	var hip_yaw=(yaw-spin)*lerpf(.71,.61,ready)+counterturn*dir+spin
	if walking:
		var shift=(1.-ready)*smoothstep(.0,.146,e.timer)
		origin.z+=.056*dir*sin(TAU*progress-.19)*shift
		hip_yaw=lerpf(hip_yaw,(1.391 if running else 1.315)*dir+.239*cos(TAU*progress),shift)
	e.pelvis.transform=Transform3D(Basis(Vector3.UP,hip_yaw)*Basis(Vector3.RIGHT,.031+q*.137).scaled_local(Vector3(.933,.94,.937)),origin)
	# Compute both foot goals before moving the upper body. If a planted
	# boot would pull a link straight, yield at the pelvis, preserving reach.
	var hip_drop=.0
	for i in 2:
		var s=i*2.-1.
		var joint=e.pelvis.transform*Vector3(.189*s,-.027,.0)
		var opening=.36+.143*e.cadence() if e.state=="wind" else (.436+.236*q if surge else .369)
		if e.state=="seek":opening=.0
		var foot=Vector3(s*opening,.0,-s*dir*(TRACK if walking else .174))
		var forward=s*dir>.0
		foot=foot.lerp(Vector3(s*(e.LEAD_REST if forward else e.TRAIL_REST),.0,e.LEAD_DEPTH if forward else e.TRAIL_DEPTH),ready)
		foot_turn[i]=step_pose(i,foot,progress,speed,dx,joint,dt,begin_walk)
		if e.state=="arrive" or (plunge and e.state in ["wind","cleave"]):continue
		var delta=joint-ankle_at(i)
		var target_height=sqrt(maxf(.018,1.651*1.651-delta.x*delta.x-delta.z*delta.z))
		var diff=delta.y-target_height
		var need=.5*(diff+sqrt(diff*diff+.0015))
		hip_drop=maxf(hip_drop,need)
	origin.y-=minf(hip_drop,.202)*(1.-ready)
	e.pelvis.position=origin
	for i in 2:
		solve_plate(i,e.pelvis.transform*Vector3(.189*(i*2.-1.),-.027,.0),foot_turn[i])
	e.body.transform=Transform3D(Basis(Vector3.BACK,lean)*Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,(.062-.051*ready)+.073*q).scaled_local(TORSO_SIZE),origin)
	var head_turn=clampf(lerpf(smoothed_yaw*.974,yaw-spin,.242),-1.404,1.404)+spin
	# Lift clear of the gorget in guard and follow the chest in turns.
	var head_origin=e.body.transform*Vector3(.0,1.202+.022*ready,.009+.060*ready)
	var guard_head=maxf(two_hands,ready)*(1.-q)
	head_turn=lerpf(head_turn,1.081*smoothed_yaw,guard_head*.89*(1.-ready))
	var nod=.0
	if e.state=="arrive":
		var lift=smoothstep(1.478,2.136,e.timer)
		var bow=smoothstep(2.079,2.952,e.timer)*(1.-smoothstep(3.014,3.196,e.timer))
		var stare=smoothstep(2.955,3.208,e.timer)*(1.-smoothstep(3.921,4.878,e.timer))
		head_turn=dir*(lerpf(1.418,.901,lift)+.176*bow+.297*stare)
		nod=.247*(1.-lift)+.045*sin(e.timer*11.)*(1.-lift)-.031*sin(PI*lift)+.176*bow-.092*stare
		nod+=.063*sin(PI*smoothstep(3.157,3.549,e.timer))
	if e.rite.final_pose>=.0:
		nod+=.258*smoothstep(.185,.322,e.rite.final_pose)
	e.mask.transform=Transform3D(Basis(Vector3.BACK,lean*lerpf(.524,.36,ready)+nod*-dir)*Basis(Vector3.UP,head_turn)*Basis(Vector3.RIGHT,.128-.133*ready+.055*guard_head*(1.-ready)+p[1]*.177-.164*e.ascend-.213*tuck).scaled_local(HELM_SIZE),head_origin)
	var wave=sin(2.497*t)
	trailing=lerpf(trailing,clampf(speed*.081,.0,.752)+.418*q,1.-exp(-dt*7.72))
	# Settle the crest back just enough to retain standing height.
	rig.Plume.rotation=Vector3(.094*wave+.41*trailing+.131*p[2]-.21*p[1]+.136*ready,.177*wave+.296*sin(q*4.1)*dir,.11*wave*dir)

	var pressure=.0
	if e.state=="arrive":
		pressure=smoothstep(3.106,3.556,e.timer)*(1.-smoothstep(3.641,4.683,e.timer))
		rig.Plume.rotation.x+=.294*pressure
		rig.Plume.rotation.y-=.389*pressure*dir
	var mantle=rig.Cloak
	mantle.position=e.body.transform*Vector3(.0,.873,-.139)
	var flight=clampf(trailing*.657+q*.227+(.157 if running else .0),.0,1.)
	var rel=clampf(.068+flight+.052*wave+p[1]*.285,.031,1.213)
	# The chest leads. A single connected hem lags the turn and lifts on the downswing.
	var ygoal=lerp_angle(smoothed_yaw*.727,yaw,.251)
	ygoal=lerp_angle(ygoal,lerp_angle(smoothed_yaw*1.025,yaw,.416),ready)
	rel=lerpf(rel,clampf(.470+flight+.046*wave+p[1]*.277,.298,1.047),ready)
	if throwing:
		ygoal=spin+dir*1.161
		rel=maxf(rel,.158+.843*sin(PI*minf(1.,u/e.dive.LAND))+.691*sin(PI*smoothstep(.601,.996,u)))
	if e.rite.playing:
		ygoal=lerp_angle(ygoal,yaw+.738*dir,e.rite.pivot)
		rel+=.586*e.rite.flare+.601*e.rite.pivot
	if e.state=="arrive":
		ygoal-=.414*pressure*dir
		rel+=.43*pressure
	if first:cloak_angle=ygoal
	var gust=two_hands*smoothstep(.614,.974,load)
	veil=lerpf(veil,rel+.819*gust,1.-exp(-(7.612+4.71*gust)*dt))
	cloak_angle=lerp_angle(cloak_angle,ygoal,1.-exp(-dt*8.897))
	var height_lock=clampf((mantle.position.y-.107)/(2.457*cos(veil)-.411*sin(veil)),.735,1.)
	mantle.basis=Basis(Vector3.UP,cloak_angle)*Basis(Vector3.RIGHT,veil)*Basis(Vector3.BACK,.064*dir*wave).scaled_local(Vector3(1.135,height_lock,1.116))
	var grip=origin+Vector3(dir*p[4],p[5]-.093+.075*p[1],p[6]*.904)
	var az=p[7];var beta=p[8]
	if e.state=="seek" and absf(smoothed_yaw-dir)>.001:
		grip.x*=dir*smoothed_yaw
		az=lerpf(-PI*.5,az,smoothed_yaw*dir)
	var shaft=Vector3(dir*cos(az)*cos(beta),sin(beta),sin(az)*cos(beta)).normalized()
	var edge=Vector3(-dir*sin(beta)*cos(az),cos(beta),-sin(beta)*sin(az)).normalized()
	var twist=.12*sin(t*1.86)+.32*q+.328*(1.-q)
	edge=edge.rotated(shaft,twist)
	var socket=lerpf(.351,.3305,ready)
	var left=e.body.transform*Vector3(-socket,.763,0.)
	var right=e.body.transform*Vector3(socket,.763,0.)
	var shoulder_follow=two_hands*(1.-smoothstep(.035,.46,u))
	if e.state=="rest":shoulder_follow=.0
	# The near scapula slides forward as the palm comes under the pommel.
	var reach=Vector3(dir*.119,.006,-.064)*shoulder_follow
	if dir<0.:right+=reach
	else:left+=reach
	var balance=dir
	if e.state=="seek" or e.state=="rest":balance=smoothed_yaw
	var weights=[.0,.0]
	# Maintain a single grip. The hand nearer the viewer balances the blade.
	for i in 2:
		weights[i]=smoothstep(-.534,.312,(2.*i-1.)*balance)
	var sink=smoothstep(.028,.216,u) if surge else 1.-smoothstep(.056,.346,e.timer/e.recovery) if e.state=="rest" else .0
	var main_offset=.158+planted*(.31-.322*sink)-.409*ready*(1.-two_hands)
	# Clamp the primary hand first. The lower hand closes onto the same shaft.
	var heel_offset=-.154
	for j in 2:
		for i in 2:
			var shoulder=left if i==0 else right
			var at=lerpf(heel_offset,main_offset,weights[i])
			var delta=grip+shaft*at-shoulder
			var influence=lerpf(two_hands,1.,weights[i])
			if delta.length()>1.017:grip-=delta.normalized()*(delta.length()-1.017)*influence
	# Raise only the pitch below the floor limit, preserving the hilt.
	var floor_limit=.082-minf(.0,.102*shaft.z)
	var digging=e.mode==e.PLUNGE and (surge or (e.state=="rest" and e.timer<.42))
	if planted>.0:
		# Catch the blade a little beyond the boot. Keep the embedded tip on
		# the same patch of stone until it is pulled out, even at 30 fps.
		var tilt=atan2(.126,.705)*planted*(1.-sink)*dir
		shaft=shaft.rotated(Vector3.BACK,tilt)
		edge=edge.rotated(Vector3.BACK,tilt)
		var pin=Vector3(dir*e.PIN_X-shaft.x*3.29,lerpf(3.504,2.23,sink),-.465)
		grip=grip.lerp(pin,planted)
	if not digging and (e.state!="vow" or e.rite.playing or e.rite.final_pose>=.0) and (grip.y+shaft.y*3.29)<floor_limit:
		var a=shaft.cross(edge).normalized()
		var floor_angle=asin(clampf((floor_limit-grip.y)/3.29,-.999,.999))
		var heading=Vector3(shaft.x,.0,shaft.z).normalized()
		shaft=heading*cos(floor_angle)+Vector3.UP*sin(floor_angle)
		edge=a.cross(shaft).normalized()
	e.paddle.transform=Transform3D(Basis(edge,shaft,edge.cross(shaft)),grip)
	var hand_basis=e.paddle.basis
	if throwing:
		e.dive.pin_blade(e,u,dt)
		if u>e.dive.LAND:
			var catch_blade=smoothstep(e.dive.LAND,e.dive.CATCH,u)
			grip=grip.lerp(e.paddle.position,catch_blade)
			shaft=shaft.slerp(e.paddle.basis.y.normalized(),catch_blade)
			hand_basis=hand_basis.slerp(e.paddle.basis.orthonormalized(),catch_blade)
	elif e.dive.detached:e.dive.interrupted(e,dt)
	for i in 2:
		var s=i*2.-1.
		var humerus=left if i==0 else right
		var arm_swing=-dir*.285*cos(progress*TAU-.35) if walking else .0
		if running:arm_swing=-dir*.497*cos(progress*TAU-.386)
		var near_arm=Vector3(dir*(.215+arm_swing-.461*q),-.843+.22*q,.186+.146*q)
		if running:near_arm.y+=.197+.145*arm_swing
		near_arm=near_arm.lerp(Vector3(-dir*.036,-.969,.214),ready)
		near_arm.y+=sin(t*2.33)*.014
		if e.state in ["wind","cleave","rest"] and e.mode!=e.PLUNGE:
			var weight=smoothstep(.0,.742,e.cadence()) if e.state=="wind" else 1.-smoothstep(.0,.697,e.timer/e.recovery) if e.state=="rest" else 1.
			var travel=1. if e.state=="rest" else u
			var counter=Vector3(-dir*.696,-.423,.273)
			if e.mode==4:
				var armbeat=sin(TAU*(travel-.251))
				var brace=smoothstep(.59,.842,travel)*(1.-smoothstep(.922,1.,travel))
				counter=Vector3(dir*(.258+.308*armbeat+.257*brace),-.426+.253*brace+.174*armbeat,.178+.081*armbeat)
				counter=counter.lerp(Vector3(.456*dir,-.552,.234),smoothstep(.898,1.,travel))
			elif e.mode==0:
				counter=Vector3(dir*(.421-1.173*smoothstep(.183,.671,travel)),-.388+.218*sin(PI*travel),.251)
			elif e.mode==2:
				counter.y=-.139-.535*smoothstep(.22,.79,travel)
			near_arm=near_arm.lerp(counter,weight)
		if e.mode==e.PLUNGE and e.state in ["wind","cleave","rest"]:
			var weight=smoothstep(.0,.341,e.cadence()) if e.state=="wind" else 1.-smoothstep(.0,.754,e.timer/e.recovery) if e.state=="rest" else 1.
			near_arm=near_arm.lerp(Vector3(-.962*dir,-.121+.159*sin(q*PI),.245),weight)
		if throwing:
			var arc=sin(PI*minf(1.,u/.562))
			var open=Vector3(-dir*(.521+.273*arc),-.366+.307*arc,.287)
			var swing=Vector3(-dir*.718,-.294,.315).rotated(Vector3.UP,spin)
			near_arm=open.lerp(swing,smoothstep(.466,.767,u))
		if e.state=="arrive":
			var walk=1.-smoothstep(1.453,1.833,e.timer)
			near_arm+=Vector3(dir*.297*sin(TAU*(e.timer-.482)/1.169),.081,.021)*walk
			var fist=smoothstep(2.387,3.046,e.timer)*(1.-smoothstep(3.069,3.384,e.timer))
			near_arm+=Vector3(.12*dir,.112,-.092)*fist+Vector3(-.195*dir,.047,.123)*pressure
		var grip_weight=lerpf(two_hands,1.,weights[i])
		var grasp=(humerus+near_arm).lerp(grip+shaft*lerpf(heel_offset,main_offset,weights[i]),grip_weight)
		var out=e.body.basis*Vector3(s*.78,-.94,-.76)
		out=out.lerp(Vector3(dir*.09,-1.291,.456),two_hands*(1.-weights[i]))
		var elbow=hinge(humerus,grasp,out,.536,.491)
		link(upper[i],humerus,elbow,.53,ARM_RADIUS)
		# A floating pauldron rides the shoulder. It follows the humerus only 
		# part way, so the bright rim does not turn vertical on a high block.
		var upper_axis=upper[i].basis.y.normalized()
		var cloak_side=e.body.basis.x.normalized()*(2.*i-1.)
		var dome_axis=(Vector3.DOWN*.897+upper_axis*.257+cloak_side*.629).normalized()
		var cap_tangent=dome_axis.cross(e.body.basis.z.normalized())
		if cap_tangent.length_squared()<.0001:cap_tangent=dome_axis.cross(Vector3.RIGHT)
		cap_tangent=cap_tangent.normalized()
		var dome=Basis(cap_tangent,dome_axis,cap_tangent.cross(dome_axis))
		rig["Shoulder"+str(i)].transform=Transform3D(dome.scaled_local(SHOULDER_SIZE),humerus+cloak_side*SHOULDER_OUT+Vector3.UP*.015)
		link(lower[i],elbow,grasp,.468,WRIST_RADIUS)
		var idle_glove=Basis(Vector3.UP,dir*.941)*Basis(Vector3.RIGHT,.53)
		hand[i].transform=Transform3D(idle_glove.slerp(hand_basis,grip_weight).scaled_local(HAND_SIZE),grasp)
	first=false
	visible_pose=p
