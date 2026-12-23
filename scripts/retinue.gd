extends "res://scripts/choir.gd"
# The courtyard patrol inherits combat data and hit timing, not the chapel moth rig.
const Metalwork=preload("res://scripts/oar_sculpt.gd")
const Weather=preload("res://shaders/undertow.gdshader")
const Banks=preload("res://scripts/courtyard.gd")
const UP=Vector3.UP
const ACROSS=Vector3.RIGHT
const FORWARD=Vector3.BACK
var fans=[]
var feet=[]
var bob_tail
var chin
var collar
var last_x=.0
var stride=.0
var speed=.0
var crouch=.0
var flight_cycle=.0
var ground
var windup=.0
var lunge=.0
var yaw_goal=.0

func setup(x,id,large):
	base_x=x
	last_x=x
	stage=id
	boss=false
	flier=id<3
	cruise=[4.81,3.378,3.511,1.08][id]
	hunting=not flier
	maximum=36. if hunting else MINION_LIFE[id]
	hp=maximum
	ward=0 if flier else 1
	stun_cap=MINION_POISE[id]
	resolve=stun_cap
	name=("Kestrel" if flier else "Hound")+str(id)
	mat=F.shader(Weather)
	mat.set_shader_parameter("flight_plumage",flier)
	root=F.joint(self)
	root.rotation.y=dir*(.79 if flier else 1.26)
	var b=Metalwork.new(mat)
	for item in [["down","d7c8af",.07],["tip","977e6b",.071],["quill","282437",.055],["flight","484154",.077],["neck","948581",.065],["coal","141825",.07],["iris","ffb559",.318],["mane","303047",.052],["snow","e6d9bf",.06]]:
		var c=Color(item[1]);c.a=item[2];b.materials[item[0]]=c
	if flier:
		flight_cycle=1.7*stage
		hawk(b)
	else:
		hound(b)
	lamp=F.lamp(gem,Vector3.ZERO,Color("ffa05c"),.0,1.44)

