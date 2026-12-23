extends "res://scripts/foil.gd"
const J_FILL=preload("res://scripts/crescent.gd").INNER_GAIN
const U_FILL=.46

# [progress, pitch, yaw, reach]. A single edge travels through 3-dimensional
# space. Both attack resolution and rendering consume that same edge.
const HIT_END={"cut":.696,"rise":.658,"spin":.701,"pass":.617}
const PASS_ON=.185*.5
const SCORES={
	"pass":[[.0,.591,-2.19,.239],[.139,.068,-2.871,.986],[.217,.163,-3.109,2.976],[.279,.061,-2.869,3.064],[.347,.019,-1.154,2.873],[.403,.137,.051,2.935],[.463,.106,1.416,2.786],[.538,-.142,2.914,2.517],[.584,-.029,3.23,2.377],[.697,.471,4.29,1.499],[.779,.64,6.11,.944],[.868,.612,6.89,.433],[1.,.31,7.324,.0]],
	"vault":[[.0,-.305,-.707,.154],[.112,-.914,-.517,.482],[.207,-1.71,-.366,.917],[.29,-2.768,.04,1.257],[.389,-3.631,.226,1.702],[.489,-4.537,.519,1.917],[.551,-4.862,.612,2.011],[.628,-5.831,.331,2.311],[.683,-6.469,.094,2.683],[.728,-6.938,-.218,2.54],[.797,-7.346,-.507,1.783],[.856,-7.678,-.738,.767],[1.,-8.191,-.954,.0]],
	"cut":[[.015,2.28,-.9,.13],[.235,1.97,-.629,.65],[.31,1.61,-.41,1.115],[.388,.847,-.215,1.704],[.446,.061,.075,1.897],[.502,-.423,.19,1.72],[.591,-.804,.26,1.29],[.795,-1.276,.541,.462],[.908,-1.492,.44,.023]],
	"rise":[[.025,-1.902,-.59,.11],[.22,-1.579,-.419,.54],[.328,-1.07,-.36,.743],[.416,-.394,-.185,1.703],[.478,.018,.0,1.912],[.565,.877,.168,1.953],[.691,1.737,.35,1.094],[.846,2.22,.4,.459],[.935,2.415,.54,.021]],
	"spin":[[.02,-2.6,-3.46,.16],[.182,-.46,-3.14,.64],[.27,-.025,-2.45,1.2],[.369,.11,-.83,1.87],[.423,.011,.152,2.11],[.467,-.174,1.321,2.14],[.508,-.417,2.43,2.213],[.535,-.599,3.09,2.304],[.567,-.234,4.09,2.161],[.602,.449,5.21,2.046],[.635,.414,6.023,2.23],[.662,-.049,6.335,2.464],[.713,-.364,6.491,2.14],[.79,-.827,6.602,1.166],[.91,-1.41,6.743,.29],[.967,-1.594,6.88,.022]]
}
var rime=preload("res://scripts/rime.gd").new()
var motes=preload("res://scripts/stardust.gd").new()
var mist=preload("res://scripts/wisp.gd").new()
var paper=preload("res://scripts/brocade.gd").new()
var tracery=preload("res://scripts/brocade.gd").new()
var glass_plane=Vector3.BACK
func _ready():
	super()
	add_child(paper);add_child(motes);add_child(mist);add_child(rime)
	paper.frost()
	paper.material_override.set_shader_parameter("palm_palette",true)
	mist.material_override.set_shader_parameter("palm_palette",true)
	add_child(tracery)
	tracery.material_override.shader=preload("res://shaders/vesper_glass.gdshader")
	tracery.material_override.set_shader_parameter("noise_field",preload("res://prints/grain.png"))
	mist.material_override.set_shader_parameter("frost",true)
	material_override.render_priority=2
