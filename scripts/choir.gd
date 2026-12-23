extends Node3D
const F=preload("res://scripts/forge.gd")
const Metal=preload("res://scripts/enamel.gd")
const Cloisonne=preload("res://shaders/vesperwing.gdshader")
const BOSS_LIFE=[102,96]
const MINION_POISE=[2,2,3,3]
const MINION_LIFE=[16.2,25.2,25.2,21.6]
var boss=false
var flier=false
var cruise=1.267
var hp=3
var maximum=3
var base_x=0.
var stage=0
var spread=0.
var root
var body
var mask
var mat
var halo
var dial
var gem
var prongs=[]
var wings=[]
var braids=[]
var gloves=[]
var lamp
var timer=0.
var born=0.
var state="sleep"
var dir=-1.
var target=0.
var hit=0.
var stun=0.
var collapsed=false
var white_wind=false
var strike_origin=Vector3.ZERO
var strike_age=9.
var strike_power=.0
var strike_side=1.
func can_counter():
	return boss and alive and white_wind and state=="wind" and stun<=.0 and timer<wind_time
var knock=0.
var mode=0
var wind_speed=1.
var swing_speed=1.
var alive=true
var blocked=false
var gravity=0.
var recoil=.0
var strain=.0
var physical=.0
var size_factor=1.
var flight=.0
var release=.0
var bracket=.0
var death=0.
var aim_time=.0
var enraged=0.
var phase=1
var radiance=.0
var fold=.0
var ascend=.0
var fracture=.0
var vanishing=.0
var diadem
var plumes=[]
var turn=0
var wind_time=.73
var recovery=.79
var goal_y=.0
var wave_id=0
var ward=0
var hunting=false
var second_bite=false
var aid=.0
var responding=false
var poise_left=.0
var stun_cap=0
var resolve=0
var counter=.0
var alarm=.0
var staggered=false
var threat=.0
var touched=false
var combo=.0
var delay=.0
func switch_state(next):
	white_wind=false;collapsed=false
	state=next
	timer=.0
func cadence():
	return clampf(timer/wind_time,.0,1.)
func supports():
	return [-4.38,-2.19,.0,2.19,4.38] if phase==2 else [-2.36,.0,2.36]
func fan_angles():
	return ([-.887,.0,.838] if phase==1 else [-1.179,-.378,.399,1.31]) if boss else ([.0,.743] if stage in [1,3] else [.0])
func build_regalia():
	# Two independent shoulder sockets, with high pennons and curved lower
	# vanes. The original black mantle is kept between the new two tiers.
	for f in [-1.,1.]:
		var sails=[]
		for lower in 2:
			var pivot=F.joint(root,p(f*.16,.36 if lower==0 else -.012,-.57))
			sails.append(pivot)
			var mesh=Metal.new()
			for j in 8:
				var x=j/7.
				var start=p(f*(.12+.37*x),.173*x,-.087*x)
				var tip=p(f*(1.01+2.139*x+.114*cos(j*4.512)),1.721+.104*sin(j*5.462)+.671*sin(x*PI*.933)-1.207*x*x,-.419+.263*x)
				var bend=p(f*(.76+1.93*x),1.092-.364*x,.118-.24*x)
				var base=p(f*(.186+.647*x),.813-.176*x,.163)
				if lower:
					start=p(f*(.13+.023*x),.104*x,-.077*x)
					tip=p(f*(1.04+1.753*x+.231*sin(j*2.82)),-1.159+.139*cos(j*2.341)-.673*sin(x*PI)+.963*x,-.74+.397*x)
					bend=p(tip.x*.693,-.503-.913*(1.-x),.08)
					base=p(f*(.053+.833*x),-.348-.084*x,.057)
				mesh.petal([start,base,bend,tip],.186 if lower else .204,15,x,f,.11,22)
				if j==2 or j==5 or j==7:
					var c=tip+p(f*(.141+.297*x),-.345 if lower else .183,-.196)
					mesh.petal([tip.lerp(bend,.4),tip,tip.lerp(c,.389),c],.032,16,x,f,.063,15)
				if j==4:
					var jewel=base.bezier_interpolate(bend,bend,tip,.17)
					mesh.gem(jewel+p(.0,.0,.087),p(.062,.107,.049),5)
			shell(pivot,mesh)
			pivot.visible=false
		plumes.append(sails)
	diadem=F.joint(mask,p(0,.12,-.058))
	var crown=Metal.new()
	for j in range(-3,4):
		var t=j/3.
		var a=p(t*.254,.097,.119-.17*t*t)
		var b=p(t*.412,.51+.357*(1.-absf(t))+.19*float(j%2==0),-.144)
		crown.petal([a,a+p(.0,.127,.021),b-p(.0,.194,.047),b],.076,16,absf(t),1.,.023)
		crown.gem(b,p(.02,.054,.029),5)
	shell(diadem,crown)
	diadem.visible=false