func hawk(b):
	body=b.start(root,"Breast")
	# A tapered keel joins the mantle to the rump. Leave a pale bib under
	# the dark cowl so head turns still read at combat distance.
	b.loft([[-.65,-.189,.008,.008],[-.54,-.14,.126,.091],[-.37,-.073,.204,.16],[-.14,-.012,.272,.252],[.087,.012,.308,.317],[.239,.012,.258,.286],[.365,.048,.159,.213],[.41,.088,.012,.018]],"quill")
	b.loft([[-.24,-.194,.009,.01],[-.084,-.167,.139,.091],[.071,-.144,.198,.161],[.227,-.085,.227,.184],[.324,-.032,.163,.141],[.403,.023,.052,.064],[.408,.044,.008,.008]],"down")
	b.loft([[-.471,-.009,.008,.013],[-.249,.115,.156,.103],[.02,.18,.259,.122],[.19,.183,.207,.106],[.301,.16,.072,.051]],"plate")
	for s in [-1.,1.]:
		b.vane([p(.219*s,.151,.135),p(.231*s,.024,.236),p(.134*s,-.102,.334),p(0,-.205,.33)],[.063,.091,.061,.002],[.039,.041,.018,.002],"flank",FORWARD)
		b.vane([p(.213*s,.148,.189),p(.223*s,.015,.282),p(.131*s,-.096,.361),p(.012*s,-.193,.331)],[.004,.016,.012,.001],[.004,.011,.009,.001],"gilt",FORWARD)
	b.ball(p(.0,.014,.401),p(.13,.182,.065),"bronze",Vector3.ZERO,20)
	b.ball(p(.0,.014,.423),p(.076,.125,.053),"iris")
	b.end()
	gem=F.joint(body,p(0,.014,.45))
	mask=b.start(body,"Hood")
	mask.position=p(.0,.236,.338)
	b.loft([[-.312,-.083,.018,.016],[-.237,-.04,.157,.136],[-.134,.005,.219,.207],[.03,.005,.227,.218],[.151,-.019,.178,.145],[.234,-.036,.103,.087],[.252,-.053,.015,.01]],"down")
	b.loft([[-.298,.008,.012,.008],[-.221,.067,.156,.117],[-.096,.103,.225,.159],[.031,.101,.236,.149],[.142,.078,.19,.119],[.22,.053,.121,.061],[.245,.038,.066,.031]],"plate")
	# Hooked upper mandible with a warm cutting edge and dark underside.
	b.loft([[.158,.011,.052,.042],[.197,.016,.101,.069],[.25,.018,.094,.058],[.303,-.006,.068,.048],[.341,-.05,.044,.046],[.354,-.097,.025,.028],[.356,-.127,.006,.009]],"gilt")
	b.vane([p(0,.078,.196),p(0,.073,.262),p(0,.019,.333),p(0,-.048,.365),p(0,-.137,.351)],[.04,.073,.042,.021,.002],[.014,.023,.019,.014,.001],"gold",UP+FORWARD*.61)
	b.loft([[.158,-.042,.041,.014],[.232,-.053,.081,.036],[.308,-.064,.023,.013]],"bronze")
	b.vane([p(.0,.193,-.194),p(.0,.252,-.052),p(.0,.209,.129),p(0,.116,.216),p(0,.061,.246)],[.047,.047,.026,.017,.005],[.008,.014,.012,.008,.004],"gilt",FORWARD+UP)
	for s in [-1.,1.]:
		var radial=p(.83*s,.0,.55)
		b.vane([p(.072*s,.022,.222),p(.148*s,.009,.185),p(.216*s,.006,.097),p(.232*s,-.049,-.011),p(.196*s,-.189,-.089)],[.018,.048,.068,.059,.003],[.013,.027,.028,.022,.002],"coal",radial,.015)
		b.ball(p(.167*s,.009,.186),p(.099,.076,.049),"iris",p(0,.7*s,.0),20)
		b.ball(p(.179*s,.013,.201),p(.053,.061,.032),"coal",p(0,.7*s,.0),18)
		b.ball(p(.179*s,.026,.216),p(.021,.02,.014),"white")
		b.vane([p(.046*s,.047,.242),p(.145*s,.051,.206),p(.219*s,.079,.116),p(.247*s,.096,-.017),p(.241*s,.148,-.207)],[.009,.02,.037,.041,.002],[.009,.019,.026,.023,.002],"steel",radial,.04)
		for j in 2:
			b.vane([p(.145*s,-.076+j*.044,.128),p(.211*s,-.107+j*.051,.031),p(.234*s,-.155+j*.066,-.122),p((.189+.068*j)*s,-.244+.136*j,-.269-.055*j)],[.018,.048,.045,.002],[.011,.021,.018,.001],"snow" if j else "down",ACROSS*s)
	b.vane([p(.0,.207,.009),p(.0,.295,-.104),p(.0,.306,-.257),p(.0,.247,-.412),p(.0,.207,-.56)],[.021,.043,.064,.051,.002],[.015,.04,.046,.026,.001],"red",ACROSS,.02)
	b.end()
	bob_tail=b.start(body,"Train")
	bob_tail.position=p(.0,-.145,-.392)
	for i in range(-2,3):
		var f=i*.133
		var end=-.926+.078*absf(i)
		var y=-.049-.015*absf(i)
		b.vane([p(0,0,0),p(f*.37,-.064,-.33),p(f*.75,y-.052,end+.3),p(f*.97,y-.024,end+.077),p(f,y,end)],[.043,.084,.092,.057,.003],[.028,.038,.029,.018,.001],"dye" if i==0 else "quill" if abs(i)==2 else "flight",UP,.155)
	b.end()
	for s in [-1,1]:
		wing(b,s)
		var talon=b.start(body,"Heel"+str(s))
		talon.position=p(.118*s,-.193,.0)
		b.ball(p(0,-.082,-.066),p(.181,.254,.194),"quill",p(.63,0,0),10)
		b.lock([p(.0,-.087,-.083),p(.0,-.202,-.113),p(.0,-.269,-.017)],[.064,.032,.034],"bronze")
		for f in [-1,0,1]:
			b.lock([p(0,-.232,-.05),p(.054*f,-.256,.055),p(.072*f,-.326,.087)],[.013,.019,.001],"gold",.94,6,3,UP)
		b.end()
		feet.append(talon)