var activity=""
var reprise=false
const LIFT_ARC=[[.0,-.62,-1.4,.08],[.096,-.84,-.715,.451],[.17,-.596,-.23,1.42],[.255,-.23,.12,1.89],[.336,.048,.186,2.1],[.429,1.187,.73,2.33],[.518,2.05,1.13,1.67],[.62,2.93,1.19,.31],[.737,3.59,1.38,.0],[1.,3.6,1.41,.0]]
const TURN_ARC=[[0.,-.46,-.97,.0],[.105,-.614,-.74,.521],[.18,-.37,-.27,1.68],[.249,.048,1.22,2.12],[.318,-.164,3.37,1.97],[.368,-.451,5.59,2.27],[.407,.0,6.35,2.48],[.476,1.051,6.51,2.22],[.549,1.971,6.785,1.936],[.637,3.42,7.59,.51],[.718,3.97,7.952,.01],[1.,4.23,8.345,.0]]
var fraction=.0
var palette=0
var time=.0
var side=1.
var anchor=Vector3.ZERO
var tip=Vector3.ZERO
var axis=Vector3.ZERO
var cant=Vector3.UP
var reach=.0
var opened=.0
var edge_a=Vector3.ZERO
var edge_b=Vector3.ZERO
var prev_a=Vector3.ZERO
var prev_b=Vector3.ZERO
var ready_hit=false
var aim_lift=.0
var start_line=.0
var turns=false
var trails=[]
var trace=[]
var dye=[]
var petal=[]
var floor_level=.0
var ground_mark=Vector3.ZERO
var graze=false
var played=false
var gap=.0
func clear_all():
	motes.reset();rime.clear()
	paper.clear();mist.clear();tracery.clear();chips.clear();chip_gap=.0
	ink.clear_surfaces()
	trails.clear()
	trace=[]
	petal.clear()
	activity=""
	opened=.0
	ready_hit=false
	time=.0
func chart(t,keys):
	var i=1
	while i<keys.size()-1 and t>keys[i][0]:i+=1
	var a=keys[maxi(0,i-2)]
	var b=keys[i-1]
	var c=keys[i]
	var d=keys[mini(i+1,keys.size()-1)]
	var h=c[0]-b[0]
	var u=clampf((t-b[0])/h,.0,1.)
	var t2=u*u
	var t3=t2*u
	var q=Vector3.ZERO
	for j in 3:
		var m=j+1
		var v1=h*(c[m]-a[m])/(c[0]-a[0])
		var v2=h*(d[m]-b[m])/(d[0]-b[0])
		if (c[m]-b[m])*(b[m]-a[m])<=0.:v1=.0
		if (c[m]-b[m])*(d[m]-c[m])<=0.:v2=.0
		q[j]=b[m]+(c[m]-b[m])*(3.*t2-2.*t3)+v1*(t3-2.*t2+u)+v2*(t3-t2)
	return q