func vestments(t,flap,dx):
	var k=clampf(radiance,.0,1.)
	var flinch=clampf(stun/.38,.0,1.)
	var h=fold
	var falls=vanishing
	root.scale=Vector3.ONE*size_factor*(1.+.093*k-.058*h-.175*falls)
	root.rotation.z+=.036*sin(t*7.7)*fracture
	halo.rotation.z=.437*k*sin(t*.74)-h*2.52-falls*1.47
	halo.scale*=1.+.362*k+.134*ascend+.691*falls
	mask.rotation.x+=h*.421-ascend*.412+flinch*.318+.74*falls
	body.rotation.x+=.571*h-.256*ascend+.671*flinch+.284*falls
	gem.scale*=1.+h*.233+.479*fracture
	diadem.visible=k>.018
	diadem.scale=Vector3.ONE*maxf(.001,k)
	var crossing=windup_pose()
	for i in 2:
		var f=2.*i-1.
		var a=wings[i]
		a[0].rotation.y+=f*(h*1.621+k*.121+.37*flinch)
		a[0].rotation.z+=f*(.316*ascend-.224*k-.632*flinch+.713*falls)
		a[1].rotation.z+=f*(-.678*h+.131*k)
		a[2].rotation.z+=f*(.387*k-.69*ascend-.452*h)
		var arm=gloves[i]
		if mode==3:
			arm[0].rotation.z+=f*(.924 if f==dx else -.316)*crossing
			arm[1].rotation.y-=f*crossing*1.671
		elif mode==4:
			arm[0].rotation.z+=f*crossing*1.127
			arm[0].rotation.y+=f*crossing*.511
		arm[0].rotation.z+=f*(.759*h+1.763*ascend-.537*falls-.41*flinch)
		arm[1].rotation.y-=f*(1.261*h-.387*ascend)
		for j in 2:
			var wing=plumes[i][j]
			var grow=smoothstep(.149*j,.76+.19*j,k)
			wing.visible=grow>.012
			wing.scale=p(.116+.884*grow,.103+.897*grow,.376+.624*grow)
			var lag=sin(flight*.786-.83*j)
			var opened=(.198+.129*lag-.252*spread if j==0 else -.198-.084*flap+.062*spread)
			var breath=.27*sin(flight*.63-.812*j+.67*f)
			wing.rotation=p(.12*lag+.067*breath,f*(.157+.236*lag+1.09*(1.-grow)+breath*.273),f*(opened-.136*flinch-.541*falls+breath*.48))
func windup_pose():
	if state=="wind":return smoothstep(.0,.64,cadence())
	if state=="sweep" or state=="fall":return 1.-smoothstep(.15,.72,timer)
	return .0

func p(x,y,z):return Vector3(x,y,z)
# Tag the actual moving mesh, independent of its screen position or distance to the face.
enum StrikePart { NONE, BREASTPLATE, CRYSTAL, PAULDRON, BRACER, TALONS, CREST }
func shell(j,q,part=StrikePart.NONE):
	var o=F.put(j,q.mesh(),mat)
	o.extra_cull_margin=.48
	if boss and part!=StrikePart.NONE:
		o.set_instance_shader_parameter("answer_part",float(part))
	return o
# The meter uses the same units on both bosses. I and reflected mechanisms
# still break through directly, regardless of the remaining meter.
const BOSS_RESOLVE_FACTOR=4.5
func set_resolve(base_points):
	stun_cap=base_points*BOSS_RESOLVE_FACTOR if boss else base_points
	resolve=stun_cap

func setup(x,id,large):
	base_x=x
	stage=id
	boss=large
	flier=not boss and id in [0,1,2]
	cruise=4.81 if id==0 else 3.378 if id==1 else 3.511
	maximum=BOSS_LIFE[0] if boss else MINION_LIFE[id]
	ward=1 if not boss and id==3 else 0
	set_resolve(12 if boss else MINION_POISE[id])
	hp=maximum
	name="Evensong"+str(id)
	var dyes=[["303646","753649","d08379"],["414059","673856","c78499"],["294452","3e666d","86c3c4"],["49394a","76414a","d99771"],["332f48","662d42","db867b"]]
	var d=dyes[4 if boss else posmod(id,4)]
	mat=F.shader(Cloisonne,{"boss":boss,"enamel":Color(d[0]),"silk":Color(d[1]),"sheen":Color(d[2]),"mote":preload("res://prints/grain.png")})
	root=F.joint(self)
	size_factor=1.24 if boss else (.902+.049*id)
	root.scale=Vector3.ONE*size_factor
	root.rotation.y=-.41
	body=F.joint(root)
	halo=F.joint(root,p(0,.397 if boss else .164,-.38))
	dial=F.joint(halo)
	mask=F.joint(body,p(0,.62 if boss else .38,0.))
	gem=F.joint(body,p(0,.027,.256 if boss else .22))
	make_shell()
	make_mask()
	nimbus()
	make_halo()
	make_gem()
	for f in [-1,1]:
		if boss:
			feathers(f)
			arms(f)
		else:glass(f)
		ribbons(f)
	if boss:build_regalia()
	lamp=F.lamp(self,p(0,.0,.54),Color(d[2]),.0,2.86 if boss else 1.76)
func make_gem():
	var a=Metal.new()
	a.gem(p(0,0,.01),p(.121,.188,.077),4,.0,20,10)
	a.gem(p(0,0,.055),p(.093,.158,.062),5,.0,24,12)
	for f in [-1,1]:
		a.curl([p(0.,.225,.0),p(.191*f,.085,.069),p(.167*f,-.13,.094),p(0.,-.226,.0)],.017,.012,1,14,.004)
		a.curl([p(.061*f,.18,.03),p(.048*f,.08,.125),p(.068*f,-.11,.14),p(0.,-.18,.09)],.011,.005,6,11)
	a.jewel(p(.0,.0,.128),.029,.089,.013,7)
	a.jewel(p(.0,.19,.061),.043,.073,.022,1)
	a.jewel(p(.0,-.236,.067),.038,.068,.032,1)
	shell(gem,a,StrikePart.CRYSTAL)