func wing(b,s):
	var arm=b.start(body,"Mantle"+str(s))
	arm.position=p(.195*s,.103,-.02)
	# A single airfoil carries the secondaries. Cambered tips nest below
	# their neighbours and the wrist stays covered through the downstroke.
	b.vane([p(-.084*s,0,0),p(.16*s,.083,-.108),p(.415*s,.106,-.11),p(.681*s,.116,-.05),p(.839*s,.115,.035)],[.131,.292,.305,.246,.059],[.094,.112,.094,.071,.027],"quill",UP,.111,16)
	for i in 6:
		var u=float(i)/5.
		var f=.626*u
		var end=p(s*(.014+f*1.15),-.136+.132*u,-.495-.157*sin(PI*u)-.063*u)
		b.vane([p(s*f,.079+.061*u,-.078),p(s*(f-.014),.069+.056*u,-.238),end*.82+p(.085*s,.019,.0),end],[.055,.117,.093,.001],[.027,.04,.023,.001],"quill" if i<2 else "mane" if i<4 else "flight",UP,.238)
	b.vane([p(-.044*s,.02,0),p(.158*s,.119,-.036),p(.408*s,.145,-.018),p(.712*s,.127,.048),p(.811*s,.12,.103)],[.087,.194,.202,.114,.005],[.066,.124,.101,.074,.002],"crown",UP,.106,18)
	b.vane([p(.002*s,.009,.121),p(.156*s,.116,.168),p(.433*s,.136,.171),p(.732*s,.132,.16)],[.005,.024,.017,.004],[.003,.019,.012,.003],"gilt",FORWARD,.0)
	b.ball(p(.139*s,.086,.144),p(.163,.163,.073),"bronze",Vector3.ZERO,18)
	b.ball(p(.139*s,.086,.177),p(.109,.109,.043),"dye")
	b.end()
	var tip=b.start(arm,"Primaries"+str(s))
	tip.position=p(.68*s,.118,.032)
	for i in 8:
		var k=i/7.
		var toe=p(s*(1.041-.736*pow(k,1.92)+.065*sin(PI*k)),.161-.205*k,-.132-.808*k+.12*k*k)
		var knuckle=p(s*(-.108+.036*k),.003,-.028-.182*k)
		var knee=p(s*(.295-.073*k),.022-.024*k,.022-.422*k)
		var path=[knuckle,knee,toe*.67+p(s*.053,.016,.025),toe*.898+p(s*.027,-.001,.012),toe]
		b.vane(path,[.057,.14,.114-.012*k,.056,.002],[.031,.046,.025,.014,.001],"quill" if i<3 or i>5 else "mane",UP,.206)
		if i<4:
			b.vane([toe*.649+p(s*.046,.046,.031),toe*.747+p(s*.047,.032,.019),toe*.889+p(s*.029,.016,.014)],[.003,.026,.001],[.003,.006,.001],"tip",UP,.08,8,3)
	b.vane([p(-.041*s,.011,-.074),p(.162*s,.061,-.096),p(.399*s,.089,-.102),p(.701*s,.094,-.128)],[.07,.196,.142,.002],[.052,.093,.047,.002],"plate",UP,.14)
	b.vane([p(.041*s,.061,.076),p(.213*s,.068,.111),p(.384*s,.088,.057),p(.57*s,.115,-.047)],[.003,.018,.013,.002],[.004,.013,.009,.001],"gilt",FORWARD,.05)
	b.end()
	fans.append([arm,tip,s])