func window(t,a,b,c,d):return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))
func sample(dt,hand,move,u,dir,flat,view_yaw=.0):
	time+=dt
	motes.clock=time
	floor_level=flat
	ready_hit=false
	graze=false
	var begin=move!=activity or u<fraction
	activity=move
	fraction=u
	for i in range(trails.size()-1,-1,-1):
		var t=trails[i]
		if (t[0].is_empty() and (begin or not is_same(t[0],trace))) or (not t[0].is_empty() and time-t[0][-1][2]>t[2]):trails.remove_at(i)
	while petal.size() and time-petal[0][2]>.36:petal.pop_front()
	if not SCORES.has(move):
		opened=.0
		return
	if begin:
		palette=0 if move=="cut" else 1 if move=="rise" else 2 if move=="spin" else 3 if move=="vault" else 4
		dye=[Color(.334,.754,1.093),Color(1.293,1.39,1.528),Color(.88,1.19,1.59)]
		if palette in [3,4]:dye=[Color(.253,.686,.944),Color(1.29,1.47,1.59),Color(.77,1.06,1.31)]
		trace=[]
		glass_plane=Basis(Vector3.UP,view_yaw)*Vector3.BACK
		trails.append([trace,dye,[.136,.149,.193,.24,.184][palette],palette,glass_plane])
		played=false
		gap=.0;chip_gap=.0;chip_number=0
	side=dir
	# Pose, physical contact and particle generation share one phase. No second lead-in.
	var q=chart(u,(TURN_ARC if reprise else LIFT_ARC) if move=="vault" else SCORES[move])
	var pitch=q.x
	var yaw=q.y
	var turn=Basis(Vector3.UP,view_yaw)
	var rad=Vector3(cos(yaw)*dir,.0,-sin(yaw))
	axis=turn*(rad*cos(pitch)+Vector3.UP*sin(pitch))
	cant=turn*(Vector3.UP*cos(pitch)-rad*sin(pitch))
	var roll=sin(u*TAU-.4)*.525
	cant=cant.rotated(axis,roll*dir)
	anchor=hand
	reach=q.z
	if palette<3:reach*=[1.039,1.0445,1.059][palette]
	if palette==4 and u<.287:
		reach=minf(reach,.371+absf(anchor.x-start_line))
	if palette==2 and u<.602:
		# Keep the back sweep clear of the shoulder at ground level.
		axis=(axis+Vector3.UP*.18*window(u,.421,.503,.562,.602)).normalized()
	tip=anchor+axis*reach
	if palette<3:tip.y+=aim_lift*smoothstep(.15,1.48,reach)
	var low=tip.y-floor_level
	if low<.07:
		tip.y=floor_level+.026+.044*exp((low-.07)/.044)
		if not played and u>(.671 if palette>=2 else .485) and palette!=1 and reach>1.:
			graze=true
			played=true
			ground_mark=tip
	if begin:
		prev_a=anchor;prev_b=tip
	else:
		prev_a=edge_a;prev_b=edge_b
	edge_a=anchor;edge_b=tip
	opened=window(u,.027,.19,.746 if palette!=2 else .794,.921 if palette!=2 else .958)
	var power=[window(u,.231,.36,.53,.692),window(u,.293,.42,.616,.765),window(u,.19,.354,.711,.847),window(u,.151,.33,.76,.849),window(u,.018,.176,.588,.715)][palette]
	var strong=(u>=.375 and u<HIT_END.cut) if palette==0 else (u>.39 and u<HIT_END.rise) if palette==1 else ((u>.444 and u<.585) or (u>.616 and u<HIT_END.spin))
	if palette==3:
		power=window(u,.076,.16,.534,.675)
		strong=u>.11 and u<.568
	if palette==4:strong=u>=PASS_ON and u<HIT_END.pass
	turns=palette==2 and u<.602
	ready_hit=strong
	if power<.007:return
	if trace.is_empty() or time-trace[-1][2]>.0028:
		if not trace.is_empty():
			var last=trace[-1]
			if palette<=2:cast_glass(glass_point(last[1],palette,glass_plane),glass_point(tip,palette,glass_plane),palette,power)
			var volume=[.172,.182,.104,.0,.63][palette]
			if palette!=3:rime.foam(last[1],tip,last[0],anchor,power,volume,floor_level,last[2],time,palette>=3,2 if palette>=3 else 0)
			var count=clampi(ceili(last[1].distance_to(tip)/.085),1,24)
			for j in range(1,count):
				var b=float(j)/count
				var a=last[0].lerp(anchor,b)
				var e=last[1]-last[0]
				var v=tip-anchor
				var edge=a+e.slerp(v,b) if absf(e.normalized().dot(v.normalized()))<.9999 else last[1].lerp(tip,b)
				trace.append([a,edge,lerpf(last[2],time,b),lerpf(last[3],power,b)])
		trace.append([anchor,tip,time,power])
		gap-=dt
		if palette==4 and gap<.0 and power>.226:
			gap=.0075
			var j=time*296.1
			var p=anchor.lerp(tip,.47+.49*absf(sin(j)))
			var velocity=(tip-prev_b)*(.17/maxf(.002,dt))+Vector3(sin(j),.6+cos(j),.44)
			petal.append([p,velocity.limit_length(6.02),time,dye[0],j])