func make_shell():
	var a=Metal.new()
	a.vessel([[-.381,.023,.028,0,-.02],[-.236,.177,.151,0.,0.],[-.071,.202,.193,0.,0.],[.096,.287,.207,0,0],[.224,.292,.159,0,0],[.388,.129,.114,0,0]],0,9,.043)
	if boss:
		a.vessel([[-1.344,.471,.434,0,-.134],[-1.31,.493,.461,0,-.119],[-1.204,.469,.442,0,-.106],[-1.179,.467,.439,0,-.094],[-1.01,.383,.396,0,-.061],[-.811,.355,.346,0,-.007],[-.583,.324,.297,0,0],[-.39,.237,.218,0,0],[-.268,.217,.174,0,0],[-.193,.193,.16,0,0]],13,10,.09,64)
		a.vessel([[-1.173,.535,.499,0,-.071],[-1.068,.524,.453,0,-.078],[-.947,.432,.396,0,-.073],[-.774,.394,.382,0,-.07],[-.613,.345,.329,0,-.055],[-.356,.254,.219,0,0],[-.28,.212,.192,0,0]],12,10,.11,64)
		a.vessel([[-.374,.271,.239,0.,-.02],[-.281,.203,.207,0.,0.],[-.13,.179,.183,0.,0.]],1,8,.059)
		for j in 5:
			a.jewel(p(0.,-.291-.169*j,.248+j*.043),.073-.006*j,.14,.046,1)
			a.jewel(p(.0,-.283-.169*j,.296+j*.043),.03,.069,.017,5 if j==0 else 4)
		for i in 12:
			var q=TAU*i/12.
			var u=p(sin(q),0,cos(q))
			var h=.85+.29*absf(u.x)
			a.petal([u*.154,u*.282+p(0,-.29,0),u*.577+p(.0,-.68,-.103),u*.721+p(.0,-h,-.157)],.16,11,.18,.6,.056,23)
	else:
		a.vessel([[-.57,.088,.11,0,-.126],[-.48,.216,.174,0,-.102],[-.364,.196,.171,0,-.056],[-.231,.146,.152,0.,0.],[-.146,.174,.142,0.,0.]],12,10,.19,40)
		for i in 7:
			var a1=TAU*i/7
			var d=p(sin(a1),.0,cos(a1))
			a.petal([d*.114+p(.0,-.12,0),d*.232+p(.0,-.267,0),d*.26+p(.0,-.543,-.12),d*.211+p(.0,-.687,-.186)],.098,10,.52,.0)
	for f in [-1.,1.]:
		for j in 4:
			var s=1.52 if boss else .951
			var u=j*.047
			a.petal([p(.08*f,.246,.137),p(s*f*(.161+u),.279-u,.261),p(s*f*(.451+u),.312-u,.175),p(s*f*(.367+u),.461-u*3.47,-.069)],.106,11 if boss else 10,.09+j*.103,f,.044,19)
		a.curl([p(0,-.308,.173),p(.163*f,-.307,.245),p(.164*f,.214,.22),p(.365*f,.251,.064)],.021,.034,1,14,.012)
		a.curl([p(.052*f,.163,.231),p(.218*f,.228,.3),p(.299*f,.23,.121),p(.475*f,.38,-.027)],.018,.001,1,10)
		a.curl([p(.14*f,-.05,.19),p(.41*f,.091,.141),p(.324*f,-.164,.121),p(.34*f,-.288,.141)],.044,.004,0)
		a.gem(p(.238*f,.119,.17),p(.051,.066,.057),1)
		a.jewel(p(.228*f,.124,.229),.025,.038,.014,5)
	shell(body,a,StrikePart.BREASTPLATE)
