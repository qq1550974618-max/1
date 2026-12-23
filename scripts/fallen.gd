extends RefCounted

# The hips hit first. The chest and the head are still travelling at that
# instant, with the lower hand out to brace the shoulder. Units are metres.
# time, pelvis x / height, roll to side, yaw, chest roll, pitch, head roll
const DROP=[
	[.0,.0,.882,.0,1.07,.0,.0,.0],
	[.103,-.049,.896,.078,1.22,.072,-.123,.041],
	[.214,-.122,.808,.211,1.124,-.067,.054,-.183],
	[.372,-.252,.561,.509,.926,-.21,.202,-.263],
	[.522,-.354,.151,.976,.681,-.126,.204,-.192],
	[.587,-.383,.187,1.229,.523,-.058,.16,-.096],
	[.681,-.414,.154,1.569,.404,.041,.082,-.172],
	[.739,-.421,.165,1.529,.338,-.068,.064,-.124],
	[.819,-.427,.152,1.558,.311,-.026,.065,-.18],
	[1.,-.437,.149,1.56,.287,-.034,.054,-.138]
]
# Foot targets are in the player's space so the soles hold while the pelvis
# turns. From the impact onward each leg settles with a different delay.
# t, front sole xyz and pitch, back sole xyz and pitch
const SLIDE=[
	[.0,.094,.0,-.045,.0,-.094,.0,.041,.0],
	[.18,.094,.0,-.045,.0,-.094,.0,.041,.0],
	[.351,.246,.018,-.076,.073,.073,.015,.077,.029],
	[.517,.477,.049,-.091,.25,.358,.078,.093,.254],
	[.61,.489,.128,-.124,.48,.358,.117,.114,.444],
	[.73,.47,.053,-.165,.506,.309,.133,.105,.585],
	[.807,.457,.067,-.174,.541,.278,.127,.108,.636],
	[1.,.46,.052,-.187,.588,.339,.109,.084,.729]
]
var pelvis=Transform3D.IDENTITY
var spine=Basis.IDENTITY
var neck=Basis.IDENTITY
var palms=[Vector3.ZERO,Vector3.ZERO]
var shoes=[Transform3D.IDENTITY,Transform3D.IDENTITY]
var slope=.0
var cloth=Vector4.ZERO

func capture(a):
	pelvis=a.stem.transform
	spine=a.torso.basis
	neck=a.nape.basis
	for i in 2:
		shoes[i]=pelvis*a.legs[i][3].transform
		palms[i]=a.arms[i][2].position
	slope=.0
	if a.ground_level.is_valid():
		var x=a.global_position.x
		var left=a.ground_level.call(x-.73)
		var right=a.ground_level.call(x+.58)
		if minf(left,right)>=.0:slope=clampf((right-left)/1.31,-.275,.275)
		elif left>=.0 or right>=.0:
			var base=a.ground_level.call(x)
			if base>=.0:slope=clampf((base-left)/.73 if left>=.0 else (right-base)/.58,-.275,.275)

func pose(a,u,f):
	var k=a.ease_frames(u,DROP)
	var w=a.ease_frames(u,SLIDE)
	var enter=smoothstep(.0,.173,u)
	var settle=smoothstep(.24,.72,u)
	var floor_basis=Basis(Vector3.BACK,atan(slope))
	# Turn the pelvis into the slide before the shoulders follow. This keeps
	# the thigh joints below the belt as the supporting leg folds.
	var tuck=.365*smoothstep(.168,.443,u)*(1.-smoothstep(.495,.705,u))
	var facing=Basis(Vector3.UP,k[3]*f)
	var base=floor_basis*Basis(Vector3.BACK,(k[2]+tuck)*f)*facing
	var unroll=facing.transposed()*Basis(Vector3.BACK,-tuck*f)*facing
	a.stem.position=pelvis.origin.lerp(floor_basis*Vector3(k[0]*f,k[1],.069*settle),enter)
	a.stem.basis=pelvis.basis.orthonormalized().slerp(base,enter).scaled(Vector3.ONE*.002)
	a.torso.basis=spine.slerp(unroll*Basis(Vector3.BACK,k[4]*f)*Basis(Vector3.UP,-.211*settle*f)*Basis(Vector3.RIGHT,k[5]),enter)
	a.nape.basis=neck.slerp(Basis(Vector3.BACK,k[6]*f)*Basis(Vector3.UP,(-.27+.378*settle)*f)*Basis(Vector3.RIGHT,.192),enter)
	var normal=a.stem.basis.orthonormalized().transposed()*floor_basis.y
	cloth=Vector4(normal.x,normal.y,normal.z,500.*a.stem.position.dot(floor_basis.y))
	var inv=a.stem.transform.affine_inverse()
	for i in 2:
		var j=i*2.-1.
		var lower=j*f<.0
		var p=0 if lower else 4
		var foot=floor_basis*Vector3(f*w[p],w[p+1],w[p+2])
		var slide=smoothstep(.061,.309,u)
		foot=shoes[i].origin.lerp(foot,slide)
		var twist=lerp_angle(shoes[i].basis.orthonormalized().get_euler().y-a.heading,-j*.08,slide)
		var pitch=lerpf(shoes[i].basis.orthonormalized().get_euler().x,w[p+3],slide)
		a.place_leg(i,j,Vector3(j*33.,0.,0.),inv*foot,pitch,twist,j*.248*smoothstep(.09,.285,u)*(1.-smoothstep(.407,.664,u)))
		a.planted[i]=false
		a.follow_through[i]=Vector3.ZERO
		var shoulder=a.torso.transform*Vector3(55.*j,146.,.0)
		var hand=Vector3(j*128.,-19.,46.)
		var out=Vector3(j*.53,-.45,-.77)
		if lower:
			hand=hand.lerp(Vector3(j*172.,82.,123.),smoothstep(.129,.404,u))
			hand=hand.lerp(Vector3(j*87.,122.,189.),smoothstep(.409,.68,u))
			hand=hand.lerp(Vector3(j*84.,186.,183.),smoothstep(.71,.941,u))
			out=out.lerp(Vector3(-j*.1,-.94,.128),smoothstep(.12,.449,u))
		else:
			hand=hand.lerp(Vector3(j*94.,106.,164.),smoothstep(.154,.48,u))
			hand=hand.lerp(Vector3(-j*27.,12.,118.),smoothstep(.482,.827,u))
			hand=hand.lerp(Vector3(-j*46.,13.,103.),smoothstep(.791,1.,u))
			out=out.lerp(Vector3(j*.93,-.75,.19),smoothstep(.265,.77,u))
		var end=palms[i].lerp(a.torso.transform*hand,enter)
		a.place_arm(i,j,shoulder,end,a.torso.basis*out)
		if lower:
			# Roll the supporting wrist off the heel of the palm. The fingers
			# finish along the floor rather than pointing into the camera.
			var palm=a.arms[i][2]
			var z_axis=floor_basis.y
			var y_axis=floor_basis*Vector3(.89*f,.137,-.436).normalized()
			var x_axis=y_axis.cross(z_axis).normalized()
			var target=base.transposed()*Basis(x_axis,y_axis,x_axis.cross(y_axis))
			palm.basis=palm.basis.orthonormalized().slerp(target,smoothstep(.511,.851,u))
	a.grip=a.arms[1 if f>0 else 0][2].global_position
	a.float_height=.0
	a.dissolve=.0