# The action lane is XY. Z determines limb occlusion, never a random miss.
# Both endpoints are swept, including during wide substep movement.
func touch(pos,radius):
	if not ready_hit:return null
	var target=Vector2(pos.x,pos.y)
	var count=clampi(ceili(maxf(prev_b.distance_to(edge_b),prev_a.distance_to(edge_a))/.096),1,18)
	for j in range(1,count+1):
		var u=float(j)/count
		var a=prev_a.lerp(edge_a,u)
		var b=prev_b.lerp(edge_b,u)
		var ab=Vector2(b.x-a.x,b.y-a.y)
		var t=clampf((target-Vector2(a.x,a.y)).dot(ab)/maxf(.0001,ab.length_squared()),.0,1.)
		var p=a.lerp(b,t)
		if target.distance_squared_to(Vector2(p.x,p.y))<radius*radius:return p
	return null
# A blade of dyed silk follows the moving tip. The cutting edge is sampled
# independently of the fade. Normal transport keeps the ribbon continuous
# on the far side of the character as the wrist turns in depth.
# Present the near half below the waist and the far half above it.
# The 3D collision edge itself never passes through this projection.
func glass_point(p,mode,plane):
	if mode!=2:return p
	var z=clampf(p.dot(plane),-2.37,2.37)
	return p-Vector3.UP*(z*.232+.047)
func brush(t):
	var arr=t[0]
	var life=t[2]
	var mode=t[3]
	var h=arr.size()
	if h<3:return
	var first=0
	while first<h-2 and arr[first+1][2]<time-life:first+=1
	# Smooth only the painted track. Contact and hit timing always use the
	# original wrist samples, even at low frame rates.
	var arcpoints=PackedVector3Array()
	arcpoints.resize(h)
	for i in range(maxi(first-1,0),h):
		var radius=mini(5 if mode in [2,4] else 3,mini(i,h-1-i))
		var p=arr[i][1]
		if radius>0:
			var a=arr[i-radius]
			var b=arr[i+radius]
			p=p.lerp(a[1].lerp(b[1],.5),.399)
			p=p.lerp(arr[i-1][1].lerp(arr[i+1][1],.5),.266)
		arcpoints[i]=glass_point(p,mode,t[4])
	var age=time-arr[-1][2]
	var fade=1.-smoothstep(life*.031,life*.79,age)
	var duration=maxf(.001,arr[-1][2]-arr[first][2])
	var tint=t[1]
	var w=[.592,.603,.577,.714,.271][mode]
	var flat=mode==2 or mode==4
	var old_n=Vector3.ZERO
	var last_foreshortening=1.
	var phase=arr[0][2]*3.21
	mist.begin(mode+10,(time-arr[0][2])*3.179+fmod(phase,1.))
	paper.begin(mode,(time-arr[0][2])*2.7+fmod(phase,4.))
	if mode<=2:tracery.begin(mode,(time-arr[0][2])*2.7)
	for i in range(first,h):
		var q=arr[i]
		var prev=arcpoints[maxi(0,i-1)]
		var after=arcpoints[mini(h-1,i+1)]
		var radial=(q[1]-q[0]).normalized()
		var normal=(after-prev).cross(norm).normalized()
		if old_n==Vector3.ZERO:
			if normal.dot(radial)<0.:normal=-normal
		elif normal.dot(old_n)<0.:normal=-normal
		if not flat:normal=radial.lerp(normal,.252).normalized()
		if old_n!=Vector3.ZERO:normal=old_n.lerp(normal,.76).normalized()
		old_n=normal
		var x=clampf((q[2]-arr[first][2])/duration,0.,1.)
		var projection=Vector2(after.x-prev.x,after.y-prev.y).length()/maxf(.00005,after.distance_to(prev))
		var foreshorten=smoothstep(.119,.734,projection) if flat else 1.
		foreshorten=lerpf(last_foreshortening,foreshorten,.613)
		last_foreshortening=foreshorten
		var live=clampf(1.-(time-q[2])/life,.0,1.)
		var power=smoothstep(.015,.721,q[3])*pow(live,1.87)*fade
		var arc=pow(maxf(.0,sin(x*PI)),.688)
		var span=w*(.28+.72*foreshorten)*(.271+.729*q[3])*(.54+.46*live)*arc
		var center=arcpoints[i]+normal*((1.-live)*.084*arc)
		if mode<=2:
			# Taper the glass independently of the water simulation. Keep the
			# front crossing translucent where it passes in front of her face.
			var k=live*fade*smoothstep(.015,.58,q[3])
			var band=[.515,.465,.385][mode]*arc*(.34+.66*q[3])*(.72+.28*live)*(.34+.66*foreshorten)
			var bright=clampf(k*1.34,.0,1.)*lerpf(.45,1.,foreshorten)
			if mode==2:
				var dist=absf(center.x-q[0].x)
				bright*=.47+.53*smoothstep(.211,.902,dist)
			tracery.pair(center+normal*band*.16,center-normal*band*(.84+J_FILL),x,bright)
			var feather=normal*band
			mist.pair(center+feather*.64,center-feather*(1.26+J_FILL),x,bright*(.078 if mode!=2 else .047))
			continue
		# Widen the inner wash of both moon turns, keeping the hand, tip
		# and collision track identical. The dash uses the same mesh pass.
		var fill=U_FILL if mode==3 else .0
		paper.pair(center+normal*span*.184,center-normal*span*(.933+1.117*fill),x,power*(.588 if flat else .722)*(.21+.79*foreshorten))
		var fold=normal*span*(.712 if flat else .893)
		var gas=power*foreshorten*(.094 if flat else .113)
		mist.pair(center+fold*.43,center-fold*(1.252+.334*sin(4.131*x+time)+fill),x,gas)