func make_mask():
	var q=Metal.new()
	q.gem(p(0,.019,-.035),p(.256,.268,.231),0,.0,24,14)
	q.vessel([[-.234,.003,.014,0,.215],[-.176,.087,.075,.0,.174],[-.091,.203,.128,.0,.13],[.015,.23,.139,0,.102],[.084,.245,.131,0,.082],[.17,.176,.12,.0,.07],[.203,.07,.076,0,.067],[.208,.01,.02,0,.051]],2,0,.0,48)
	q.jewel(p(.0,.089,.253),.069,.115,.036,1)
	q.jewel(p(0,.073,.292),.034,.062,.021,5)
	q.jewel(p(0,-.148,.257),.021,.107,.022,1)
	for f in [-1,1]:
		var basis=Basis(Vector3.BACK,.328*f)*Basis(Vector3.UP,-.116*f)
		q.gem(p(.115*f,-.029,.213),p(.099,.047,.034),6,.0,23,12,basis)
		q.curl([p(.053*f,-.027,.251),p(.093*f,-.064,.259),p(.15*f,-.018,.229),p(.216*f,.025,.169)],.013,.004,6,8,.024)
		q.curl([p(.061*f,-.052,.269),p(.119*f,-.062,.257),p(.183*f,-.004,.244),p(.188*f,.007,.214)],.005,.006,3,8,.013)
		q.jewel(p(.102*f,-.036,.271),.012,.027,.002,7)
		q.curl([p(.193*f,-.086,.198),p(.248*f,-.064,.16),p(.201*f,.159,.163),p(.025*f,.131,.223)],.006,.014,1,12,.004)
		q.curl([p(.149*f,-.066,.217),p(.157*f,-.113,.219),p(.079*f,-.151,.248),p(.073*f,-.181,.22)],.009,.002,4,8)
		q.gem(p(.238*f,-.051,.027),p(.049,.066,.067),1)
		q.gem(p(.244*f,-.083,.087),p(.034,.051,.04),3)
		q.curl([p(.238*f,-.126,.067),p(.246*f,-.189,.054),p(.296*f,-.213,.082),p(.305*f,-.281,.127)],.009,.004,1)
		q.jewel(p(.302*f,-.294,.131),.026,.046,.024,2)
		if boss:
			q.curl([p(.205*f,.125,.001),p(.448*f,.306,-.043),p(.485*f,.584,-.147),p(.326*f,.79,-.096)],.088,.0,1,15,.044)
			q.curl([p(.177*f,.142,.039),p(.407*f,.31,.024),p(.501*f,.535,-.108),p(.359*f,.73,-.065)],.052,.001,0,12,.039)
			for j in 3:
				var u=.18+j*.112
				q.curl([p((.236+j*.062)*f,u,.009),p(.39*f,u+.029,-.069),p((.638+j*.032)*f,u+.073,-.14),p((.613+j*.012)*f,u+.265,-.012)],.041,.001,1,9,.019)
			for j in 4:
				var x=.054*j+.014
				q.petal([p(x*f,.06,.124),p(.133*f,.16,.214),p(.063*f,.429,.149),p(x*f,.573-.067*j,.117)],.052,1,.51,f)
				q.jewel(p(.76*f*x,.28-j*.015,.219),.024,.059,.03,3)
			for j in 4:
				var a=j*.036+.193
				q.petal([p(.171*f,.18,.0),p(.283*f,.032,.0),p(.371*f,-.304,-.146),p((a+.313)*f,-.97+j*.132,-.156)],.091,10,.82,f,-.09)
		else:
			q.curl([p(.109*f,.13,.051),p(.16*f,.512,.036),p(.421*f,.485,.0),p(.363*f,.63,.0)],.037,.004,1,15)
			q.curl([p(.242*f,.36,.054),p(.391*f,.462,-.017),p(.287*f,.581,.04),p(.424*f,.65,.0)],.049,.002,0,12,.002)
			for j in 5:
				q.petal([p(.103*f,.19,.004),p(.149*f,.25,.087),p(.229*f,.353,.01),p(f*(.28+j*.049),.46-j*.071,-.073)],.055,10,.16,f)
			q.gem(p(.365*f,.634,0),p(.029,.038,.024),5)
	q.jewel(p(0,.331,.241),.048,.154,.046,1)
	q.jewel(p(0,.32,.281),.023,.092,.021,5)
	shell(mask,q)
func make_halo():
	var q=Metal.new()
	var r=.899 if boss else .419
	var count=48 if boss else 16
	for a in [0.,PI]:
		q.tor(Vector3.ZERO,r,a+.057,a+PI-.057,.023 if boss else .013,1,52)
		q.tor(Vector3.ZERO,r*.927,a+.153,a+PI-.153,.007,1,41)
	if boss:
		for j in 12:
			var t=TAU*(j+.5)/12.
			var v=p(cos(t),sin(t),0.)
			q.tor(v*r*.831,.131,t-1.92,t+1.92,.012,1,13)
			q.gem(v*r*.901,p(.034,.034,.028),3)
	for j in count:
		var a=TAU*j/count
		var v=p(cos(a),sin(a),0.)
		var span=.158 if j%4==0 else .037
		q.tube([v*r*.95,v*(r+.021),v*(r+span)],[.008,.019,.001],1)
		if j%4==0:q.gem(v*r,p(.032,.036,.039),5)
	shell(dial,q)
func glass(f):
	var pivot=F.joint(root,p(f*.199,.18,-.114))
	var joint=F.joint(pivot,p(.455*f,.201,.0))
	var tail=F.joint(root,p(f*.144,-.084,-.184))
	wings.append([pivot,joint,tail])
	var a=Metal.new()
	a.curl([p(0,0,0),p(f*.18,.29,.013),p(f*.361,.13,-.01),joint.position],.11,.079,0)
	a.tube([p(.03*f,.057,.07),p(f*.174,.207,.102),p(.319*f,.188,.073),joint.position],.022,1)
	a.gem(joint.position,p(.116,.127,.119),1)
	a.gem(joint.position+p(.0,.0,.101),p(.061,.077,.051),5)
	a.petal([p(.0,.026,.0),p(f*.185,.316,.03),p(f*.291,.477,.009),p(f*.389,.647,.08)],.103,10,.22,f)
	shell(pivot,a)
	var q=Metal.new()
	var profile=[[-.22,-.068,-.159,.0],[.04,.211,-.193,.006],[.341,.436,-.214,.061],[.63,.59,-.231,.052],[.85,.687,-.147,.017],[1.012,.659,-.162,-.026],[1.031,.418,.003,-.077],[1.203,.337,.042,-.116],[1.274,.266,.169,-.171],[1.362,.241,.238,-.232]]
	q.glass_wing(f,profile,8)
	q.curl([p(-.16*f,.034,.0),p(.431*f,.55,.083),p(.968*f,.844,.093),p(1.249*f,.892,-.076)],.028,.002,1,26,.014)
	q.curl([p(.06*f,-.097,.0),p(.387*f,-.086,.186),p(.67*f,-.09,.081),p(1.13*f,.077,-.118)],.011,.005,1,13)
	for a1 in profile.slice(3,8):
		q.gem(p(a1[0]*f,a1[2],a1[3]),p(.022,.033,.024),1)
	for j in 3:
		q.petal([p(.05*f,.021,.01),p(.125*f,.19,.062),p(.28*f,.33,.101),p(.319*f,.545-.108*j,.13)],.078,10,.51-.17*j,f)
	shell(joint,q)
	var k=Metal.new()
	k.glass_wing(f,[[0,.141,.05,0],[.25,.16,-.216,.062],[.54,.281,-.5,.014],[.73,.314,-.526,-.026],[.826,.27,-.63,-.021],[.983,.261,-.428,-.063],[1.186,.212,-.337,-.113],[1.281,.101,-.167,-.113],[1.21,.057,.05,-.168]],9)
	k.curl([p(f*.71,-.334,-.014),p(.95*f,-.554,-.04),p(.42*f,-1.167,-.19),p(.95*f,-1.304,-.223)],.101,.001,4,24,.024)
	k.curl([p(f*.71,-.31,.054),p(.98*f,-.554,.014),p(.44*f,-1.167,-.17),p(.95*f,-1.304,-.219)],.029,.002,1,24,.002)
	k.petal([p(.176*f,.061,.091),p(.312*f,-.424,.169),p(1.25*f,-.344,.046),p(1.484*f,-.193,-.163)],.111,10,.14,f)
	shell(tail,k)
