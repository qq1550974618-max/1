extends "res://scripts/foil.gd"
const F=preload("res://scripts/forge.gd")
const Aria=preload("res://scripts/aria.gd")
var silk=preload("res://scripts/brocade.gd").new()
var clock_veil=.0
var moon_disk=preload("res://scripts/eclipse_dial.gd").new()
var prop=preload("res://scripts/chantilly.gd").new()
var flock=preload("res://scripts/papillon.gd").new()
var veil
var backdrop
var sun=.0
var dial=.0
var sheet=false
var now=.0
var skyblue=Color(.101,.786,1.3)
var lavender=Color(.504,.32,1.1)
var wine=Color(.921,.021,.118)
var softgold=Color(1.33,.843,.412)
var milk=Color(1.29,1.56,1.64)
var violet=Color(.559,.17,1.11)
func _ready():
	super()
	material_override.render_priority=22
	layers=2
	add_child(flock)
	add_child(silk);add_child(prop)
	add_child(moon_disk)
	silk.material_override.render_priority=11
	var paper=QuadMesh.new()
	paper.size=Vector2.ONE
	veil=F.shader(preload("res://shaders/celestial.gdshader"),{"noise_tex":preload("res://prints/grain.png")})
	veil.render_priority=-18
	backdrop=F.put(self,paper,veil)
	backdrop.layers=2
	backdrop.visible=false
func gate(t,a,b,c,d):return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))
func rand01(i):return fposmod(sin(i*17.86+.121)*4621.35841,1.)
func wing(q,r,rot,rhythm,k,red=0.,tilt=0.,grand=.0):
	var basis=Basis(Vector3.BACK,rot)*Basis(Vector3.UP,tilt)
	flock.butterfly(q,basis,r,fposmod(rhythm,1.),k,red,grand)
func veil_view(cam,focus_point,t,opacity,red,direction):
	if opacity<.004:return
	backdrop.visible=true
	var away=(focus_point-cam.position).dot(-cam.basis.z)+3.64
	var height=2.014*tan(deg_to_rad(cam.fov*.5))*away
	backdrop.global_transform=Transform3D(cam.basis.scaled_local(Vector3(height*1.77777778,height,1.)),cam.global_position-cam.basis.z*away)
	veil.set_shader_parameter("phase",t)
	veil.set_shader_parameter("depth",opacity)
	veil.set_shader_parameter("enemy",red)
	veil.set_shader_parameter("orient",direction)
	veil.set_shader_parameter("drift",now*.19)
func lens(cam,look,yaw,pitch,bank,distance,k):
	if k<.00001:return
	var axes=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch)*Basis(Vector3.BACK,bank)
	var pos=look+axes.z*distance
	cam.position=cam.position.lerp(pos,k)
	cam.basis=cam.basis.orthonormalized().slerp(axes,k)
func flourish(cam,g,h,t,sgn):
	# Camera follows a real shoulder, swings under the ascending pose, then
	# offsets across the profile for the beat before the wings open.
	var weight=gate(t,.0,.144,.777,.943)
	var open=smoothstep(.165,.334,t)
	var gliss=smoothstep(.331,.482,t)
	var recoil=smoothstep(.494,.592,t)
	var dive=smoothstep(.612,.757,t)
	var base=h.stem.global_position
	var portrait=h.cranium.global_position
	var cr=gate(t,.067,.147,.168,.256)*.93+.938*gate(t,.374,.477,.49,.563)
	var look=base.lerp(portrait,cr)+Vector3(sgn*(.12-.2*gliss+.24*recoil+.346*dive),.255-.191*cr+.117*open-.12*dive,0.)
	var yaw=sgn*(.74-1.34*open+1.016*gliss-.44*recoil-.16*dive)
	var pitch=-.083+.237*open-.19*gliss+.065*recoil-.164*dive
	var bank=sgn*(.053-.146*open+.186*gliss-.158*recoil+.076*dive)
	var distance=3.041+5.94*open-6.813*gliss+8.94*recoil+2.76*dive
	cam.fov=lerpf(cam.fov,31.47,weight)
	lens(cam,look,yaw,pitch,bank,distance,weight)
func metamorphosis(h,sgn,t,travel,first=null,crossing=false):
	# Cloth comes apart from the shoes up. The leading butterflies arrive
	# on the far side before the last ones have left the old silhouette.
	var center=h.global_position+Vector3.UP*.965
	var place=smoothstep(.127,.846,t)
	var speed=gate(t,.08,.28,.69,.994)
	var root=center-Vector3.RIGHT*sgn*place*travel if first==null else first+Vector3.UP*.965
	for j in 23:
		var r=rand01(j)
		var w=rand01(j+48.)
		var p=rand01(j+192.)
		var f=clampf((t-.078-.13*r)/(.671+.149*w),0.,1.)
		var b=PI*f
		var spread=pow(maxf(.0,sin(b)),.713)
		var phi=TAU*p+f*(1.+w)*3.12
		var y=-.714+1.48*r+spread*(.331+.624*cos(phi))
		var offset=Vector3(sgn*(travel*smoothstep(.0,1.,f)+(.149+.988*spread)*(w-.5)*1.661),y,spread*.937*sin(phi)+.21*(r-.5))
		var pos=root+offset
		var k=gate(f,.0,.149,.803,1.)
		var a=sgn*(-.46+.847*sin(phi)+.51*cos(b))
		var rad=(.079+.139*p)*pow(k,.68)
		wing(pos,rad,a,t*(3.7+2.96*r)+w,k,.012 if crossing else .051+.376*w,.674*sin(2.7*phi))
		if j%2==1:glow(pos,rad*1.83,rad*1.57,skyblue,.081*k)
		if j%3==0:
			var tail=Vector3(-sgn*(.093+.39*r),-.124*cos(phi*1.87),.087)
			thread(pos,pos+tail,.016,skyblue if crossing else lavender,.78*k,.0)
			bead(pos,.018+.012*r,ice,k*.41,a)
	for n in 3:
		var last=root
		for i in 34:
			var u=i/33.
			var q=clampf(t*.99-.65+u*.637,.0,1.)
			var curve=Vector3(travel*sgn*smoothstep(.047,.88,q),.213*sin(TAU*q+.3*n)+n*.207-.34,.541*cos(q*TAU+.796*n))
			var point=root+curve
			if i>0:
				thread(last,point,(.027 if n==1 else .013)*sin(PI*u),skyblue if n==1 else milk if crossing else lavender,.541*speed*pow(sin(PI*u),2.),1.,1.)
			last=point
	bead(h.grip,.153,ice,gate(t,.018,.102,.19,.247),t*1.37)
	for i in 2:
		var foot=root+Vector3(travel*i*sgn,-.945,.0)
		var f=(t-i*.68)/.32
		if f>.0 and f<1.:
			ellipse(foot,.26+.49*f,.26+.56*f,.0,25.,0.,.021,ice,.81*(1.-f),32)
			glow(foot,.716,.156,skyblue,1.-f)
