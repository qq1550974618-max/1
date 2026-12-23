extends RefCounted
const K=preload("res://scripts/phrase.gd")
const DEG=PI/180.
const U_TIME=1.32
var staged=preload("res://scripts/staged.gd").new()
var stage_b=false
var u_swap=.0
var u_join=false
var alert=.0
var landing_age=7.
var gather_knees=.0
var jump_stage=0
var leap_time=7.
var spin=.0
var offering=.0
var mending=false
var mend_weight=.0
var mend_phase=.0
var last_offer=.0
var combat=.0
var limbs=[]
var hand_position=Vector3.ZERO
var joint_turn=0.
var gesture=""
var pose_elapsed=0.
var heel_window=.0
var blend=[]
var transition=.0
var blend_window=.072
var source_gesture=""
# Follow the upper spine in its travel frame. Keep the small nod relative to it.
var neck_follow=0.
var neck_sway=0.
var ground_continuity=false
func reset():
	mending=false;mend_weight=.0;mend_phase=.0
	ground_continuity=false
	neck_follow=.0;neck_sway=.0
	staged.displaced=0
	stage_b=false;u_swap=.0;u_join=false;combat=.0;alert=.0;offering=.0;jump_stage=0;leap_time=7.;landing_age=7.;gather_knees=.0
	gesture="";limbs.clear();blend.clear();transition=.0;spin=.0;pose_elapsed=.0
func takeoff(which):
	jump_stage=which
	landing_age=7.
	leap_time=.0
func gate(t,a,b,c,d):return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))
func yaw(a):return Basis(Vector3.UP,a)
func tilt(x):return Basis(Vector3.RIGHT,x)
func roll(x):return Basis(Vector3.BACK,x)
func line(a,b):return Vector3(sin(a*DEG)*cos(b*DEG),-cos(a*DEG)*cos(b*DEG),sin(b*DEG))
func local(v,f):return Vector3(-v.z*f,v.y,v.x)
func polar(c,i,f):
	return local(line(c[i],c[i+1]),f)
func axes(up,forward):
	var v=up.normalized()
	var x=v.cross(forward).normalized()
	if x.length_squared()<.0001:x=v.cross(Vector3.RIGHT).normalized()
	return Basis(x,v,x.cross(v).normalized())
func blend_basis(a,b,t):
	return a.orthonormalized().slerp(b.orthonormalized(),t).orthonormalized()
func turn_link(source,target,budget):
	var angle=source.get_rotation_quaternion().angle_to(target.get_rotation_quaternion())
	if angle<=budget:return target
	return blend_basis(source,target,budget/angle)
func arm_lines(i,a,r):
	var c=cos(a-.28);var b=cos(a-.56);var w=cos(a-.97)
	var f=cos(a-.11);var v=cos(a-.52);var l=cos(a-1.04)
	var e=sin(2.*a-.27);var z=sin(2.*a-1.15)
	var walk=[-10.-17.*c,12.+1.8*b,10.-23.*b+1.8*e,6.7-3.*c,-3.-16.*w+3.*z,3.+2.*w] if not i else [-4.+12.*f,-10.8-3.*f,31.+14.*v+1.8*e,-3.+3.*b,17.+15.*l+4.*z,-5.+2.*l]
	var run=[-61.-13.*c+1.8*e,16.+3.*b,-31.-18.*b-2.*e,6.+3.*w,-52.-19.*w+7.*z,6.-3.*l] if not i else [16.+11.*f-3.*e,-12.-2.*f,78.+12.*v+5.*e,1.5+3.6*b,99.+13.*l+10.*z,2.+3.*w]
	for j in 6:walk[j]=lerpf(walk[j],run[j],r)
	return walk
func save_pose(g):
	var out=[g.stem.transform,g.torso.transform,g.nape.transform]
	for i in 2:
		for node in g.arms[i]:out.append(node.transform)
	for i in 2:out.append(g.legs[i][3].transform)
	return out
func shift_pose(g,fraction):
	if blend.size()!=11:return
	var n=0
	for item in [g.stem,g.torso,g.nape]+g.arms[0]+g.arms[1]:
		item.transform=item.transform.interpolate_with(blend[n],fraction)
		n+=1
	for i in 2:
		if g.planted[i]:continue
		var s=1 if i else -1
		var shoe=g.legs[i][3].transform.interpolate_with(blend[9+i],fraction)
		var r=shoe.basis.orthonormalized().get_euler()
		g.place_leg(i,s,Vector3(s*33.,0,0),shoe.origin,r.x,r.y)