func feathers(f):
	var pivot=F.joint(root,p(.309*f,.216,-.146))
	var joint=F.joint(pivot,p(.731*f,.312,-.05))
	var tail=F.joint(root,p(.205*f,-.071,-.28))
	wings.append([pivot,joint,tail])
	var a=Metal.new()
	a.curl([p(.0,.0,.0),p(.29*f,.126,.033),p(.51*f,.192,.045),joint.position],.144,.124,0)
	a.curl([p(.0,.12,.121),p(.165*f,.289,.083),p(.56*f,.201,.137),joint.position+p(0,.091,.119)],.023,.033,1)
	for j in range(6,-1,-1):
		var v=float(j)/6.
		var d=v*.63
		var start=p(d*f,d*.43,.073-.063*v)
		a.petal([start,start+p(.07*f,-.24,-.044),p((.33+d)*f,-.232,-.056),p(f*(.561+d),-.653+.371*v,.0)],.161,10,.039+.23*v,f,.03)
	inlay(a,f,joint.position)
	a.gem(joint.position,p(.173,.166,.149),1)
	a.gem(joint.position+p(.0,.0,.119),p(.117,.12,.081),0)
	a.gem(joint.position+p(.0,.0,.188),p(.052,.073,.038),5)
	for j in 4:
		var u=j*.17
		a.petal([p(u*f,.0,.19),p(f*(.153+u),.41,.15),p(f*(.302+u),.46,.053),p(f*(.261+u),.691+.093*j,-.064)],.113,10,.76+u*.22,f)
	shell(pivot,a,StrikePart.CREST)
	var q=Metal.new()
	for j in range(10,-1,-1):
		var v=j/10.
		var twist=pow(v,1.33)
		var u=f*(1.083+.421*sin(PI*v)-.161*twist)
		var h=1.243-2.09*v
		var base=p(f*(.038+.18*twist),.01-.213*v,.081-.126*v)
		var end=p(u,h,-.33*twist+.077*sin(v*7.5))
		q.petal([base,base+p(f*.47,.17-.31*v,.07),end+p(-f*.354,-.397+.54*v,-.031),end],.15-.047*twist,10,.12 if j%3 else .531,f,.11,25)
		if j<8:
			q.petal([base+p(.0,.0,.045),base+p(.27*f,-.034,.054),p(f*.431,.38-.092*j,.161),p(f*(.54+.383*v),.69-1.84*v,.171-.193*v)],.124,10,.084+.24*v,f)
	q.curl([p(.0,.069,.153),p(f*.55,.18,.224),p(f*.63,.774,.07),p(f*.839,1.121,-.019)],.085,.002,1,13,.019)
	q.curl([p(.028*f,.035,.104),p(f*.507,.185,.264),p(f*.803,.517,.146),p(f*.983,1.103,.029)],.044,.003,0,12,.047)
	for j in 5:
		var start=p((.091+j*.096)*f,.098+j*.066,.211)
		q.petal([start,start+p(.216*f,.016,.02),start+p(.181*f,.16,-.014),start+p(.25*f,.366,-.115)],.063,1,.0,f)
	shell(joint,q)
	var c=Metal.new()
	for j in 7:
		var v=j/6.
		var start=p((.05+.21*v)*f,0.,.0)
		var end=p(f*(.84+.96*v),-1.16+.916*v,-.16-.13*v)
		c.petal([start,p(.497*f,-.16,.017),p(.962*f,-.26-.41*(1.-v),-.178),end],.15,10,.423+.12*v,f,.095,21)
		if j%2==0:c.curl([end,end+p(.009,-.137,.031),end+p(.026,-.156,.061),end+p(.016,-.379,.104)],.012,.004,1)
	shell(tail,c)