func crossing_flock(g,h,d,t):
	# Cool-white thread and wings stay in the same family as the palm strike.
	var start_at=g.thread_x
	var root=Vector3(start_at,h.position.y+.92,0.)
	var delta=h.position.x-start_at
	var tremor=gate(t,.018,.158,.451,.836)
	var spin=gate(t,.163,.371,.465,.691)
	var vanish=1.-smoothstep(.038,.581,t)
	for i in 22:
		var r=rand01(i+87.)
		var s=rand01(i+.4)
		var a=6.283185*r+4.7*t
		var k=smoothstep(.0,.362+s*.327,t)
		var z=sin(a)*(.834+.43*t)
		var y=(.517+s*.316)*cos(a)*(1.-k*.8)+r*.361
		var p=root+Vector3(delta*(.32+s*.73)+.71*d*t,y,z)
		var power=(1.-k)*(.51+.77*s)
		wing(p,.095+.119*r,.821*sin(a),4.28*t+r,power,r*.055,sin(a))
		thread(p,p+Vector3(-.473*d*s,-y*.292,.0),.012,milk,power,.0,.25)
	var hot=h.grip
	for j in 3:
		var a=root
		for i in 48:
			var u=i/47.
			var v=1.-u
			var q=root.lerp(hot,u)+Vector3(.12*d*v,(.28-j*.247)*v+.514*sin(u*4.+t*3.82+.33*j)*sin(PI*u),.61*sin(5.*u+.78*j))
			if i>0:
				var w=pow(maxf(.0,sin(u*PI)),.511)
				thread(a,q,(.011 if j==1 else .006)*w,milk if j==1 else ice,w*tremor*.37,1.,1.)
				if j==1:thread(a,q,.005*w,white,tremor*.58,1.,1.)
			a=q
	var seal=root+Vector3(delta*.788,.095,.03)
	for sign1 in [-1.,1.]:
		var a=seal
		var b=seal
		for j in 33:
			var r=j/32.
			var p=seal+Vector3((r-.5)*d*(3.98+1.54*spin),sign1*(r-.5)*(.639+1.18*spin),.049)
			var q=p-Vector3(.0,.152*sign1*sin(PI*r),.0)
			if j>0:
				var aa=sin(PI*r)
				patch(a,b,q,p,Color(.33,.739,.94),spin*.214*aa)
				thread(a,p,.012*aa,ice,spin*.6,1.,1.)
			a=p;b=q
	glow(seal,2.46,.308,milk,.103*spin,.174*d)
	bead(seal,.134,milk,spin,.11*d)
	if vanish>.0:
		var p=h.global_position+Vector3.UP*.861
		wing(p,.34+.115*sin(t*15.),d*.37,t*4.,vanish,.025,.163)
		glow(p,.73,.32,ice,vanish*.26)
func dart(g,h,d,t):
	crossing_flock(g,h,d,t)
	# The white silk and the crossing flock share the same wrist.
	var a=Vector3(g.thread_x,h.position.y+.795,.0)
	var tip=h.grip
	var k=gate(t,.0,.131,.586,1.)
	for sig in [-1.,1.]:
		var b=a.lerp(tip,.21)+Vector3(.0,.521*sig,-.224)
		var c=a.lerp(tip,.67)+Vector3(.0,-.39*sig,.324)
		silk.curve(a,b,c,tip,t*.61,1.,.122,k*.54,0,t*1.947)
	for i in 18:
		var u=rand01(i*.148)
		var edge=a.lerp(tip,u)+Vector3(.0,(rand01(i*4.51)-.5)*.823,.17)
		thread(edge,edge+Vector3(d*.41,.039,.0),.014,ice,k*u*.424,.0,.1)
# Retain the V butterfly shot and return camera, without altering the dash.
func covenant(h,cam,t,sgn):
	var heart=h.stem.global_position+Vector3.UP*.24
	var sky=gate(t,.067,.193,.634,.707)
	var wings=gate(t,.224,.361,.635,.698)
	var folded=gate(t,.271,.338,.409,.47)
	var unfold=gate(t,.421,.582,.662,.734)
	var launch=gate(t,.565,.658,.726,.841)
	var top=h.grip
	veil_view(cam,heart,t,sky,.0,sgn)
	var frame=cam.basis
	var nest=heart-frame.z*.942
	var eyes=h.cranium.global_position+Vector3.UP*.024
	var face_axis=(eyes-cam.global_position).normalized()
	var gaze_z=maxf(.1,eyes.distance_to(cam.global_position))
	if wings>.001:
		var radius=(.319+folded*1.91+unfold*3.61)*wings
		var wingbeat=1.-.206*sin(PI*t*3.)-.11*unfold
		flock.butterfly(nest,frame*Basis(Vector3.BACK,.083*sin(t*TAU*3.)),radius,wingbeat,wings,.133+.121*sin(5.*t),1.)
		# Hooked trains follow the trailing wings in counterpoint.
		for side in [-1.,1.]:
			var last=nest
			for i in 40:
				var u=i/39.
				var q=Vector3(side*(.21+u*.867+.17*sin(u*TAU+t*4.)),.236-u*.939+.29*sin(7.*u+t*6.1),.19*sin(6.*u))
				var p=nest+frame*q*radius
				var width=.068*maxf(.0,sin(u*PI))*wings*unfold
				if i>0:
					thread(last,p,width,lavender,unfold*.475,1.,1.)
					thread(last,p,width*.166,softgold,unfold,1.,1.)
				if i%6==3:bead(p,.014*radius,milk,unfold*.671,u+t)
				last=p
	var weave=gate(t,.09,.251,.63,.711)
	var link=gate(t,.031,.112,.166,.274)
	var cradle=h.cranium.global_position+frame*Vector3(-.104*sgn,-.314,.29)
	wing(cradle,.161*link,-.191*sgn,t*8.41,link,.12,.26)
	glow(cradle,.271,.234,skyblue,link*.173)
	var fly=gate(t,.272,.433,.594,.722)
	glow(top,.405,.371,lavender,fly*.16)
	bead(top,.077+.081*launch,milk,fly*.67,.61+t)
	# Gilded elliptical wake through the actor's depth. Curves close at the palm.
	for i in 3:
		var p0=heart
		for j in 68:
			var u=j/67.
			var a=t*7.43+u*5.87+i*2.094
			var rad=(1.57+.246*i+.399*cos(5.*u+5.*t))*(.225+.82*weave+1.11*launch)
			var dis=Vector3(cos(a)*rad,(-1.737+u*3.14)*weave+.199*sin(1.7*a),sin(a)*rad)
			var p=heart+dis
			if j>0:
				var k=pow(maxf(0.,sin(u*PI)),.726)*weave
				# Leave breathing room around the eyes during the camera swing.
				var sight=(p-cam.global_position).normalized()
				var mask=.11+.89*smoothstep(.175,.553,gaze_z*sight.distance_to(face_axis))
				thread(p0,p,k*.034,lavender,.254*k*mask,1.,1.)
				thread(p0,p,k*.011,softgold if i==0 else ice,k*.734*mask,1.,1.)
			if j%11==3 and weave>.13:gem(p,.032,.068,softgold,weave*.689,a*.25)
			p0=p
	for i in 37:
		var j=float(i)
		var r=rand01(91.+j)
		var k=rand01(j+617.)
		var dir=-1. if i%2 else 1.
		var off=clampf((t-.601-r*.091)*5.61,.0,1.)
		var a=t*(5.1+3.1*r)+j*2.399
		var rad=lerpf(.86+r*3.82,.41+.5*r,smoothstep(.152,.47,t))+(1.28+r*2.33)*unfold
		var q=Vector3(rad*cos(a),-2.61+.516*cos(a*1.69)+4.36*k+.38*sin(t*11.),1.13*sin(a)*.919)
		var shift=frame*Vector3(dir*(1.36+8.2*r)*off,(-2.41+2.34*k)*off,1.7*off*k)
		var pos=heart+frame*q+shift
		var power=weave*gate(t,.097+r*.136,.312,.716,.912)*(1.-.96*gate(t,.345,.41,.511,.56))
		if power>.015:
			var amp=.047+.19*pow(r,3.)
			wing(pos,amp*power,a+.5,t*(14.+r*7.1)+k,power,k*.47,.561*sin(a))
			if i%3==1:bead(pos,.024,skyblue,power*.36,a)
	for i in 21:
		var n=i+.0
		var a=TAU*rand01(n+34.)
		var r=(1.47+4.11*rand01(n-16.))*(1.-smoothstep(.0,.234,t))
		var p=cradle+frame*Vector3(cos(a)*r,sin(a)*r,rand01(n)-.35)
		bead(p,.019 if i%3==0 else .009,milk,link*.78,a)