# Travel-distance sampling gives the same count at 30 Hz and 120 Hz.
# Cut scatters crescent chips, rise lifts small panes, spin has two quiet wakes.
var chips=[]
var chip_gap=.0
var chip_number=0
func cast_glass(a,b,mode,power):
	var delta=b-a
	var length=delta.length()
	if length<.0001 or power<.216:return
	var dir=delta/length
	var normal=dir.cross(Vector3.BACK).normalized()
	var stride=[.152,.135,.23][mode]
	while chip_gap<length:
		var k=float(chip_number)
		var s=.5+.5*sin(k*39.258+1.7)
		var w=.5+.5*sin(k*10.134)
		var accent=posmod(chip_number,8)==3
		var pos=a+dir*chip_gap+normal*(s-.44)*(.366 if mode==1 else .254)
		var vel=dir*(.81+w*.819)+normal*((w-.35)*1.31)+Vector3(.0,.19+s*.54,.41*sin(k*6.95))
		if mode==1:
			vel.y+=2.04
			vel.x-=side*1.49*w
		if mode==2:vel*=.77
		var shade=Color(1.06,.716,.28) if accent else Color(.632,.846,1.).lerp(Color(.97,.98,1.),w)
		chips.append([pos,vel,time,.257+.216*w,(.039+.068*s)*(1.16 if accent else 1.),k*3.442,shade,accent,mode])
		chip_gap+=stride*(.77+.58*s)
		chip_number+=1
	chip_gap-=length