func hound(b):
	body=b.start(root,"Withers")
	# Greyhound anatomy in longitudinal sections: high haunch, hollow
	# behind the ribs, deep brisket and a continuous, rising neck.
	b.loft([[-.765,.051,.009,.015],[-.678,.031,.14,.146],[-.508,.029,.222,.239],[-.297,.071,.194,.206],[-.143,.063,.18,.216],[.064,.004,.214,.301],[.279,-.01,.264,.37],[.423,-.004,.246,.348],[.553,.059,.182,.259],[.68,.136,.05,.103]],"mane",Vector3.ZERO,Basis.IDENTITY,24,4)
	b.loft([[-.725,.073,.013,.012],[-.603,.154,.149,.117],[-.392,.214,.211,.108],[-.149,.233,.206,.116],[.104,.219,.205,.138],[.233,.202,.164,.119],[.29,.196,.08,.066]],"plate")
	b.loft([[.061,.18,.108,.145],[.206,.206,.268,.264],[.342,.192,.322,.337],[.489,.158,.291,.331],[.593,.18,.223,.263],[.652,.236,.109,.147]],"dye")
	b.loft([[.312,-.144,.173,.188],[.47,-.101,.219,.325],[.55,-.043,.189,.287],[.636,.022,.132,.204],[.694,.097,.043,.077]],"neck")
	for s in [-1.,1.]:
		# Overlapping, swept shoulder guards cover the moving foreleg socket.
		b.vane([p(.024*s,.348,-.094),p(.178*s,.258,-.139),p(.234*s,.111,-.222),p(.21*s,-.04,-.278),p(.117*s,-.11,-.283)],[.086,.162,.165,.098,.01],[.024,.042,.033,.02,.009],"flank",p(s,.38,0),.19,16)
		b.vane([p(.044*s,.385,.119),p(.204*s,.31,.088),p(.301*s,.191,.066),p(.31*s,.025,-.001),p(.266*s,-.117,-.063),p(.19*s,-.157,-.101)],[.103,.169,.179,.16,.103,.006],[.026,.044,.044,.037,.022,.004],"plate",p(s,.47,0),.193,16)
		b.vane([p(.146*s,.398,.252),p(.276*s,.348,.283),p(.362*s,.186,.287),p(.36*s,.03,.248),p(.308*s,-.119,.174),p(.249*s,-.201,.095)],[.104,.158,.183,.155,.118,.004],[.021,.046,.057,.052,.031,.004],"crown",p(s,.28,0),.196,18)
		b.vane([p(.092*s,.32,-.181),p(.209*s,.214,-.242),p(.234*s,.076,-.347),p(.207*s,-.04,-.34)],[.002,.014,.009,.003],[.003,.009,.008,.002],"gilt",ACROSS*s,.0)
		b.ball(p(.408*s,.133,.279),p(.049,.19,.189),"bronze",Vector3.ZERO,20)
		b.ball(p(.427*s,.133,.279),p(.036,.141,.143),"gilt",Vector3.ZERO,20)
		b.ball(p(.44*s,.133,.279),p(.031,.099,.101),"dye",Vector3.ZERO,16)
		b.vane([p(.152*s,.123,.581),p(.155*s,-.017,.525),p(.116*s,-.222,.458),p(.049*s,-.335,.366)],[.059,.092,.07,.002],[.049,.053,.026,.001],"down",p(s,0,.72),.08)
		b.vane([p(.141*s,.209,-.377),p(.219*s,.102,-.489),p(.202*s,.048,-.649),p(.125*s,.022,-.786)],[.068,.143,.092,.003],[.031,.049,.039,.001],"flight",s*ACROSS,.14)
	b.end()
	mask=b.start(body,"Visor")
	mask.position=p(0,.289,.532)
	b.loft([[-.221,.021,.058,.091],[-.126,.046,.203,.209],[.014,.069,.238,.243],[.146,.061,.22,.205],[.243,.023,.179,.144],[.326,.007,.129,.101],[.475,.007,.087,.061]],"quill")
	b.loft([[.178,.012,.127,.072],[.243,.018,.164,.089],[.326,-.002,.141,.069],[.462,.002,.111,.062],[.524,.008,.099,.061],[.562,.028,.038,.035]],"neck",Vector3.ZERO,Basis.IDENTITY,20,3,.83)
	b.loft([[.47,.026,.051,.037],[.511,.057,.097,.059],[.555,.061,.096,.056],[.591,.049,.043,.039],[.598,.048,.019,.021]],"coal",Vector3.ZERO,Basis.IDENTITY,18,3,.77)
	# Sloping brow flows down into the bridge. Eyes are inset in a dark socket.
	b.loft([[-.212,.139,.009,.019],[-.157,.187,.135,.088],[-.066,.19,.224,.127],[.063,.207,.246,.141],[.142,.231,.216,.109],[.248,.209,.147,.083],[.328,.148,.089,.062],[.388,.092,.042,.035],[.419,.065,.006,.005]],"plate",Vector3.ZERO,Basis.IDENTITY,24,4)
	b.vane([p(0,.286,-.104),p(0,.347,.072),p(0,.301,.244),p(0,.169,.36),p(0,.075,.433)],[.004,.027,.031,.019,.002],[.008,.027,.018,.012,.002],"gilt",UP+FORWARD,.04)
	for s in [-1.,1.]:
		var outward=p(s,0,.63)
		b.vane([p(.13*s,.178,.013),p(.173*s,.292,-.028),p(.216*s,.402,-.139),p(.242*s,.482,-.245)],[.067,.128,.064,.003],[.061,.061,.034,.001],"quill",ACROSS*s,.195,16)
		b.vane([p(.194*s,.21,.049),p(.222*s,.327,-.049),p(.247*s,.43,-.177)],[.011,.048,.002],[.012,.025,.001],"dye",ACROSS*s,.09)
		for j in 2:
			b.vane([p(.148*s,.071-.037*j,.233),p(.22*s,.034-.059*j,.142),p(.257*s,.046-.105*j,.004),p(.308*s,.151-.185*j,-.227-.036*j)],[.039,.077,.078,.001],[.025,.038,.039,.001],"mane" if j else "flight",ACROSS*s,.123)
		b.vane([p(.069*s,.128,.341),p(.148*s,.171,.266),p(.226*s,.218,.154),p(.252*s,.226,.034),p(.257*s,.275,-.11)],[.013,.049,.076,.058,.003],[.009,.032,.037,.022,.002],"steel",outward,.09)
		b.vane([p(.078*s,.083,.346),p(.154*s,.089,.291),p(.211*s,.132,.218),p(.247*s,.18,.137)],[.003,.05,.05,.002],[.002,.035,.031,.001],"coal",outward,.02)
		b.vane([p(.101*s,.079,.35),p(.168*s,.102,.313),p(.21*s,.138,.252),p(.242*s,.164,.188)],[.003,.024,.017,.002],[.002,.019,.012,.001],"iris",outward,.04)
		b.vane([p(.122*s,-.017,.377),p(.137*s,-.067,.383),p(.117*s,-.129,.354)],[.026,.023,.001],[.021,.017,.001],"down",ACROSS*s,.0)
	b.end()
	chin=b.start(mask,"Mandible")
	chin.position=p(0,-.059,.13)
	b.loft([[-.081,.019,.115,.055],[.091,-.018,.148,.055],[.204,-.019,.116,.049],[.343,-.016,.088,.044],[.409,.011,.036,.024]],"coal")
	b.loft([[.002,-.042,.073,.03],[.118,-.06,.119,.033],[.252,-.057,.093,.027],[.371,-.026,.057,.014],[.397,-.006,.026,.011]],"down")
	b.end()
	gem=F.joint(mask,p(0,-.033,.507))
	collar=b.start(body,"Sash")
	collar.position=p(.0,.393,.223)
	for s in [-1,1]:
		b.lock([p(.108*s,.034,0),p(.189*s,.073,-.219),p(.245*s,.053,-.516),p(.303*s,-.075,-.798),p(.27*s,-.088,-.993)],[.073,.099,.086,.058,.001],"red" if s==1 else "dye",.281,8,4,ACROSS)
	b.end()
	bob_tail=b.start(body,"Brush")
	bob_tail.position=p(0,.06,-.59)
	b.vane([p(0,0,0),p(0,.06,-.283),p(0,-.038,-.558),p(.0,-.085,-.866),p(0,.044,-1.091)],[.083,.132,.152,.077,.002],[.072,.139,.182,.091,.002],"quill",UP,.0,18,5)
	for i in 2:
		b.lock([p(.0,.09,-.137),p(.046,.19-i*.059,-.4),p(.081,.1-i*.103,-.821)],[.013,.06,.001],"flight",.812,8,3,UP)
	b.end()
	for s in [-1,1]:
		for f in [-1,1]:leg(b,s,f)
	var base=PlaneMesh.new()
	base.size=Vector2(1.38,2.882)
	ground=F.put(root,base,F.shader(preload("res://shaders/soft_paw.gdshader")))