func return_lens(g,cam,h,sec,point,dir):
	var onset=gate(sec,2.067,2.414,5.188,5.872)
	if onset<.00001:return
	var travel=smoothstep(2.522,3.036,sec)
	var orbit=smoothstep(3.073,3.967,sec)
	var bend=smoothstep(3.882,4.481,sec)
	var bloom=smoothstep(4.66,4.97,sec)
	var dist=absf(point.x-h.position.x)
	var opening=h.cranium.global_position+Vector3(-.108*dir,-.334,.0)
	var center=h.position.lerp(point,.552+.126*orbit-.106*bloom)
	center.y=lerpf(h.position.y+.79+h.float_height*.6,point.y,.5)+.298+.59*bend
	center.z=.0
	var wind=gate(sec,4.164,4.588,4.665,4.939)
	var target=opening.lerp(center,travel)
	target+=Vector3(.19*dir*wind,.14*wind,.0)
	var yaw=dir*(-.12+.341*travel-.528*orbit+.246*bend+.101*bloom)
	var pitch=-.073-.217*travel+.331*orbit-.241*bend+.139*bloom
	var roll=dir*(-.115+.219*travel-.227*orbit+.106*bend+.043*bloom)
	var distance=lerpf(3.145,maxf(9.358,6.737+dist*.984),travel)
	distance+=orbit*1.636+bend*1.18+4.51*bloom-2.48*wind
	distance+=sin(sec*6.125)*.117
	for hit in Aria.KISSES:
		var kick=gate(sec,hit-.063,hit,hit+.027,hit+.247)
		distance-=.437*kick
		roll+=dir*kick*.027
	if sec>4.65:
		target+=Vector3(sin(g.f*1.39),.65*cos(g.f*2.26),.0)*g.shake*.584
	cam.fov=lerpf(cam.fov,31.37,onset)
	lens(cam,target,yaw,pitch,roll,distance,onset)
func close_wings(cam,t,dir):
	# Cross the lens with living forewings then clear it for the fan closeup.
	for j in 3:
		var u=clampf((t-2.021-.028*j)/.386,.0,1.)
		var env=gate(u,.0,.245,.714,1.)
		if env<.005:continue
		var v=(u-.5)*2.
		var p=Vector3(v*2.41*dir,1.19*v+(j-1)*.384,-1.682-.347*j)
		var scale=(1.176 if j==1 else .388)*(1.-.35*v*v)
		var basis=cam.basis*Basis(Vector3.BACK,dir*(-.46+.447*v))
		flock.butterfly(cam.to_global(p),basis,scale,fposmod(.79+.61*u,1.),env*.914,.14+j*.131,.958)
func procession(cam,t,hand,point,dir,index):
	var hit=Aria.KISSES[index]
	var a=hit-.472
	var end=hit+.312
	if t<a or t>end+.29:return
	var time=t-a
	var life=gate(t,a,a+.113,hit+.084,end+.286)
	var k=smoothstep(a,hit,t)
	var span=clampf((t-a)/(hit-a),.0,1.65)
	var turn=[1.,-1.,1.][index]
	var cat=hand
	var depth=[.97,-1.422,1.144][index]
	var arc=[1.778,-1.383,1.484][index]
	var distance=maxf(absf(cat.x-point.x),1.66)
	var b=cat+Vector3(dir*(distance*.211+.371),arc,depth)
	var c=point+Vector3(-dir*(distance*.417+.883),arc*.941,-depth*.649)
	if index==2:
		b=cat+Vector3(-dir*.97,1.55,1.332)
		c=point+Vector3(-dir*.328,-1.685,1.677)
	var head=smoothstep(.033,1.,span)
	var tail=smoothstep(.476,1.67,span)
	var dye=[0,4,2][index]
	var hue=[ice,milk,softgold][index]
	var p=cat.bezier_interpolate(b,c,point,head)
	var step=cat.bezier_derivative(b,c,point,head).normalized()
	var angle=atan2(step.y,step.x)-PI*.5
	silk.curve(cat,b,c,point,tail,head,.829,life*.787,dye,t*1.817,cam.basis.z,43)
	silk.curve(cat,b+Vector3(-.11,.392,0.),c+Vector3(.16,.236,.38),point,tail,head,.245,life*.631,3,t*3.43,cam.basis.z,33)
	wing(p,.321*life,angle,t*5.81,life,index*.263,.21*sin(t*18.))
	glow(p,.39,.39,hue,.123*life)
	# A constellation of smaller bodies chases the leading swallowtail.
	for i in 14:
		var v=lerpf(tail,head,rand01(float(i)+.88))
		var prev=cat.bezier_interpolate(b,c,point,v)
		var n=t*6.72+2.399*i
		var rad=(.133+.625*rand01(i*9.2))*sin(v*PI)
		var pos=prev+Vector3(cos(n)*.491,sin(n),cos(n))*rad
		var size=.046+.101*rand01(i*12.77)
		if i%4!=2:wing(pos,size,angle+.652*cos(n),t*6.14+i*.517,life,k*.47,.35)
		else:bead(pos,.037,hue,life,n)
	# A flowing hook carries each impact beyond the target.
	var s=clampf((t-hit+.061)/.289,.0,1.)
	var f=smoothstep(hit+.06,end+.261,t)
	var r1=point+dir*Vector3.RIGHT*2.81+Vector3.UP*turn*1.45
	var r2=point+dir*Vector3.RIGHT*2.37-Vector3.UP*turn*2.47+Vector3.BACK*.73
	var r3=point-dir*Vector3.RIGHT*1.76+Vector3.UP*turn*1.27
	silk.curve(point,r1,r2,r3,f,s,.728,life*.693,dye,t*3.33,cam.basis.z,39)
	if s>.0:
		var tip=point.bezier_interpolate(r1,r2,r3,s)
		wing(tip,.19,t*6.9,t*4.62,life,.671,.5)