func arms(f):
	var shoulder=F.joint(body,p(f*.316,.21,.079))
	var elbow=F.joint(shoulder,p(.413*f,-.031,.019))
	var hand=F.joint(elbow,p(.401*f,-.021,.031))
	gloves.append([shoulder,elbow,hand])
	var a=Metal.new()
	a.tube([Vector3.ZERO,p(f*.132,-.018,0.),p(f*.285,-.007,.0),elbow.position],[.079,.143,.059,.043],0,12)
	a.gem(elbow.position,p(.078,.078,.077),1)
	a.petal([p(.0,.001,.012),p(.167*f,.117,.075),p(.26*f,.13,.081),p(.337*f,.12,.012)],.126,10,.74,f)
	a.curl([p(.0,.046,.092),p(.143*f,.112,.134),p(.303*f,.092,.112),p(.29*f,-.165,.061)],.031,.003,1)
	shell(shoulder,a,StrikePart.PAULDRON)
	var b=Metal.new()
	b.tube([Vector3.ZERO,p(.094*f,.0,.0),p(.236*f,.0,.038),p(.299*f,.0,.0),hand.position],[.042,.075,.097,.081,.042],2,11)
	b.tube([p(.24*f,.0,.02),p(.28*f,.0,.012),p(.314*f,.0,.012),p(.333*f,.0,.012)],[.102,.104,.077,.081],1,14)
	b.curl([p(.079*f,.0,.068),p(.18*f,.0,.097),p(.201*f,.0,.126),p(.312*f,.0,.091)],.021,.016,0)
	b.jewel(p(.241*f,.0,.137),.069,.046,.021,3)
	for j in 2:b.petal([p(.04*f,.0,.0),p(.168*f,-.06,.02),p(.423*f,-.046,-.018),p(.334*f,-.53+j*.22,-.097)],.131,10,.11+.31*j,f)
	shell(elbow,b,StrikePart.BRACER)
	var c=Metal.new()
	c.gem(Vector3.ZERO,p(.098,.051,.057),0)
	for j in 4:
		var u=(1.5-j)*.037
		c.curl([p(f*.019,u*.49,.0),p(f*.148,u,.072),p(f*(.222-.006*j),u*1.37,.031),p(f*(.184-.013*j),u*1.59,-.012)],.021,.004,2 if j else 1,8)
	c.curl([p(.0,.0,.0),p(.083*f,.128,.0),p(.201*f,.136,.011),p(.161*f,.093,.012)],.028,.002,1)
	shell(hand,c,StrikePart.TALONS)
func ribbons(f):
	var pin=F.joint(body,p(.168*f,-.163,-.075))
	var s=1.61 if boss else 1.
	for j in 5:
		var m=F.joint(pin,Vector3.ZERO if j==0 else p(0.,-s*.159,.0))
		braids.append(m)
		var a=Metal.new()
		a.tube([p(.0,.013,.0),p(.0,-s*.071,.0),p(.0,-s*.163,.0)],[.017,.014,.011],1,6)
		a.gem(p(.0,-s*.11,0),p(.023,.032,.027),1 if j%2 else 4)
		if j==4:
			a.jewel(p(.0,-s*.198,.0),.057,.124,.041,1)
			a.jewel(p(.0,-s*.197,.038),.037,.091,.021,5)
		shell(m,a)
		pin=m