func leg(b,side,end):
	var idx=str(feet.size())
	var thigh=b.start(root,"Upper"+idx)
	var down=Basis(ACROSS,PI*.5)
	var haunch=end<0
	# Continuous muscle and a recessed elbow or stifle. Each guard tapers
	# into its own joint instead of meeting the next piece at a flat cut.
	if haunch:
		b.loft([[-.147,-.019,.032,.059],[-.094,-.023,.115,.141],[.008,-.036,.151,.169],[.15,-.027,.134,.164],[.251,-.029,.099,.124],[.36,-.007,.078,.082],[.404,.0,.041,.043]],"mane",Vector3.ZERO,down)
	else:
		b.loft([[-.106,.0,.041,.05],[.011,.021,.114,.132],[.126,.006,.111,.129],[.257,.0,.088,.109],[.338,.011,.076,.096],[.405,.0,.056,.058]],"flank",Vector3.ZERO,down)
	b.end()
	var shin=b.start(root,"Lower"+idx)
	b.loft([[-.092,.0,.021,.029],[-.063,.0,.067,.076],[.001,.0,.085,.094],[.135,-.007,.077,.081],[.268,-.015,.064,.073],[.40,.0,.049,.058],[.499,.0,.044,.053]],"black",Vector3.ZERO,down,16)
	b.loft([[.044,.0,.074,.086],[.064,.0,.089,.097],[.115,.0,.099,.103],[.198,-.004,.093,.095],[.299,-.009,.076,.083],[.365,-.006,.067,.074],[.398,-.004,.06,.069]],"plate" if haunch else "crown",Vector3.ZERO,down,18,3,.891)
	b.loft([[.317,-.008,.074,.082],[.329,-.008,.08,.084],[.346,-.007,.079,.085],[.356,-.006,.068,.077]],"gilt",Vector3.ZERO,down,18,2)
	b.end()
	var hock=b.start(root,"Hock"+idx)
	b.loft([[-.047,.0,.013,.019],[-.025,.0,.051,.057],[.023,.0,.062,.068],[.089,.0,.047,.052],[.16,-.003,.056,.061],[.214,.0,.043,.042]],"quill",Vector3.ZERO,down,16)
	b.end()
	var paw=b.start(root,"Paw"+idx)
	b.loft([[-.095,.012,.021,.018],[-.044,.029,.072,.079],[.012,.026,.09,.081],[.079,.004,.084,.058],[.146,-.021,.043,.032]],"quill")
	for j in [-1.,0.,1.]:
		var z=.104-.018*absf(j)
		b.ball(p(.056*j,-.013,z),p(.074,.107,.153),"flank",p(.223,j*.097,0),14)
		b.vane([p(.056*j,.002,z+.028),p(.059*j,-.003,z+.069),p(.062*j,-.05,z+.098)],[.022,.016,.001],[.019,.017,.001],"tip",UP,.0,8,3)
	b.end()
	feet.append({"side":side,"end":end,"thigh":thigh,"shin":shin,"hock":hock,"paw":paw,"pin":Vector3.ZERO,"land":false})