func tendril(c,t,sig,j,dir,height):
	var phase=j*TAU/3.
	var rise=smoothstep(3.071+.101*j,3.781+.118*j,t)
	var close=smoothstep(4.174,4.621,t)
	var spring=smoothstep(4.666,5.236,t)
	var release=smoothstep(5.082,5.836,t)
	var amplitude=gate(t,3.081+.089*j,3.824+.103*j,4.961,5.584)*(1.-.466*close)
	if amplitude<.008:return
	var count=53
	var old=c
	var hue=[ice,lavender,softgold][j]
	silk.begin(([0,7,5] if sig>0. else [3,5,1])[j],t*2.226+j*.216)
	for i in count+1:
		var x=i/float(count)
		var u=lerpf(release,rise,x)
		var a=dir*(phase+3.117*u+1.907*t+spring*1.887)+PI*.5*(1.-sig)
		var funnel=1.67+1.083*sin(u*PI*1.37)-close*.872+spring*(3.89-.78*u)
		var d=Vector3(cos(a),.0,sin(a)*.646)
		var v=height*u+.164+.512*sin(5.2*u+t*4.+phase)*sin(x*PI)
		var p=c+d*funnel+Vector3.UP*v
		var k=pow(maxf(0.,sin(x*PI)),.71)
		var r=(.163+.118*spring)*k
		var n=(d*.33+Vector3.UP).normalized()
		silk.pair(p+n*r*.27,p-n*r*.73,x,amplitude*.463)
		if i>0:
			thread(old,p,.014*k,hue,k*amplitude*.465,1.,1.)
		if i==count:wing(p,.205+.049*j,a,t*5.386,amplitude,j*.221,.351*cos(a))
		elif i%8==2:gem(p,.027,.071,hue,k*amplitude,a)
		old=p
func eclipse(cam,h,g,t,dir):
	var point=g.aria.mark
	var floor_y=g.aria.at_land
	var foot=Vector3(point.x,maxf(.0,floor_y)+.042,point.z)
	var core=foot+Vector3.UP*maxf(1.08,point.y-foot.y)
	return_lens(g,cam,h,t,point,dir)
	close_wings(cam,t,dir)
	if h.gesture=="bloom":prop.show_prop(h,t,dir)
	var finger=prop.end_point if prop.visible else h.grip
	var swirl=gate(t,2.198,2.356,2.751,3.166)
	if swirl>.012:
		var edge=lerpf(.084,.411,smoothstep(2.466,2.862,t))
		var butterfly=finger+Vector3.UP*(.12+edge)+cam.basis.x*(-.058+.297*sin(t*11.31))*dir
		wing(butterfly,.078+.071*edge,-.274*dir,t*5.47,swirl,.16,.191)
		gem(finger,.018,.013,softgold,swirl*.471,t*3.)
		for i in 19:
			var r=rand01(i+.67)
			var a=t*(3.74+r*2.89)+i*2.399
			var p=finger+Vector3(.38*cos(a),.539*r-.164+.092*sin(11.*t+r),.34*sin(a))
			gem(p,.006+.021*r,.009,ice,swirl,a)
			if i%4==0:bead(p,.013,softgold,swirl*.435,a)
	for i in 3:procession(cam,t,finger,point,dir,i)
	var high=core.y-foot.y
	var radius=1.02+clampf(absf(point.x-h.position.x)-2.,.0,5.)*.055
	moon_disk.reveal(cam,foot,t,dir,high,radius)
	if t<3.07:return
	var lift=gate(t,3.102,3.944,4.256,4.684)
	var fold=gate(t,3.939,4.559,4.722,4.938)
	var blow=smoothstep(4.69,5.301,t)
	var roar=gate(t,4.689,4.956,5.179,5.868)
	var glide=gate(t,3.096,4.123,4.937,5.841)
	var height=high+1.33+.391*fold+1.7*blow
	for sig in [-1.,1.]:
		for j in [0,2]:tendril(foot,t,sig,j,dir,height)
	# At the downbeat, a pair of scything wings closes over the marked point,
	# then opens from below. Near and far sweeps have different parallax.
	for sig in [-1.,1.]:
		var from=clampf((t-4.726)/.483,.0,1.)
		var to=clampf((t-4.411)/.321,.0,1.)
		var start1=point+Vector3(sig*3.09,2.647,-1.17)
		var elbow=start1+Vector3(sig*2.211,-1.81,.18)
		var arch=point+Vector3(sig*1.41,-2.838,1.036)
		silk.curve(start1,elbow,arch,point,from,to,.892,fold*.614,0 if sig>0. else 7,2.*t,cam.basis.z,49)
		var ascend=clampf((t-4.729)/.358,.0,1.)
		var away=clampf((t-4.919)/.633,.0,1.)
		for j in 3:
			var p=point+Vector3(sig*.471,1.161+j*.057,-.43)
			var q=point+Vector3(sig*(1.931+1.229*j),3.411-.142*j,-.897)
			var r=point+Vector3(sig*(3.963+1.128*j),2.716-j*.841,-1.22)
			silk.curve(point,p,q,r,away,ascend,.823-.179*j,roar*.648,[5,3,1][j],t*3.116,cam.basis.z,31)
		for j in 2:
			var source=foot+Vector3(sig*(.51+blow*3.71),.0,.63*j)
			var a=source+Vector3(sig*1.57,.673+.471*float(j),.434)
			var b=source+Vector3(sig*2.51,.287,.904)
			var end=source+Vector3(sig*3.04,.036,.81)
			silk.curve(source,a,b,end,.0,1.,.27,roar*.55,5,t*2.76)
	var jewel=foot+Vector3(.0,high+.517+.81*blow,-1.947)
	if fold+roar>.011:
		var size=.593*fold+radius*(1.681+2.072*blow)*roar
		flock.butterfly(jewel,cam.basis*Basis(Vector3.BACK,dir*(.121-.171*blow)),size,fposmod(.764+t*1.133,1.),.537*roar+.239*fold,.397+.261*blow,1.)
	glow(core,2.21+1.53*roar,1.917+roar,skyblue,.034*glide)
	bead(point,.34*fold,softgold,fold,t*.73)
	# Droplets spiral in, then release in three depth planes with separate
	# gravity, gold dust and beating, paired wings. No straight light pillars.
	for i in 73:
		var r=rand01(i+11.531)
		var w=rand01(i-16.371)
		var hue=softgold if i%4==0 else ice if i%3==1 else skyblue
		var t0=t-4.714
		var launch=smoothstep(.0,.664+.541*r,t0)
		var a=float(i)*2.399+dir*(t*2.98-2.076*launch)
		var rad=(.341+2.982*r)*(1.-.831*fold)+(.941+6.127*r)*launch
		var offset=Vector3(cos(a),.0,sin(a)*.761)*rad
		var y=(.19+w*(1.681+high))*(1.-fold)+high*fold
		y+=launch*(.931+3.478*w)-2.268*maxf(t0,.0)*maxf(t0,.0)+.147*cos(a*2.84)
		var pos=foot+offset+Vector3.UP*y
		var power=glide*(.444+.369*sin(14.87*t+i))*(.5+.5*r)
		power*=smoothstep(.046,.486,y)
		if i%3==2:
			wing(pos,(.051+.137*w)*(.55+.57*roar+.23*lift),a,t*(4.67+r*2.38)+w,power*.96,r*.64,.32*cos(a))
		elif i%5==0:
			bead(pos,.037+.041*r,hue,power,t+r)
		else:
			var d=Vector3(.047*sin(a),.119*cos(a*2.88),.072*cos(a))
			gem(pos,.022,.081*w,hue,power,a)
			thread(pos,pos+d,.013,hue,power,.0,.13)
	for e in g.aria.vows:
		if e==g.aria.lead or not e.alive:continue
		var u=e.position
		for sig in [-1.,1.]:
			var knot=point.lerp(u,.54)+Vector3(.0,sig*1.31,-1.291)
			silk.curve(point,knot,knot+Vector3.UP*.523,u,.0,1.,.157,glide*.497,0,t*2.+sig)
			for j in 3:
				var v=fmod(t*.871+.31*j,1.)
				var p=point.bezier_interpolate(knot,knot+Vector3.UP*.523,u,v)
				wing(p,.117,dir*sig*1.488,t*4.17+j*.311,glide,.41,.14)