func animate(t,dt):
	strike_age+=dt
	var rage=radiance if boss else .0
	var wind=state=="wind" or state=="chant"
	var dash=state=="dive"
	var recovering=state=="recover"
	flight+=dt*(4.02+.94*rage+stage*.166)
	enraged=lerpf(enraged,rage,1.-exp(-dt*3.3))
	var flap=sin(flight+stage*2.24)
	spread=move_toward(spread,1. if wind else (-.91 if dash else .0),dt*5.1)
	var winding=smoothstep(.0,wind_time,timer) if wind else .0
	if state=="chant":
		winding=smoothstep(.0,.686,timer)*(1.-smoothstep(2.571 if mode==5 else 2.812,3.139 if mode==5 else 3.318,timer))
	strain=move_toward(strain,winding,dt*9.3)
	var release_rate=swing_speed if boss and recovering and mode in [1,2] else 1.
	release=move_toward(release,(1.-smoothstep(.11,.431,timer*release_rate)) if recovering or state in ["sweep","fall"] else 0.,dt*17.*release_rate)
	hit=move_toward(hit,0.,dt*6.34)
	recoil=lerpf(recoil,hit,1.-exp(-dt*23.))
	var dx=dir if absf(dir)>.1 else -1.
	root.rotation.y=lerp_angle(root.rotation.y,dx*(.423+spread*.184),1.-exp(-dt*7.6))
	root.rotation.z=lerpf(root.rotation.z,dx*(recoil*.468-strain*.118-.113*release)+.037*flap,1.-exp(-dt*11.74))
	root.rotation.x=lerpf(root.rotation.x,.046+(1.042 if dash else 0.)-.147*spread+.051*flap,1.-exp(-dt*9.29))
	dial.rotation.z=t*(.184+enraged*.187)+TAU*enraged*.18
	halo.rotation.y=-root.rotation.y*.78
	halo.scale=Vector3.ONE*(1.+.113*strain+.033*sin(2.74*t))
	body.rotation.z=.0
	body.rotation.x=.073*flap+.16*release+.231*recoil
	mask.rotation=Vector3(.084*cos(flight*.75)-strain*.241+release*.211+recoil*.176,.186*dx+.11*sin(flight*.73),-.04*flap-.109*dx)
	gem.scale=Vector3.ONE*(1.+.044*sin(t*8.)+.174*strain-.078*release)
	for i in 2:
		var f=i*2.-1.
		var a=wings[i]
		var lower=sin(flight-.713+stage*2.24)
		a[0].rotation=Vector3(.164*flap,f*(.227+.489*flap-.627*spread-.178*release),f*(.431*flap+.416*spread-.096-.119*release))
		a[1].rotation=Vector3(.14*lower,f*(.197+.414*lower-.17*spread),f*(.206*lower+.149*spread-.19*release))
		a[2].rotation=Vector3(.133*flap,f*(.14+.37*lower-.28*spread),f*(-.107+.167*lower-.258*spread+.129*release))
		for k in 5:
			var pin=braids[5*i+k]
			pin.rotation=Vector3(.133*sin(t*5.-k*.76)+(.61 if k==0 else .0),.01,f*((.399 if k==0 else -.049)+.087*sin(t*3.9-k*.91)+.061*spread))
		if boss:
			var arm=gloves[i]
			var raise1=.47 if mode==1 else (1.19 if mode==2 else -.31)
			arm[0].rotation=Vector3(.051,-f*(.296+.513*release+.36*strain),f*(-1.02+.136*flap+strain*(1.04+raise1)-release*.37))
			arm[1].rotation=Vector3(.19,-f*.63,f*(.668+.821*strain-.51*release))
			arm[2].rotation=Vector3(1.42*strain,.24*flap,f*(-.33+.653*strain))
	if boss:
		vestments(t,flap,dx)
		if state=="chant":conduct(dx)
		if collapsed and stun>.0:
			var down=smoothstep(.0,.147,stun)*(1.-smoothstep(.0,.163,stun-1.82))
			var disarm=1.-smoothstep(1.71,2.01,2.-stun+1.71)
			var caught=1 if strike_side>0 else 0
			gloves[caught][0].rotation.z+=strike_side*1.03*disarm
			gloves[caught][1].rotation.x-=.5*disarm
			body.rotation.z-=.304*disarm*strike_side
			mask.rotation.x+=down*.39-.409*disarm
			body.rotation.x+=.232*down
			halo.rotation.y+=down*.34
			for i in 2:
				var d=(i*2.-1.)*down
				wings[i][0].rotation.z-=d*.56
				wings[i][1].rotation.z-=d*.35
				gloves[i][0].rotation.z-=d*.41
	# Hit displacement is local to the rig. Do not push the gameplay hitbox a second time.
	var rebound=exp(-strike_age*16.8)*sin(minf(strike_age,.194)*34.)
	root.position.x=strike_side*strike_power*rebound*(.15 if boss else .24)
	body.rotation.x+=strike_power*.209*rebound
	mask.rotation.z-=strike_side*strike_power*.327*rebound
	mat.set_shader_parameter("blow",Vector4(strike_origin.x,strike_origin.y,strike_age,strike_power))
	mat.set_shader_parameter("silenced",minf(1.,stun*5.) if collapsed else .0)
	if not alive:
		death=clampf(timer/.722,0.,1.)
		root.scale=Vector3.ONE*size_factor*(1.-.311*death)
		root.rotation.y+=death*.099
		root.position.y=death*.24
		visible=death<.879
	lamp.light_energy=(.078+hit*1.34+strain*1.105)*(1.-death)
	mat.set_shader_parameter("time",t)
	mat.set_shader_parameter("pulse",sin(t*7.11)*.5+.5)
	mat.set_shader_parameter("wound",hit*.654)
	mat.set_shader_parameter("gather",strain)
	mat.set_shader_parameter("rage",enraged)
	mat.set_shader_parameter("dying",maxf(death,vanishing))
	mat.set_shader_parameter("fracture",fracture)
	mat.set_shader_parameter("transforming",ascend)
	mat.set_shader_parameter("ward",float(ward>0))
func conduct(dx):
	var s=timer
	var alpha=smoothstep(.0,.411,s)
	if mode==5:
		var sweep=cos((s-1.009)*PI)
		var pull=alpha*(1.-smoothstep(2.733,3.164,s))
		var delta=dx*pull*sweep
		dial.rotation.z+=pull*sweep*1.831
		halo.rotation.z-=delta*.726
		mask.rotation.y+=delta*.251
		body.rotation.x+=pull*(.241-.21*sweep)
		for i in 2:
			var sig=2.*i-1.
			var arm=gloves[i]
			var k=pull if dx==sig else pull*.456
			arm[0].rotation.z+=sig*(1.504+.741*sweep)*k
			arm[0].rotation.y-=sig*(.677-.781*sweep)*k
			arm[1].rotation.z-=sig*(1.572-.531*sweep)*k
			arm[2].rotation.y+=sig*k*1.12
			wings[i][0].rotation.z+=sig*k*.567*sweep
	else:
		var rise=alpha*(1.-smoothstep(2.837,3.244,s))
		var plunge=smoothstep(2.827,3.29,s)*(1.-smoothstep(3.471,3.997,s))
		var rhythm=.5-.5*cos((s-1.177)*TAU*2.)
		var count=rise*smoothstep(1.193,1.516,s)*rhythm
		halo.rotation.z-=rise*TAU*smoothstep(.0,2.714,s)
		body.rotation.x+=.419*plunge-.201*rise
		mask.rotation.x-=.223*rise
		for i in 2:
			var sig=2.*i-1.
			var arm=gloves[i]
			var response=cos(s*TAU+sig*1.514)
			arm[0].rotation.z+=sig*(1.446*rise-.887*count-.876*plunge)
			arm[0].rotation.y-=sig*(rise*.84+.733*plunge+.614*count*response)
			arm[1].rotation.z-=sig*(rise*1.298+.461*count)
			arm[1].rotation.y+=sig*rise*.45*response
			wings[i][0].rotation.z+=sig*(.641*rise-.393*count-1.014*plunge)
			wings[i][0].rotation.y+=sig*plunge*1.67
			for j in 2:
				plumes[i][j].rotation.z+=sig*(count*.191+rise*.238-j*.281*plunge)