func fan_angles():
	return [-.738,.0,.864] if hunting else super.fan_angles()

func focus(i=0):
	return gem.global_position

func animate(t,dt):
	hit=move_toward(hit,.0,dt*5.93)
	strike_age+=dt
	if not alive:
		death=clampf(timer/.722,.0,1.)
		visible=death<.879
	var diff=position.x-last_x
	last_x=position.x
	var velocity=clampf(diff/maxf(dt,.0001),-16.,16.) if absf(diff)<.9 else .0
	speed=lerpf(speed,velocity,1.-exp(-dt*15.))
	windup=move_toward(windup,smoothstep(.0,.84,cadence()) if state=="wind" else .0,dt*8.)
	release=move_toward(release,1.-smoothstep(.045,.382,timer) if state=="recover" else .0,dt*15.)
	lunge=move_toward(lunge,sin(PI*clampf(timer/.378,0.,1.)) if state=="dive" else .0,dt*18.)
	yaw_goal=dir*((.79 if flier else 1.26)+.145*windup+.385*lunge-.143*hit)
	root.rotation.y=lerp_angle(root.rotation.y,yaw_goal,1.-exp(-dt*11.))
	if flier:fly(t,dt)
	else:gallop(t,dt,diff)
	mat.set_shader_parameter("clock",t)
	mat.set_shader_parameter("flash",hit)
	mat.set_shader_parameter("vanish",death*1.19)
	mat.set_shader_parameter("fx_pivot",position)
	mat.set_shader_parameter("strike_origin",strike_origin)
	mat.set_shader_parameter("strike_weight",strike_power*(1.-smoothstep(.0,.176,strike_age)))
	mat.set_shader_parameter("swell",.16*windup+.36*lunge)
	lamp.light_energy=(.018+.176*hit+.312*windup)*(1.-death)