func butterfly_phrases(g,h,t,d):
	var dance=h.dance
	if dance.offering>.01 and h.gesture=="":
		var a=dance.offering
		var tip=dance.hand_position
		var p=tip+Vector3(d*(1.-a)*.87,.182+(1.-a)*.732+.048*sin(4.32*now),.037)
		wing(p,.157,-.239*d,now*3.33,a*.91,.034,.157)
		glow(p,.264,.271,skyblue,.186*a)
		for j in 7:
			var v=now*3.+j*2.86
			bead(p+Vector3(cos(v)*.184,.157*sin(v*.531),.167*sin(v)),.021,milk,.72*a,v)
	if dance.jump_stage==2 and dance.leap_time<.564:
		var u=dance.leap_time/.564
		var k=gate(u,.0,.14,.61,1.)
		var p=g.takeoff_origin
		aureole(p,Basis(Vector3.RIGHT,PI*.5),.34+.773*u,u*1.4,.348*k,milk)
		for j in 9:
			var q=j*TAU/9.+u*.719
			var r=.338+1.08*u
			wing(p+Vector3(cos(q)*r,.07+u*u*(.54+.51*rand01(j)),sin(q)*r),.097+.057*rand01(7*j),q,3.*u+j*.24,k,.135,.424)
	if h.gesture in ["vault","spin"]:
		var flip=h.gesture=="vault"
		var turn=dance.stage_b if flip else false
		var k=gate(t,.091,.206,.562,.719) if flip else gate(t,.237,.367,.745,.921)
		if k<=.0:return
		var p=h.global_position
		var o=Vector3(p.x,p.y+.099,p.z)
		var t1=t*(2.17 if turn else 1.27)
		var pose=Basis(Vector3.RIGHT,PI*.5)
		if not flip or turn:aureole(o,pose,.573+1.306*k,t1*d,.212*k,skyblue)
		for j in (14 if flip else 11):
			var seed=rand01(j+3.17)
			var angle=TAU*(t1+seed)
			var path=o+Vector3(cos(angle)*(.57+seed*1.329)*d,.13+.27*sin(angle)+1.36*seed,sin(angle)*.943)
			if flip:path.x-=d*(.26+seed*2.49)
			if turn:path.y+=.64*sin(PI*t)
			wing(path,.066+.083*rand01(j+9),-.664*d+sin(angle)*.426,now*4.37+seed,k*(.7+.19*seed),.038 if flip else .11,.11+seed)

func perform(g,cam):
	start()
	flock.begin()
	silk.clear()
	prop.visible=false
	moon_disk.visible=false
	backdrop.material_override=veil
	now=g.clock+g.loose
	backdrop.visible=false
	var h=g.girl
	var t=clampf(h.acting_phase,.0,1.)
	var d=g.facing
	var allow=not g.editing
	var seconds=g.aria.view_time(g)
	var dim=gate(seconds,2.172,3.203,4.983,5.864) if allow and g.score.cue=="" else .0
	if dim!=clock_veil:
		clock_veil=dim
		g.hall.plates[7].set_shader_parameter("clock_veil",dim)
		for material in g.hall.celestial:material.set_shader_parameter("clock_veil",dim)
	var open_t=clampf(seconds/Aria.OPENING,.0,1.)
	var shutter=allow and h.gesture=="bloom" and open_t>.158 and open_t<.672
	for mat in g.hall.waters:mat.set_shader_parameter("vanish",shutter)
	if shutter:
		for e in g.enemies:e.visible=false
		g.artfx.visible=false;g.fx.visible=false;g.trail.visible=false
	if allow:
		# Finish the original flight even when J crosses into a follow-up.
		var flight=(g.clock-g.dash_began)/g.duration.dash
		if flight>=.0 and flight<1.:
			metamorphosis(h,g.dash_side,flight,g.DASH_LENGTH,g.dash_from,h.gesture=="pass" or g.link_dash)
		if h.gesture=="pass":
			dart(g,h,d,t)
		if seconds>=.0:
			d=g.aria.side
			flourish(cam,g,h,open_t,d)
			if open_t<.745:covenant(h,cam,open_t,d)
			if seconds>2.017:eclipse(cam,h,g,seconds,d)
	if allow and seconds<.0 and g.score.cue=="":
		butterfly_phrases(g,h,t,d)
		if g.chapter:
			if g.prelude.active():
				var e=g.enemies[-1]
				e.rite.embers(self,e,g.prelude.time,false)
		else:g.prelude.rays(self)
	if allow and g.score.cue!="":anthem(g,cam)
	if allow and g.chapter and g.score.fracture_clock<1.12:
		oath_break(g.score,cam)
	flock.finish()
	silk.finish()
	end()