func hold(g,dt,act):
	if transition>.0:
		transition=maxf(.0,transition-dt)
		shift_pose(g,smoothstep(.0,blend_window,transition))
	limbs=save_pose(g)
func phrase(g,dt,act,u,f,run,airborne,st,r,land):
	if act!=gesture or (act=="vault" and stage_b!=staged.u_link):
		staged.u_link=stage_b
		source_gesture=gesture
		if not g.preview and not limbs.is_empty() and (gesture in ["cut","rise","spin","vault","riposte","leap","turn"] or act in ["cut","rise","spin","vault","riposte","leap","turn"]):
			blend_window=.043 if act in ["cut","rise","spin","riposte"] else .072
			if act=="vault" and stage_b and u_join:blend_window=.102
			blend=limbs;transition=blend_window
		gesture=act;pose_elapsed=.0
	pose_elapsed+=dt
	spin=.0;heel_window=.0
	last_offer=offering;offering=.0
	if staged.own(act):
		staged.apply(self,g,dt,act,g.acting_phase,f,airborne)
		return
	var thrust=act=="riposte"
	var basic=act in ["cut","rise","spin"]
	var vault=act=="vault"
	var jumping=act in ["leap","turn"]
	if act!="" and not basic and not vault and not jumping and not thrust:
		hold(g,dt,act)
		return
	var idle=act=="" and not airborne
	var prayer=smoothstep(.0,1.,mend_weight) if idle else .0
	var draw_in=sin(mend_phase*3.12-.66)
	if not idle and not jumping and not vault and not basic and not thrust:
		hold(g,dt,act)
		return
	
	
	var time=g.idle_age
	var is_turn=act=="turn"
	var b=stage_b and vault
	var h=TAU*time/4.8
	var breath=.78*sin(h)+.22*sin(2.*h-.58)
	var sw=sin(h-.725)
	var drift0=sin(h-1.15)
	var wink=gate(fmod(time,4.8),.46,1.73,2.42,3.96)
	if not g.preview:alert=move_toward(alert,combat,dt*3.6)
	var focus=clampf(alert+.72*g.stand,0.,1.)
	if idle:
		offering=gate(fmod(time if g.preview else g.relaxed_age,12.),2.36,3.4,4.43,5.65)*(1.-run)*(1.-alert)
		offering*=1.-prayer
		focus=maxf(focus,offering)
	else:focus=1.
	var guard=lerpf(65.,70.5,focus)+.77*sw
	var chest=lerpf(50.,56.5,focus)+1.6*breath+(1.35+1.25*focus)*wink
	var head=lerpf(59.,68.,focus)+.75*sin(h+.22)-3.6*wink-18.*offering
	var lean=.1+1.31*focus+.4*breath+.73*wink
	var bank=-.45+.665*focus+.43*sw
	var nod=-.5-.72*focus-.84*sw-6.1*wink+10.*offering
	var hip=Vector3(.028+.009*sw+.013*wink,.864+.004*breath,.013+.004*breath)
	var arms=[Vector3(-.027-.022*sw,-.511+.007*drift0,.262+.014*wink).lerp(Vector3(-.134-.048*wink+.016*sw,-.479+.013*drift0,.278+.013*wink),focus),Vector3(.152+.098*wink+.017*drift0,-.474+.009*breath+.051*wink,-.264+.043*wink).lerp(Vector3(.34+.075*wink,-.181+.115*wink+.012*drift0,-.194+.031*wink),focus)]
	arms[1]=arms[1].lerp(Vector3(.378,-.032+.012*sw,-.302),offering)
	# Attacks start with the existing braced support points. Grounded idle has its own anchors.
	var feet=[Vector3(-.16,.0,.073),Vector3(.194,.0,-.073)]
	var headings=[55.,85.]
	var shoe_pitch=[.0,.0]
	var frames=[]
	var turn=.0
	
	var driven=idle and run>.001
	var rest=(1.-smoothstep(.03,.98,run)) if idle else .0
	# Guard changes the gesture while preserving the planted stance.
	if idle:
		feet[0]=Vector3(-.103,.0,.067)
		feet[1]=Vector3(.091,.0,-.067)
		headings[0]=57.
		headings[1]=80.
		hip=Vector3(-.043+.012*focus+.005*sw,.9168+.0011*breath,.011+.003*drift0)

	var t=leap_time
	if thrust:
		# Coil, step, then turn the palm outward at contact. The rear arm balances the lunge.
		var coil=gate(u,.0,.069,.077,.241)
		var drive=gate(u,.068,.285,.442,.952)
		var flick=gate(u,.108,.217,.39,.767)
		var stride=gate(u,.032,.318,.497,1.)
		var lip=gate(u,.062,.207,.219,.414)
		var sweep=gate(u,.221,.44,.53,.902)
		guard=68.-12.*coil+18.*stride
		chest=56.-18.*coil+39.*drive-8.*sweep
		head=66.-7.*coil+13.*drive
		lean=2.+6.*coil+13.*drive-4.*sweep
		bank=-1.-4.7*coil+5.*drive
		nod=-1.-2.1*drive+3.6*coil
		hip=Vector3(-.01-.05*coil+.081*stride,.895-.061*coil-.081*stride+.022*lip,.01+.016*drive)
		arms[0]=Vector3(.129,-.293,.288).lerp(Vector3(.143,.015,.062),coil)
		arms[0]=arms[0].lerp(Vector3(.503,.193-.051*sweep,.151+.054*sweep),flick)
		arms[1]=Vector3(.261,-.253,-.223).lerp(Vector3(-.363,-.143,-.326),drive)
		feet[0]=Vector3(-.123-.243*stride,.041*lip,.09+.028*drive)
		feet[1]=Vector3(.13+.232*stride,.127*lip,-.078)
		headings=[54.+23.*drive,82.+6.*stride]
		shoe_pitch=[-24.*stride,8.*lip]
		if airborne:
			feet[0]+=Vector3(-.05,.163,.0)
			feet[1]+=Vector3(-.109,.103,.0)
			shoe_pitch=[-39.,-13.]
	elif basic or vault:
		var j=["cut","rise","spin"].find(act)
		var travel_time=u*U_TIME
		t=travel_time if vault else g.ease_frames(u,K.J_CLOCK[j])[0]
		if b:t=K.turn_pose(travel_time)
		var core=g.ease_frames(t,(K.BODY_B if b else K.BODY_A) if vault else K.CORE_J)
		var hand=g.ease_frames(t,(K.PALMS_B if b else K.PALMS_A) if vault else K.HAND_J)
		guard=90.+core[0];chest=90.+core[1];head=90.+core[2]
		lean=core[3];bank=core[7];nod=core[8]
		hip=Vector3(core[5],.869-core[4],core[6])
		for i in 2:arms[i]=Vector3(hand[3*i],hand[3*i+1],hand[3*i+2])
		if vault:
			# Ground locks use world progress, independently of the slower turn.
			var course=g.ease_frames(travel_time,K.WAY_B if b else K.WAY_A)[0]
			var lift=g.ease_frames(t,K.FEET_B if b else K.FEET_A)
			turn=gate(t,.118,.207,.637,.821) if b else gate(t,.101,.213,.589,.818)
			for i in 2:
				var q=i*4
				feet[i]=Vector3(lift[q],lift[q+1],hip.z+lift[q+2])
				headings[i]=lerpf((95. if i else 75.)+(360. if b and t>.5 else .0),guard+(9. if i else -6.),turn)
				shoe_pitch[i]=lift[q+3]
			if b:
				heel_window=gate(travel_time,.319,.364,.452,.489)
				feet[1]=feet[1].lerp(Vector3((K.PIVOT_OFF-course)*K.RETURN_REACH,0,.216),heel_window)
				shoe_pitch[1]*=1.-heel_window
			var settle=smoothstep(.732,.749,t) if b else smoothstep(.661,.685,t)
			feet[1]=feet[1].lerp(Vector3(4.447-course,0.,-.098),settle)
			headings[1]=lerpf(headings[1],455. if b else 95.,settle)
			# With a queued return, swivel around the planted shoe as the
			# shoulders catch up. The returning leg is already off the floor.
			if not b and absf(u_swap)>.0:
				var w=absf(u_swap)*smoothstep(.56,.681,t)
				var rev=u_swap>.0
				hip=hip.lerp(Vector3(.069,.741,.046),w)
				guard=lerpf(guard,9. if rev else 64.,w)
				chest=lerpf(chest,-13. if rev else 41.,w)
				head=lerpf(head,-43. if rev else 66.,w)
				bank=lerpf(bank,4.,w)
				lean=lerpf(lean,-6. if rev else 13.,w)
				nod=lerpf(nod,-3.,w)
				arms[0]=arms[0].lerp(Vector3(.254,.158,.352),w)
				arms[1]=arms[1].lerp(Vector3(.131,-.193,-.338),w)
				feet[0]=feet[0].lerp(Vector3(-.278,.106,.138),w)
				headings[0]=lerpf(headings[0],-32. if rev else 61.,w)
				headings[1]=lerpf(headings[1],41. if rev else 78.,w)
				shoe_pitch[0]=lerpf(shoe_pitch[0],-24.,w)
			g.float_height=maxf(0.,hip.y-.87)
			spin=turn*(1.21 if b else .67)
		else:
			var step=gate(t,.143,.26,.442,.592)
			var fly=gate(t,1.012,1.168,1.377,1.53)
			var open=gate(t,1.141,1.249,1.397,1.474)
			var pivot=g.ease_frames(t,K.PIR)[0]
			var leg=yaw((guard-90.)*DEG)*Vector3(-.268-.238*open,0.,.212)
			feet[0]=Vector3(-.148-.117*gate(t,1.308,1.518,1.555,1.773),0.,.098).lerp(leg+Vector3(hip.x,0.,hip.z),fly)
			feet[0].y=g.ease_frames(t,K.BEND)[0]+.013*step+.038*gate(t,1.57,1.666,1.68,1.773)
			feet[1]=Vector3(.157,0.,-.098)+Vector3(.16,0.,0.).rotated(Vector3.UP,5.*DEG)-Vector3(.16,0.,0.).rotated(Vector3.UP,(pivot+5.)*DEG)
			headings=[lerpf(75.+18.*step+(360. if t>1.25 else .0),guard-12.,fly),95.+pivot]
			shoe_pitch=[-51.*fly-15.*step-13.*gate(t,1.568,1.66,1.68,1.77),-28.*gate(t,1.019,1.16,1.334,1.418)]
			if airborne:
				feet[0].y+=.20;feet[0].x-=.09
				feet[1].y+=.074;shoe_pitch[1]-=16.
			spin=fly
			g.float_height=0.
	elif jumping:
		var keys=K.TWIRL if is_turn else K.LEAP
		t+=.402 if is_turn else .0
		var row=g.ease_frames(t,keys)
		hip=Vector3(row[1],row[0]+.039,row[2])
		lean=row[3]+g.sprint*5.4
		guard=90.+row[4];chest=90.+row[5];head=90.+row[6];bank=row[7];nod=row[8]
		for i in 2:
			var j=9+6*i
			var step=polar(row,j,f)*.401+polar(row,j+2,f)*.395
			var ankle=Vector3((1. if i else -1.)*f*.066,0.,0.)+step
			var world=yaw(f*guard*DEG)*ankle
			feet[i]=Vector3(world.x*f+hip.x,hip.y+world.y-.126,world.z+hip.z)
			headings[i]=guard+row[j+4];shoe_pitch[i]=row[j+5]
			frames.append(row.slice(j+12,j+18))
		spin=gate(t,.403,.51,.66,.84) if is_turn else .0
	elif driven:
		var a=st
		var c=cos(a-.09);var w=sin(a-.23);var s=cos(a-.23);var y1=sin(2.*a-.64);var y2=sin(2.*a-1.5)
		hip=hip.lerp(Vector3(lerpf(.009,.015,r)*sin(2.*a-1.14),g.stem.position.y,lerpf(.036,.023,r)*w),run)
		guard=lerpf(guard,90.+lerpf(-5.6+8.1*c,-3.1+12.7*c,r),run)
		chest=lerpf(chest,90.+lerpf(-24.4-7.9*s,-25.-10.8*s,r)+1.2*sin(.5*a),run)
		head=lerpf(head,90.+lerpf(-19.6-1.7*cos(a-.47),-14.-1.1*cos(a-.6),r),run)
		lean=lerpf(lean,lerpf(2.9+1.13*y1,18.4+1.76*y1-1.04*s,r),run)
		bank=lerpf(bank,lerpf(-1.8*w+.6*y2,-3.5*w-1.2*y2,r),run)
		nod=lerpf(nod,lerpf(-1.1-.97*y2,-3.8-1.3*y2-.49*s,r),run)
		frames=[arm_lines(0,a,r),arm_lines(1,a,r)]
	# Fade into the measured orientation when the player reverses course.
	# The locomotion foot lock is world-relative. It stays in place while the
	# animated shoulders and pelvis swivel around it.
	var start=lerpf(g.LOOK_BACK.x,lerpf(1.308,1.469,r),clampf(maxf(run,g.air),.0,1.))
	if basic or vault or thrust:start=1.375
	var offset=wrapf(g.heading-f*start,-PI,PI)
	if g.preview:offset=g.heading-(f*65.*DEG if idle and not driven else f*PI*.5)
	elif not idle:offset*=1.-smoothstep(.0,.139,pose_elapsed)
	if b and u_join:offset=.0
	if idle and not g.preview:offset-=f*(.055*g.relax-.091*g.stand)*rest
	if idle and not g.preview:
		guard+=(g.LOOK_BACK.x-1.184)/DEG
		chest+=(g.LOOK_BACK.y-.954)/DEG
		var extra=(g.LOOK_BACK.z-.549)/DEG
		# A full profile offset applies at rest. The run already faces forward.
		head+=extra*(1.-.708*run if driven and extra>.0 else 1.)
	if idle:
		# Absorb on two anchored shoes. Only a visual offset, released immediately by a command.
		var settle=gate(landing_age,.0,.064,.088,.246)*(1.-.71*run)
		hip.y-=.162*settle
		hip.x+=.055*settle
		lean+=21.*settle
		nod+=5.1*settle
		arms[0]=arms[0].lerp(Vector3(-.432,-.288,.252),settle)
		arms[1]=arms[1].lerp(Vector3(-.244,-.345,-.315),settle)
		hip.y-=land*.0011
		lean+=land*.071
		bank+=g.relax*1.6
		head+=g.gaze*12.
		nod-=g.gaze*6.4
	# Draw the nearer hand in to the brooch and catch the light in
	# the far palm. Leave the walk cycle, hip height and feet untouched.
	if prayer>.0:
		var reach=sin(PI*mend_weight)
		var cradle=sin(3.12*mend_phase+.43)
		chest=lerpf(chest,46.7+1.6*draw_in+1.2*sin(st)*run,prayer)
		head=lerpf(head,55.+1.52*draw_in,prayer)
		lean=lerpf(lean,2.45+1.24*draw_in+.74*run,prayer)
		nod=lerpf(nod,9.3+2.44*cradle-3.2*run,prayer)
		arms[0]=arms[0].lerp(Vector3(.219+.012*draw_in+.143*reach,-.102+.020*draw_in-.127*reach,.116+.034*reach),prayer)
		arms[1]=arms[1].lerp(Vector3(.331+.031*cradle+.045*reach,-.164+.035*cradle-.12*reach,-.083-.082*reach),prayer)
	var ground_turn=yaw(offset)
	var ca=f*chest*DEG+offset
	var pa=f*guard*DEG+offset
	var ha=ca+clampf(wrapf(f*head*DEG+offset-ca,-PI,PI),-1.162,1.162)
	joint_turn=ha-ca
	var plane=ground_turn*roll(-f*lean*DEG)*tilt(bank*DEG)
	var hip_frame=yaw(pa)
	var rib=plane*yaw(f*chest*DEG)
	var look=yaw(ha)*tilt(nod*DEG)*roll(-f*bank*.27*DEG)
	if driven:
		var follow=1.-exp(-dt*26.)
		neck_follow=lerpf(neck_follow,lean*lerpf(.84,.81,r),follow)
		neck_sway=lerpf(neck_sway,bank*.43,follow)
		var carry=roll(-f*neck_follow*DEG)*tilt(neck_sway*DEG)
		look=ground_turn*carry*ground_turn.inverse()*look
	else:
		neck_follow=.0;neck_sway=.0
	
	# Reversing changes the signed offsets immediately, whereas the heading
	# travels through the front. Limit only the local animation during that turn.
	if ground_continuity and limbs.size()==11:
		var old_hip=limbs[0].basis.orthonormalized()
		var old_rib=(old_hip*limbs[1].basis).orthonormalized()
		var old_skull=(old_rib*limbs[2].basis).orthonormalized()
		hip_frame=turn_link(old_hip,hip_frame,dt*14.55)
		pa=atan2(hip_frame.z.x,hip_frame.z.z)
		rib=turn_link(old_rib,rib,dt*14.15)
		look=turn_link(old_skull,look,dt*13.50)
		ca=atan2(rib.z.x,rib.z.z)
		joint_turn=wrapf(atan2(look.z.x,look.z.z)-ca,-PI,PI)
	var gait=run if driven or g.recovery_stride else .0
	var live_foot=g.foot_points.duplicate()
	var shoe_y=[g.legs[0][3].rotation.y,g.legs[1][3].rotation.y]
	var shoe_x=[g.legs[0][3].rotation.x,g.legs[1][3].rotation.x]
	var old_floor=g.stem.basis.orthonormalized()
	var spine=ground_turn*Vector3(f*hip.x,hip.y,hip.z)
	# Keep the support shoe within the reach of both thigh and lower leg.
	var projected=[]
	for ii in 2:
		var i=ii if f>.0 else 1-ii
		var side=(i*2-1)
		var point=ground_turn*Vector3(f*feet[ii].x,feet[ii].y,feet[ii].z)
		var pitch=-shoe_pitch[ii]*DEG
		var angle=f*headings[ii]*DEG+offset
		if not airborne and not jumping and not g.preview and g.ground_level.is_valid():
			var dy=float(g.ground_level.call(g.global_position.x+point.x))
			if dy>=0.:point.y+=dy-g.global_position.y
		if not jumping:
			var toe=Vector3(0.,0.,.172 if pitch>.0 else -.064)
			point+=yaw(angle)*(toe-tilt(pitch)*toe)
		else:
			var anchor=yaw(angle)*Vector3(0.,.126,-.01)
			point+=anchor-yaw(angle)*tilt(pitch)*Vector3(0.,.126,-.01)
		var follow=maxf(gait,1. if g.planted[i] else .0)
		if follow>.001:
			point=point.lerp(g.to_local(live_foot[i]),follow)
			pitch=lerpf(pitch,shoe_x[i],follow)
			var foot_basis=old_floor*yaw(shoe_y[i])
			angle=lerp_angle(angle,atan2(foot_basis.z.x,foot_basis.z.z),follow)
		var ankle=point+yaw(angle)*tilt(pitch)*Vector3(0.,.126,-.01)
		var off=spine+hip_frame*Vector3(side*.066,0.,0.)-ankle
		if idle and (r>.1 or (gait<.13 and rest>.0)):
			# Calculate a shared soft limit for the two femurs before either leg is solved.
			var clearance=sqrt(maxf(.22,.7938*.7938-off.x*off.x-off.z*off.z))
			var cap=ankle.y+clearance
			var width=.009 if gait>.15 else .002
			var fade=maxf(.0,width-absf(spine.y-cap))
			spine.y=minf(spine.y,cap)-.25*fade*fade/width
		elif not jumping and not airborne and (feet[ii].y<.033) and gait<.13:
			var allow=sqrt(maxf(.32,.789*.789-off.x*off.x-off.z*off.z))
			spine.y=minf(spine.y,ankle.y+allow)
		projected.append([point,pitch,angle])
	g.stem.basis=hip_frame.scaled(Vector3.ONE*.002)
	g.stem.position=spine
	g.torso.basis=hip_frame.inverse()*rib
	g.torso.position=g.torso.basis.y*(39.+1.46*breath)
	g.nape.basis=rib.inverse()*look
	if jumping and is_turn:g.heads.portrait.set_shader_parameter("eyelid",gate(t,.485,.536,.569,.636))
	for ii in 2:
		var i=ii if f>.0 else 1-ii
		var side=i*2-1
		var shoulder=g.torso.transform*Vector3(55*side,146.,0.)
		var vector=local(arms[ii]-Vector3(.0,.012,.181 if not ii else -.181),f)
		var wrist=shoulder+g.torso.basis*(vector*411.).limit_length(216.8)
		var outward=Vector3(-.71,-.62,.53 if not ii else -.59)
		if basic or vault or thrust:outward=Vector3(-.816,-.91,.38 if not ii else -.672)
		if prayer>.0:outward=outward.lerp(Vector3(-.092,-.9,.57 if not ii else -.58),prayer)
		var pole=g.torso.basis*local(outward,f)
		if driven or jumping:
			var a=frames[ii]
			var base=g.torso.basis if jumping else hip_frame.inverse()*ground_turn*yaw(f*PI*.5)
			var upper=base*polar(a,0,f)
			var lower=base*polar(a,2,f)
			var tip=base*polar(a,4,f)
			var factor=1. if jumping else smoothstep(.02,.96,run)*(1.-prayer)
			var elbow=g.solve(shoulder,wrist,107.,111.,pole).lerp(shoulder+upper*107.,factor)
			wrist=wrist.lerp(shoulder+upper*107.+lower*111.,factor)
			g.span_body(g.arms[i][0],elbow,shoulder,107.)
			g.span_body(g.arms[i][1],wrist,elbow,111.)
			var palm=g.arms[i][2]
			palm.position=wrist
			palm.basis=axes((elbow-wrist).normalized().lerp(-tip,factor),g.torso.basis.z)*yaw(-side*.74)
		else:
			g.place_arm(i,side,shoulder,wrist,pole)
			var palm=g.arms[i][2]
			if idle and ii:
				var offered=axes(g.torso.basis*Vector3(-.083*side,-.068,-1.),Vector3.UP)*yaw(-side*.31)
				palm.basis=blend_basis(palm.basis,offered,focus*.77)
			elif basic or vault or thrust:
				var fan=gate(u,.0,.21,.72,1.)
				var rotation=lerpf(-.32,.41,cos(u*PI)*.5+.5)
				if act=="rise":rotation*=-1.
				if thrust:rotation=.77 if not ii else -.27
				palm.basis=palm.basis*roll(side*rotation*fan)*yaw(side*.26*fan)
		if prayer>.0:
			var palm=g.arms[i][2]
			var fingers=Vector3(.016,.61+.081*draw_in,.67) if not ii else Vector3(.76,.34+.07*draw_in,.19)
			var palm_up=g.torso.basis*local(fingers,f)
			var normal=Vector3.UP if ii else g.torso.basis.z
			palm.basis=blend_basis(palm.basis,axes(-palm_up,normal)*yaw(-side*.21),prayer)
		g.old_arm[i]=wrist
		for k in 4:
			var digit=g.arms[i][2].get_child(k+1)
			digit.position=Vector3(.0,-26.,10.6-7.2*k)
			digit.rotation=Vector3(.045*k-.061,.0,-side*(.027+.047*k+.105*r*run+.092*spin))
			if prayer>.0:digit.rotation.x+=prayer*(.084+.027*k+.045*draw_in)
		var item=projected[ii]
		var foot=hip_frame.inverse()*(item[0]-spine)*500.
		g.place_leg(i,side,Vector3(33.*side,.0,.0),foot,item[1],wrapf(item[2]-pa,-PI,PI))
	hold(g,dt,act)
	var primary=0 if f>.0 else 1
	g.grip=g.arms[primary][2].to_global(Vector3(0.,-32.,8.))
	hand_position=g.arms[1-primary][2].to_global(Vector3(.0,-47.,.0))
	g.torso_yaw=ca