func fly(t,dt):
	flight_cycle+=dt*(7.236+stage*.58+windup*1.41)
	var fold_lift=clampf(lunge+death,.0,1.)
	var wave=sin(flight_cycle)
	var yoke=sin(flight_cycle-.45)
	var nose=clampf((position.y-maxf(.0,Banks.floor_y(position.x))-.832)/2.82,.0,1.)
	body.position=p(hit*.084*strike_side,wave*.058-.229*death,-windup*.117-.117*hit+.081*release)
	body.rotation=p(.19+.63*nose*lunge-.438*windup+.321*release+.132*yoke-hit*.28,-.15*dir*windup-.089*sin(t),.13*sin(flight_cycle*.46)-.037*speed+hit*.187+death*.91)
	mask.rotation.x=-.641*body.rotation.x+.19*nose+.113*windup-.162*hit
	mask.rotation.y=dir*(.25+.19*windup+.072*sin(t*2.23))
	mask.rotation.z=-.63*body.rotation.z
	for wing_data in fans:
		var s=wing_data[2]
		var far=sin(flight_cycle-.764+s*.057)
		var flap=wave*.578+.156+.038*s
		wing_data[0].rotation=p(.126*yoke,s*(.083+.066*yoke+.149*windup+1.07*fold_lift),s*lerpf(flap+.27*windup-.211*release,.215,fold_lift))
		wing_data[1].rotation=p(.247*wave,s*(.19-.167*wave+.389*fold_lift),s*(.385*far-.21-.376*fold_lift))
	bob_tail.rotation=p(.194*yoke+.226*windup,.152*sin(t*2.8)+.273*hit,.32*body.rotation.z)
	for i in feet.size():
		feet[i].rotation.x=.746-.41*windup-1.59*lunge+.152*sin(flight_cycle+i)