func aureole(p,frame,r,f,k,c):
	# The visible circumference turns independently of the drifting crown.
	var last=p
	var prev=p
	for i in 129:
		var u=i/128.
		var a=u*TAU+f
		var dir=frame*Vector3(cos(a),sin(a),.0)
		var q=p+dir*r
		var arc=p+dir*r*(1.12-.087*absf(sin(a*8.-f*7.)))
		if i>0:
			thread(last,q,.011*r,c,k*.87,1.,1.)
			thread(prev,arc,.0036*r,softgold,k*.747,1.,1.)
		if i%4==0 and i<128:
			var extent=.128 if i%16==0 else .046
			thread(q+dir*r*.035,q+dir*r*extent,.009*r,ice,k*.746,.12,.162)
			if i%8==0:bead(arc,r*.034,c,k*.673,a)
		last=q;prev=arc
func falling(p,direction,w,k,col,spin):
	var axis=direction.normalized()
	var curl=axis.cross(Vector3.BACK).normalized().rotated(axis,spin)
	var start=p-direction*.529
	var shaft=start
	var near1=start
	var far1=start
	for j in 12:
		var v=j/11.
		var mid=start+v*direction+w*curl*(.56*sin(PI*v))
		var width=w*pow(maxf(.0,sin(v*PI)),.837)*(.74+.46*v)
		var q1=mid+curl*width
		var q2=mid-curl*width*.87
		if j:
			patch(near1,shaft,mid,q1,col,.481*k,1.,false)
			patch(shaft,far1,q2,mid,col,.279*k,1.,false)
			thread(shaft,mid,.011,softgold,.731*k,1.,1.)
			if j%2==1:
				thread(mid,q1-direction*.137,.007,white,k*.56,.14)
				thread(mid,q2-direction*.137,.007,white,k*.43,.21)
		near1=q1;far1=q2;shaft=mid
func oath_change(g,cam):
	var t=g.score.phase
	var e=g.enemies[-1]
	var p=e.position
	var frame=cam.basis
	var hot=Color(1.82,.358,.079)
	var rust=Color(.647,.052,.027)
	var edge=Color(1.44,.907,.417)
	var foot=Vector3(p.x,.058,p.z)
	var start=foot-frame.z*.97
	var focus=e.gem.global_position
	var charge=gate(t,.0,.212,.403,.556)
	var release=gate(t,.414,.496,.612,.869)
	var lift=smoothstep(.427,.679,t)
	var space=1.21+4.284*(1.-smoothstep(.0,.427,t))+lift*7.16
	for j in 3:
		ellipse(foot,space+.104*j,space+.104*j,.0,19.,.0,[.036,.01,.017][j],edge if j else hot,.721*(charge+release),83)
	var origin=start+frame.y*.782
	var arc=gate(t,.131,.26,.441,.603)
	if arc>.002:aureole(origin+frame.y*1.2,frame,1.817+lift*2.63,t*.58,.67*arc,edge)
	# Swords of the fallen rise in a fan, then shear outward on the downbeat.
	for i in 11:
		var weight=(i-5.)/5.
		var lag=.024*absf(weight)+.017*(i%2)
		var u=t-lag
		var q=smoothstep(.098,.361,u)
		var fire=smoothstep(.429,.721,u)
		var flare=gate(u,.071,.237,.51,.703)
		if flare<.004:continue
		var angle=weight*(1.167+.138*fire)
		var axis=frame.x*sin(angle)+frame.y*cos(angle)
		var crossbar=frame.x*cos(angle)-frame.y*sin(angle)
		var r=1.071+.946*q+3.462*fire
		var v=origin+frame.y*(.872-.783*fire)+axis*r-frame.z*absf(weight)*.286
		var peak=v+axis*q*(1.761+.536*(i%2))
		var ends=peak.lerp(v,.711)
		var a=v+axis*.225
		var size=.137*flare
		patch(a-crossbar*size,a+crossbar*size,peak,peak+axis*.01,rust,.833*flare,.61,false)
		thread(a-crossbar*size,peak,.025,hot,.934*flare,1.,.317)
		thread(a+crossbar*size,peak,.017,edge,.903*flare,1.,.052)
		thread(a,peak,.019,edge,.856*flare,.23,.139)
		var hilt=v-axis*.104
		thread(hilt-crossbar*.298,hilt+crossbar*.298,.027,edge,flare,.793)
		thread(hilt-axis*.44,a,.03,hot,flare,.79)
		bead(a,.128,edge,flare,.177)
		glow(ends,.124,.58,hot,.19*flare,-angle)
		if fire>.0:thread(a-axis*(fire*2.632),a,.026,hot,flare*.469,.92,1.)
	for j in 96:
		var u=rand01(j*23.61+.52)
		var dir=1. if j%2 else -1.
		var x=clampf((t-.397-u*.103)/(.266+.209*rand01(j+.37)),.0,1.)
		var power=sin(PI*x)
		if power<.003:continue
		var ray=frame.x*dir*(.281+x*(1.264+u*5.363))
		var pos=start+ray+frame.y*(x*3.627+power*rand01(j+1.17)*2.891)
		var w=rand01(j+.173)
		gem(pos,.046+.096*w,.018,edge if w<.24 else hot,.897*power,dir*(.014+x*1.362+u*.617))
		if j%7==0:bead(pos,.069,edge,power,.06)
	var power=gate(t,.36,.457,.483,.567)
	glow(focus,.977,.758,hot,.27*power)
	bead(focus,.286,edge,power,PI*t)
	if release>.0:
		for j in 2:
			var x=4.692*lift+.451
			var v=foot+frame.x*(-1. if j else 1.)*x
			glow(v,1.488,.149,hot,.48*release)
			bead(v,.194,edge,release,.0)