func focus(i=0):
	if boss and gloves.size()==2 and state=="wind":return gloves[i][2].to_global(p(-.067 if i==0 else .067,.0,.038))
	return gem.global_position

# Reverse side of the mask, mantle and hinges. The wing root can fold all
# the way past side profile during a charge, so the caps are modeled too.
func nimbus():
	var q=Metal.new()
	for i in 9:
		var a=lerpf(-1.422,1.422,i/8.)
		var n=p(sin(a),.0,-cos(a))
		var v=n.cross(Vector3.UP)
		var pt=Vector3.UP*.275
		var crest=[pt,n*.176+Vector3.UP*.268,n*.301+Vector3.UP*.149,n*.244+Vector3.UP*.021]
		q.curl(crest,.011,.009,1,9,.0)
		q.gem(n*.215+Vector3.UP*.193,p(.021,.021,.021),1)
		var end=n*(.273-.029*absf(sin(a)))+Vector3.DOWN*(.367+.078*cos(a*3.))
		var base=n*.192+Vector3.UP*.148
		q.petal([base,base+n*.163+v*.007,n*.282+v*.119-Vector3.UP*.14,end],.077,10,.156+(i%3)*.182,1. if a>0. else -1.,.036)
		if i%2==0:
			q.curl([n*.286,n*.28+v*.053+Vector3.DOWN*.19,end+v*.098,end],.009,.004,1,9,.004)
	for f in [-1.,1.]:
		q.curl([p(.0,.128,-.251),p(.127*f,.146,-.281),p(.232*f,.093,-.212),p(.246*f,.01,-.056)],.016,.008,1)
		q.curl([p(.0,-.059,-.282),p(.133*f,.069,-.31),p(.196*f,.011,-.224),p(.092*f,-.14,-.238)],.011,.006,1)
		q.curl([p(.034*f,.013,-.306),p(.101*f,.084,-.324),p(.18*f,.014,-.261),p(.105*f,-.023,-.293)],.008,.005,1)
	q.tor(p(.0,.025,-.306),.079,.0,TAU,.014,1,24,6,1.62)
	q.jewel(p(.0,.025,-.33),.051,.104,-.033,4)
	q.jewel(p(.0,.027,-.356),.03,.081,-.013,5)
	q.gem(p(.0,-.138,-.281),p(.022,.036,.027),1)
	shell(mask,q)
	var a=Metal.new()
	for f in [-1.,1.]:
		for j in 5:
			var u=j/4.
			var pt=p(f*(.147+.1*u),.29-.124*u,-.037)
			var end=p(f*(.52-.389*u),.061-.562*u,-.298-.091*u)
			var curve=[pt,p(.431*f,.291-.21*u,-.226),p(.32*f,.032-.239*u,-.433),end]
			a.petal(curve,.092,10,.9 if j<2 else .182*f,f,.063)
			a.curl([pt,curve[1]+Vector3.FORWARD*.052,curve[2]+Vector3.FORWARD*.052,end],.009,.003,1)
		a.curl([p(.29*f,.239,-.129),p(.213*f,.243,-.334),p(.174*f,-.036,-.392),p(.007*f,-.11,-.381)],.025,.012,1,12)
		a.curl([p(.171*f,.146,-.341),p(.157*f,.014,-.398),p(.014*f,-.094,-.424),p(.094*f,-.241,-.34)],.01,.005,1)
	for j in (6 if boss else 3):
		a.jewel(p(.0,.044-j*.137,-.384-j*.017),.081-j*.007,.115,-.034,1)
		a.jewel(p(.0,.044-j*.137,-.429-j*.017),.044-j*.004,.079,-.029,5 if j==0 else 4)
	shell(body,a)
func inlay(q,f,pivot):
	var center=pivot+p(.0,.0,-.171)
	q.tor(center,.129,.0,TAU,.013,1,28,5)
	q.gem(center,p(.123,.123,.069),0)
	q.jewel(center+p(0,.0,-.075),.074,.134,-.023,1)
	q.jewel(center+p(0,.0,-.098),.037,.089,-.021,5)
	for i in 7:
		var a=TAU*i/7.
		q.gem(center+p(.13*cos(a),.13*sin(a),-.012),p(.023,.023,.02),1)
	for j in 6:
		var s=float(j)/6.
		var start=p(f*(.064+.56*s),.29*s,-.111)
		var end=start+p(.19*f,.033,-.021)
		q.curl([start,start+p(.017*f,.12,-.071),end+p(.017*f,.091,-.054),end],.009,.006,1,8)
		q.petal([start,start+p(.064*f,-.024,-.085),end+p(.072*f,-.132,-.049),end+p(.034*f,-.251,-.073)],.085,10,.234+.5*s,f,.024)