func orient(link,start,goal,span):
	var d=goal-start
	link.transform=Transform3D(Basis(Quaternion(Vector3.DOWN,d.normalized())).scaled_local(p(1,d.length()/span,1)),start)

func gallop(t,dt,dx):
	var pace=clampf(absf(speed)/2.02,.0,1.)
	var forward_speed=clampf(speed*dir/2.69,-1.,1.)
	var step_by=absf(dx) if absf(dx)<.9 and state!="dive" else .0
	stride=fposmod(stride+step_by/1.05,1.)
	var level=maxf(.0,Banks.floor_y(position.x))
	var lift=maxf(.0,position.y-level-cruise-.047)+.156*lunge
	var crouching=state=="break" or stun>.0
	crouch=move_toward(crouch,1. if crouching else .0,dt*6.6)
	var hop=absf(sin(TAU*stride))*pace
	var breathe=sin(t*3.11)*.018
	var height=.91+breathe+hop*.058-.176*windup-.18*crouch-.166*release+.242*lunge
	root.position.y=level-position.y+lift-.27*death
	ground.visible=death<.62 and lift<.135
	ground.position.y=.014-lift+.27*death
	body.position=p(.034*pace*sin(TAU*stride),height,-.13*windup+.073*release-.133*hit)
	body.rotation=p(.142*windup+.18*release-.049*hop-.242*hit,.068*sin(TAU*stride)*pace,.057*pace*sin(stride*TAU)+death*.96)
	mask.rotation=p(.041+breathe*1.83-.16*windup-.133*lunge+.227*release+.117*hop,dir*(.03-.25*hit+.19*windup),.048*sin(t*1.748))
	chin.rotation.x=.091+.078*sin(t*4.2)+.42*windup+.56*lunge+.18*release
	bob_tail.rotation=p(-.371+.19*sin(t*3.62)+.363*pace,.3*sin(t*4.11),0)
	collar.rotation=p(.137*sin(t*5.31)+.329*pace,.154*sin(t*3.04),-.093)
	for leg_data in feet:
		var s=leg_data.side
		var f=leg_data.end
		var phase=fposmod(stride+(.5 if f*s>0 else .0)+(.079 if f<0 else .0),1.)
		var arc=sin(PI*clampf((phase-.55)/.45,.0,1.))*pace
		var roll=(.5-phase/.55) if phase<.55 else -.5+smoothstep(.55,1.,phase)
		var socket=body.transform*p(s*.174,-.037,f*.413)
		var point=p(s*.189,.068+arc*.192,.488*f+roll*.562*forward_speed)
		var floating=lift>.017 or death>.0 or lunge>.13
		if floating:point+=p(.0,.16+.072*lunge,(.098+.208*lunge)*f)
		if phase<.55 and not floating:
			if not leg_data.land or root.to_local(leg_data.pin).distance_to(point)>.33:
				leg_data.pin=root.to_global(point)
			point=root.to_local(leg_data.pin)
			leg_data.land=true
		else:leg_data.land=false
		# The wrist supports the front paw almost vertically. A separate
		# hind hock angles behind the pad and folds on the swing.
		var wrist=point+p(.0,(.207 if f<0 else .135)-.034*arc,(-.127 if f<0 else -.046)-.036*arc)
		var reach=wrist-socket
		var mid=socket+reach*(.491 if f<0 else .48)
		var distance=reach.length()
		var span=.387 if f<0 else .354
		var bend=clampf(sqrt(maxf(.002,span*span-.25*distance*distance)),.042,.227 if f<0 else .154)
		mid+=reach.cross(ACROSS).normalized()*f*(-bend)+ACROSS*s*.034
		orient(leg_data.thigh,socket,mid,.39)
		orient(leg_data.shin,mid,wrist,.48)
		orient(leg_data.hock,wrist,point,.20)
		leg_data.paw.position=point
		leg_data.paw.rotation.x=.43*arc