func anthem(g,cam):
	if g.score.cue=="requiem":
		farewell(g,cam)
		return
	if g.chapter:
		oath_change(g,cam)
		return
	var t=g.score.phase
	var e=g.enemies[-1]
	var frame=cam.basis
	var pos=e.gem.global_position
	var o=pos.lerp(e.position,.78)
	var z=frame.z
	var fast=gate(t,.039,.226,.411,.621)
	var entrap=gate(t,.153,.381,.478,.671)
	var bloom=smoothstep(.389,.643,t)
	var pulse=gate(t,.349,.461,.512,.781)
	var brass=Color(1.08,.46,.19)
	var rim=rose
	var r=lerpf(3.06,.981,smoothstep(.026,.411,t))+bloom*4.17
	var halos=gate(t,.031,.273,.457,.633)
	if halos>.012:
		aureole(o-z*.86,frame,r,.946*t,halos,brass)
		for j in 2:
			ellipse(o-z*.671,r*(1.19+j*.079),r*(1.19+j*.079),.0,.0,.0,.007,brass,.811*halos,97,.0,TAU)
		# Long luminous threads draw inward upon the convex ruby.
		for j in 8:
			var f=j*PI*.25+1.622*t
			var a=frame*Vector3(cos(f),sin(f),-.211)
			var b=frame*Vector3(-sin(f),cos(f),.0)
			var q=pos-z*.15
			for i in range(1,21):
				var v=i/20.
				var width=.013*sin(PI*v)
				var peak=pos+v*r*a+.316*r*b*sin(v*PI)+z*(.234*v-.22)
				thread(q,peak,width,brass,.446*halos*entrap,.967,1.)
				q=peak
	glow(pos,.869,.932,rim,.221*entrap)
	bead(pos,.123,milk,entrap,3.*t)
	var shock=clampf((t-.42)/.41,.0,1.)
	var floor=Vector3(o.x,.074,.0)
	if shock>.0 and shock<1.:
		var radius=1.+12.85*shock
		ellipse(floor,radius,radius,.0,20.,.0,.124,rim,(1.-shock)*.74,84)
		ellipse(floor,radius*.944,radius*.941,.0,21.,.0,.036,softgold,.841*(1.-shock),84)
		for sig in [-1.,1.]:
			var p=floor+Vector3(sig*radius,.127,.0)
			glow(p,1.11,.377,brass,(1.-shock)*.312)
			bead(p,.23,rim,1.-shock,now)
	if pulse>.02:
		# Spear of reflected light through the ruby. The dark center stays open.
		for d in [-1.,1.]:
			var q=pos+frame.y*d*.184
			var end=q+frame.y*d*(4.81+8.1*shock)
			thread(q,end,.244*pulse,rim,.417*pulse,.012,.013)
			thread(q,end,.045,white,pulse,.119,.028)
			for j in 9:
				var v=frame*Vector3(d,.0,.0).rotated(Vector3.BACK,(rand01(j+5.)-.5)*1.925)
				var p=q+v*(.64+rand01(j)*.698+5.65*shock)
				thread(p,p+v*3.51,.018,brass,pulse,.0,.314)
			glow(pos,2.591,.094,brass,.4*pulse)
	for j in 56:
		var seed=rand01(j+138.)
		var k=rand01(j+31.)
		var theta=rand01(j+53.)*TAU
		var pull=clampf((t-.032*seed)/(.43+.117*k),.0,1.)
		var scatter=clampf((t-.444-.114*seed)/(.473+.071*k),.0,1.)
		var a=theta+sin(t*1.864)*2.647
		var alpha=gate(t,.02,.243,.39,.511)*.838
		var vector=Vector3(cos(a),sin(a),.0)
		var pt=o+frame*vector*(.394+(1.-pull)*(2.78+5.23*k))-z*.4
		if alpha>.0:
			thread(pt,pt+frame*vector*(.08+seed*.486),.012,brass,alpha,.0,.127)
			gem(pt,.013,.037,softgold,alpha,theta)
		if scatter>.0 and scatter<1.:
			var side=1. if j%2==0 else -1.
			var x=side*(.39+7.83*k)*(1.-pow(1.-scatter,2.78))
			var y=(.76+4.783*seed)*sin(scatter*PI)-5.481*scatter*scatter+.219*cos(theta*3.2)
			var h=o+Vector3(x,y,(1.3-1.43*k)*sin(theta+scatter*3.3))
			var vv=Vector3(.563*side*cos(theta+scatter*4.77),.675*sin(theta+scatter*6.),.241*cos(theta*7.+now))
			var amount=gate(scatter,.0,.128,.557,1.)
			if j%3!=0:
				falling(h,vv*(.36+.63*k),.039+.046*k,amount,brass if j%2 else rose,now*2.47+theta)
			else:
				bead(h,.047+.031*seed,ice,amount,now*.41)

# Compact luminous fragments rise from the shrinking silhouette. Directions
# are deterministic, so pausing, low frame rates and camera drift cannot pop.
func ashes(g,e,t):
	# Samples are built from the actual rest mesh for each moving joint.
	# Release the top of the crest first, the sword and sabatons last.
	var heat=Color(2.08,.571,.103)
	var cream=Color(1.88,1.36,.716)
	var red=Color(1.37,.123,.032)
	var foot=Vector3(e.position.x,.053,e.position.z)
	if t<.348:
		var clatter=gate(t,.175,.189,.204,.324)
		var tip=e.tip()
		tip.y=.061
		glow(tip,1.26,.094,heat,clatter*.59)
		for j in 22:
			var v=rand01(8.133*j+3.51)
			var u=(t-.181-v*.017)/(.054+.079*rand01(j+.86))
			if u<=.0 or u>=1.:continue
			var s=Vector3(cos(j*2.4)*u*(1.47+v),4.*u*(1.-u)*(.09+.46*v),u*sin(j*2.4))
			var p=tip+s
			thread(p-s*.21,p,.012,cream,sin(PI*u),.071,.981)
	if t<.238:return
	var field=gate(t,.24,.39,.589,.788)
	var heart=e.gem.global_position
	var loosen=smoothstep(.233,.653,t)
	var sun=heart.lerp(foot,.927*loosen)
	glow(sun,1.18,1.077,heat,field*.278)
	glow(foot,2.13,.123,heat,.413*field)
	var j=0
	for node in e.rig.values():
		if not node is Node3D or not node.has_meta("cinders"):continue
		var world=node.global_transform
		for local in node.get_meta("cinders"):
			j+=1
			var at=world*local
			var a=rand01(j*.766)
			var b=rand01(j*1.214+41.25)
			var w=rand01(j*.523+7.14)
			var h=clampf((at.y+.08)/3.82,.0,1.)
			var start=.331+.273*(1.-h)+.084*(b-.49)
			var u=(t-start)/(.174+.266*a)
			if u<=.0 or u>=1.:continue
			var spin=j*2.4+u*(2.1+a*1.83)
			var open=1.-pow(1.-u,3.)
			var vortex=Vector3(sin(spin),.07*sin(spin+u),cos(spin))*(.073+.529*b)*open
			var drift=Vector3(-e.dir*(.24+w)*u*(.29+u),u*(.843+2.421*w)*(.51+.49*u),.091*u)
			var p=at+vortex+drift
			var amp=gate(u,.0,.078,.216,1.)*(1.-smoothstep(.84,.999,t))
			var tint=cream.lerp(heat,.38+.62*u).lerp(red,u*u)
			var glint=.74+.26*cos(spin*2.9)
			if j%6==0:
				var tangent=Vector3(.44*cos(spin)-.22*e.dir,.477+u,-.46*sin(spin))
				falling(p,tangent*(.067+.087*b),.015+.017*w,amp,tint,spin+.7*u)
			elif j%5==1:
				gem(p,.027+.047*w,.008+.007*a,tint,.817*amp,spin)
			else:
				bead(p,.008+.019*b*b,tint,amp*glint,spin)
				if j%4==2:glow(p,.174,.156,heat,.255*amp)
	# The light at the oath clasp is the last to leave the armour.
	var end=gate(t,.413,.539,.633,.827)
	if end>.001:
		var p=heart+Vector3(-e.dir*loosen*.302,.111+smoothstep(.461,.811,t)*1.89,.183)
		glow(p,.54,.42,heat,.53*end)
		gem(p,.089,.043,cream,end,t*6.)