func pose(g,dt,act,u,f,run,airborne,st,r,land):
	if mending and act=="" and not airborne:
		mend_weight=move_toward(mend_weight,1.,dt/.292)
		mend_phase+=dt
	else:
		mend_weight=move_toward(mend_weight,.0,dt/.193) if act=="" and not airborne else .0
		if mend_weight<=.0:mend_phase=.0
	if act!="" or airborne:
		neck_follow=.0;neck_sway=.0
	landing_age+=dt
	if not airborne:
		if jump_stage==1 and act=="":landing_age=.0
		jump_stage=0
	if act!="" or airborne:landing_age=7.
	var tag=act
	if airborne and act=="" and jump_stage>0 and (jump_stage==1 or leap_time<.74):
		tag="turn" if jump_stage==2 else "leap"
	if airborne and act!="":jump_stage=0
	var walking=tag=="" and not airborne and not g.preview and dt>.0
	ground_continuity=ground_continuity and walking
	phrase(g,dt,tag,u,f,run,airborne,st,r,land)
	# The two moving knees carry the hem forward only during the first jump.
	var carry=.0
	if jump_stage==1 and tag=="leap":
		var reach=(g.legs[0][1].position.z+g.legs[1][1].position.z)*.5
		carry=smoothstep(21.,103.,reach)*gate(leap_time,.03,.197,.573,.735)
	gather_knees=move_toward(gather_knees,carry,dt*14.)
	ground_continuity=walking and transition<=.0
	leap_time+=dt