func glass_light():
	for i in range(chips.size()-1,-1,-1):
		var c=chips[i]
		var dt=time-c[2]
		var u=dt/c[3]
		if u>=1.:
			chips.remove_at(i)
			continue
		var k=c[5]
		var p=c[0]+c[1]*(1.-exp(-dt*4.3))*.221+Vector3(.052*sin(8.*dt+k),-1.42*dt*dt,.0)
		var face=clampf(absf(cos(k+dt*13.)),.103,1.)
		var opacity=(1.-smoothstep(.126,.98,u))*(.58+.42*face)
		var r=c[4]*(1.-.744*u)
		var ang=atan2(c[1].y,c[1].x)-1.42+dt*(3.4+2.*cos(k))
		var edge=Vector3(cos(ang),sin(ang),.0)*r*.336*face
		var tip1=Vector3(-sin(ang),cos(ang),.0)*r
		var flash=pow(maxf(.0,cos(u*TAU+k)),12.)
		var hot=c[6]
		# Two differently lit facets instead of white rectangular sparks.
		patch(p-tip1,p+edge,p+tip1,p-edge,hot,.42*opacity,.92,false)
		patch(p-tip1,p+edge,p+tip1,p,hot,.51*opacity,.41,false)
		if c[7]:
			glow(p,r*2.88,r*2.21,hot,opacity*.139)
			var s=r*(.48+1.05*flash)
			gem(p,s*.165,s,white,opacity,.078)
			gem(p,s*.73,s*.086,hot,opacity*.85,.078)
		elif flash>.25:glow(p,r*1.47,r*1.47,ice,.12*opacity*flash)
# A short discharge from the palm dissolves into cold vapour.
func fingers():
	var k=opened*smoothstep(.0,.646,reach)
	if k<.02:return
	var v=(tip-anchor)
	var n=cant.normalized()
	var s=n.cross(axis)
	var u=sin(PI*fraction)
	var w=k*(.083+.21*u)
	var start_point=anchor+axis*.021
	var near=anchor+v*.2-n*w+s*.14
	var far=anchor+v*.43+n*w*.73+s*.16
	var finish=anchor+v*(.82+.103*sin(PI*fraction))
	paper.curve(start_point,near,far,finish,.0,1.,w*(.42+.48*u),k*.461,palette,time*3.77,n.cross(axis),16)
	bead(start_point,.064,dye[1],k,time*4.1)
	glow(start_point,.221,.209,dye[0],.145*k)
func display():
	motes.show_time(time);rime.tick(time)
	start()
	paper.clear()
	tracery.clear()
	mist.clear()
	for t in trails:brush(t)
	# The palm-to-edge thread belongs to Moonfall only. The three J
	# gestures emit detached mist from the arc, never a line from the hand.
	if opened>.018 and palette==3:fingers()
	for q in petal:
		var t=time-q[2]
		var fade=pow(1.-t/.36,1.52)
		var j=q[4]
		var p=q[0]+q[1]*(.82*t/(1.+3.*t))+Vector3(.11*cos(j+t*13.),.092*sin(t*22.+j)-1.34*t*t,.07*sin(j))
		var turn=atan2(q[1].y,q[1].x)+t*5.1
		var d1=Vector3(cos(turn),sin(turn),.0)
		var d2=Vector3(-sin(turn),cos(turn),.0)
		var size=fade*(.04+.08*absf(cos(j)))
		var a=p-d1*size
		var b=p+d1*size
		var n=d2*(size*.331*cos(turn+2.73*t))
		patch(a,p+n,b,p-n*.45,q[3],fade,.23,false)
		thread(a,p+n,.012*fade,ice,.93*fade,.48,.21)
		if sin(j)>.43:bead(p,.063*fade,white,fade,j-3.*t)
		if cos(j)>.25:
			var d=Vector3(cos(turn),sin(turn),.0)*fade
			thread(p-d*.068,p-d*.21+Vector3.UP*.03,.006*fade,ice,.63*fade,.0,.18)
	glass_light()
	tracery.finish();paper.finish();mist.finish()
	end()
func reorient(pose):
	anchor=pose*anchor
	tip=pose*tip
	cant=pose.basis*cant
	axis=pose.basis*axis
	edge_a=pose*edge_a
	edge_b=pose*edge_b
	prev_a=pose*prev_a
	prev_b=pose*prev_b
	for t in trails:
		t[4]=pose.basis*t[4]
		for q in t[0]:
			q[0]=pose*q[0]
			q[1]=pose*q[1]
	for chip in chips:
		chip[0]=pose*chip[0];chip[1]=pose.basis*chip[1]
	for a in petal:
		a[0]=pose*a[0]
		a[1]=pose.basis*a[1]