func farewell(g,cam):
	var e=g.enemies[-1]
	var t=g.score.phase
	if g.chapter:
		ashes(g,e,t)
		return
	var heart=e.gem.global_position
	var center=g.score.anchor+Vector3.UP*.13
	var flare=gate(t,.006,.249,.397,.668)
	var warm=Color(1.16,.899,.619)
	var pearl=Color(.787,.924,1.13)
	if flare>.002:
		glow(heart,.881,.94,warm,.167*flare)
		glow(heart,.274,.292,milk,.36*flare)
		bead(heart,.084,milk,.74*flare,t*3.)
		glow(Vector3(center.x,.087,center.z),2.65,.143,warm,.19*flare)
	for j in 246:
		var a=rand01(j+179.3)
		var b=rand01(j+79.1)
		var v=rand01(j+5.4)
		var w=rand01(j+499.6)
		var d=-1. if j%2==0 else 1.
		var wing_tip=j%5<3
		var span=(.34+1.69*a) if wing_tip else (.057+.71*a)
		var height=(-.33+1.97*b+.234*a) if wing_tip else (-1.52+3.23*b)
		var birth=.227+.293*clampf(1.-Vector2(span*.39,height*.458).length(),.0,1.)+.123*v
		var age=(t-birth)/(.20+.214*w)
		if age<.0 or age>=1.:continue
		var life=gate(age,.0,.19,.384,1.)
		var lift=(.68+2.58*v)*age*(.72+.28*age)
		var arc=.229*sin(age*PI*1.53+a*TAU)*sin(age*PI)
		var path=center+Vector3(d*(span*(1.-.29*birth)+arc+.32*age),height+lift,(w-.4)*.682+.191*sin(b*TAU+age*PI))
		var tint=warm.lerp(pearl,w)
		var glint=.661+.339*pow(maxf(.0,sin(14.*age+b*TAU)),4.)
		if j%12==0:
			var normal=Vector3(d*cos(a*TAU+3.6*age)*.13,.168+.077*v,.079*sin(age*TAU))
			falling(path,normal,.033+.019*b,life*.81,tint,w*TAU+age*3.83)
		else:
			var radius=.011+.024*b*b
			bead(path,radius,tint,life*glint,age*3.+a*TAU)
			if j%4==0:glow(path,radius*7.,radius*7.,tint,.175*life)
	var ember=gate(t,.48,.573,.639,.802)
	if ember>.001:
		var last=center+Vector3(.103*sin(t*21.),.236+smoothstep(.491,.809,t)*1.58,.09)
		glow(last,.391,.394,pearl,.147*ember)
		bead(last,.058,milk,ember,t*5.2)


# The damage beat can precede the requiem camera by an entire finisher.
# Spawn at the cuirass in the current shot and run through hit stop.
func oath_break(scene,cam):
	var t=scene.fracture_clock
	var side=scene.fracture_side
	var right=cam.basis.x*side
	var up=cam.basis.y
	# Pull the streaks along the view ray so the whale cannot hide the cut.
	var hit=scene.fracture_point.lerp(cam.global_position,.157)
	var ember=Color(1.64,.398,.091)
	var honey=Color(1.43,.81,.355)
	var cold=Color(.63,.921,1.18)
	var rise=1.-pow(1.-minf(1.,t/.24),3.)
	var flash=1.-smoothstep(.035,.233,t)
	var cut=1.-smoothstep(.086,.48,t)
	var split=(right+up*.47).normalized()
	if cut>.001:
		glow(hit,1.04+rise*1.43,.7+rise*.57,ember,flash*.45)
		glow(hit,2.17+rise*3.48,.101+flash*.158,honey,cut*.92,side*.439)
		bead(hit,.34+.33*flash,white,cut,side*.439)
		for face in [-1.,1.]:
			var end=hit+split*face*(1.42+rise*3.51)
			thread(hit,end,.084*cut,white,cut,.01,.012)
			thread(hit,end,.185*cut,ember,.533*cut,.0,.03)
			var ray=(up*.95-right*.33)*face
			thread(hit,hit+ray*(.63+rise*1.45),.037*cut,honey,cut*.843,.0,.02)
	# A segmented, expanding corona of hot metal core and cooler trailing edges.
	var u=clampf((t-.023)/.691,.0,1.)
	var power=smoothstep(.0,.068,t)*(1.-smoothstep(.27,.72,t))
	if power>.001:
		for i in 9:
			var a=TAU*i/9.+.13
			var sweep=.31+.32*rand01(i+.79)
			var radius=.475+(1.-pow(1.-u,3.))*(1.94+.63*rand01(14.-i*.78))
			var prev=hit+(right*cos(a)+up*sin(a))*radius
			for j in range(1,15):
				var h=j/14.
				var b=a+h*sweep
				var pt=hit+(right*cos(b)+up*sin(b))*(radius+h*.16)
				thread(prev,pt,.016+.009*power,honey if i%3 else cold,power*.74*sin(PI*h),1.,.83)
				prev=pt
	for i in 64:
		var z=rand01(i*.814+.284)
		var d=rand01(i*1.542+1.38)
		var at=t-z*.121
		if at<=.0:continue
		var k=at/(.34+d*.67)
		if k>=1.:continue
		var a=TAU*rand01(1.521+i*3.403)
		var v=right*(cos(a)*1.18+.163)+up*sin(a)*.941
		var r=(1.-pow(1.-k,3.))*(1.05+z*3.391)
		var q=hit+v*r-up*at*at*2.91+cam.basis.z*(z-.5)*.461
		var amp=(1.-smoothstep(.239,1.,k))*smoothstep(.0,.084,k)
		var tint=honey if i%6 else cold
		thread(q-v*(.042+.751*(1.-k)*(1.-k)),q,.008+z*.011,tint,amp*.298,3.15,.7)
		gem(q,.026+.073*d,.011+z*.021,tint,amp,side*a+at*6.3)
		if i%5==0:glow(q,.194,.135,ember,.38*amp)
	var floor=Vector3(scene.fracture_point.x,.107,.19)
	var spread=1.-pow(1.-minf(t/.782,1.),3.)
	if t<.782:
		var pulse=smoothstep(.043,.14,t)*(1.-smoothstep(.25,.782,t))
		ellipse(floor,.4+spread*5.58,.4+spread*2.41,.0,21.,.0,.036,honey,pulse*.735,88)
		for dir in [-1.,1.]:
			var foot=floor+right*dir*spread*5.41
			glow(foot,1.381,.152,ember,pulse*.753)
			bead(foot,.125,honey,pulse,.0)
