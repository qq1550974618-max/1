extends MeshInstance3D
const F=preload("res://scripts/forge.gd")
var geom=ImmediateMesh.new()
var t=.0
var embers=[]
var wake=[]
var forward=-1.
var anchor=Vector3.ZERO
var nova=2.
var answer=2.
var ripple=2.
var source=Vector3.ZERO
var wave=Vector3.ZERO
var w_age=.0
var w_big=false
var plume=.0
var added=false
var shader
const AMBER=Color(1.,.291,.051)
const PARCHMENT=Color(1.,.863,.432)
const WINE=Color(1.,.053,.019)
const ICE=Color(.443,.875,1.)

var cut=preload("res://scripts/cleft.gd").new()
func setup():
	add_child(cut);cut.setup()
	top_level=true;global_transform=Transform3D.IDENTITY
	mesh=geom
	shader=F.shader(preload("res://shaders/oath_flare.gdshader"),{"haze":preload("res://prints/grain.png")})
	material_override=shader;shader.render_priority=2
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb=AABB(Vector3(19,-3,-11),Vector3(67,22,22))

func reset():
	cut.clear()
	embers.clear();wake.clear();blows.clear()
	nova=2.;answer=2.;ripple=2.;w_age=-1.;geom.clear_surfaces()

func deflect(e,at):
	answer=.0;anchor=at;anchor.z=.48;forward=-e.dir
	burst(anchor,39,1.,.9,true)

func rend(e):
	anchor=e.position;anchor.y=1.36;anchor.z=.02;forward=e.dir;nova=.0
	cut.loose(e)
	burst(anchor,48,forward,.97,false)

func impact(spot,s,power):
	ripple=.0;source=spot;source.y=.05;forward=s
	burst(source,26,s,power,false)

func burst(p,count,side,power,cold):
	for i in count:
		var a=sin(123.3*i+1.3)*PI
		var velocity=Vector3(cos(a)*side,sin(a)*(1. if cold else .782),.32*sin(92.6*i))
		if not cold and p.y<.4:velocity.y=absf(velocity.y)
		var q=.5+.5*sin(13.473*i+.16)
		embers.append([p,velocity*(3.3+11.5*q)*power,t,.21+.393*q,i,cold])

func crest(p,s,w,large):
	wave=p;w_age=.026;w_big=large;plume=w;forward=s

func vertex(p,u,v,col):
	geom.surface_set_color(col);geom.surface_set_uv(Vector2(u,v));geom.surface_add_vertex(p)

func band(a,b,x,y,color,alpha,seg=1,phase=.0):
	if alpha<=.003 or a.distance_squared_to(b)<.0000001:return
	if not added:
		added=true
		geom.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var v=b-a
	var ortho=Vector3(-v.y,v.x,.0).normalized()
	var col=Color(color,clampf(alpha,.0,1.))
	var s=phase;var sl=1./seg
	for i in seg:
		var q=(i+1.)/seg
		var start=a+v*(q-sl);var end=a+v*q
		var u=ortho*lerpf(x,y,q-sl);var j=ortho*lerpf(x,y,q)
		vertex(start-u,s,-1.,col);vertex(end-j,s+sl,-1.,col);vertex(start+u,s,1.,col)
		vertex(start+u,s,1.,col);vertex(end-j,s+sl,-1.,col);vertex(end+j,s+sl,1.,col)
		s+=sl

func coil(mid,rx,ry,depth,twist,start,span,width,c,amount):
	var last=Vector3.ZERO
	var prev=.0
	for i in 29:
		var u=i/28.
		var a=start+span*u
		var pos=mid+Vector3(rx*cos(a),ry*sin(a),depth*sin(a)).rotated(Vector3.BACK,twist)
		var breadth=pow(maxf(.0,sin(PI*u)),.721)*width
		if i>0:band(last,pos,prev,breadth,c,amount,1,u*.17)
		prev=breadth;last=pos

func draw_answer():
	var q=answer/.709
	var fade=1.-smoothstep(.21,.95,q)
	var expand=1.-pow(1.-q,4.)
	for i in 3:
		var r=(1.12+.48*i)*expand
		coil(anchor,r,r*(.73-.21*i),.28+.23*i,(-.82+.57*i)*forward,q*2.27+i*2.3,4.03,.142-.027*i,ICE if i%2==0 else PARCHMENT,fade*(.9-i*.14))
	for k in 4:
		var dir=Vector3(cos(.74+PI*.5*k)*forward,sin(.74+PI*.5*k),.0)
		var scale=(1.89 if k%2==0 else .86)*smoothstep(.0,.183,q)
		band(anchor+dir*scale*smoothstep(.138,.63,q),anchor+dir*scale,.14*(1.-q),.0,PARCHMENT if k%2==1 else ICE,1.-smoothstep(.084,.416,q))

func advance(g,e,dt,key,trace,head):
	t+=dt;nova+=dt;answer+=dt;ripple+=dt;w_age-=dt
	shader.set_shader_parameter("clock",t)
	geom.clear_surfaces();added=false
	if not e.alive or g.score.locked() or not e.visible:
		reset();return
	if trace and head.distance_squared_to(e.previous)>.008:
		var edge=e.paddle.global_position.lerp(head,1.109 if e.phase==2 else 1.01)
		edge.z=clampf(edge.z,-1.86,1.19)
		wake.append([edge,t])
		if wake.size()%3==2:
			embers.append([edge,(head-e.previous).limit_length(.422)*3.33+Vector3(.0,1.27,.0),t,.246,wake.size(),false])
	while not wake.is_empty() and t-wake[0][1]>.166:wake.pop_front()
	for i in range(1,wake.size()):
		var left=wake[i-1];var right=wake[i]
		if right[1]-left[1]>.029 or left[0].distance_to(right[0])>2.46:continue
		var glow=smoothstep(.0,.151,.166-t+left[1])
		band(left[0],right[0],.08*glow,.097*glow,AMBER.lerp(PARCHMENT,glow*.67),glow*.76)
	if answer<.709:draw_answer()
	for i in range(blows.size()-1,-1,-1):
		var age=t-blows[i][0]
		if age>.361:blows.remove_at(i)
		else:draw_clash(blows[i],age)
	if e.mode>=8 and e.state in ["wind","cleave"]:paint_streak(e,key,head,trace)
	if e.mode==14 and e.state=="wind":
		var q=clampf((key-420.)/120.,.0,1.)
		var dir=e.dir
		var grip=e.paddle.global_position
		var visor=e.mask.to_global(Vector3(.0,-.04,.312));visor.z+=.14
		cut.load_blade(e,grip,head,q)
		var furnace=grip.lerp(head,.47)
		var draw=smoothstep(.05,.94,q)
		var fl=Vector3(e.position.x,.033,.0)
		for i in 3:
			var radius=1.66+.187*i-.22*q
			var phase=q*3.59+2.094*i
			coil(fl,radius,.044,radius,.0,phase,1.98,.083+.062*draw,AMBER,draw*.96)
			coil(fl,radius*.931,.023,radius*.931,.0,phase-.042,1.38,.028,PARCHMENT,draw)
		band(grip.lerp(head,.231),head,.16*draw,.03,AMBER,draw,8)
		for i in 23:
			var a=TAU*i/23.+q*1.1
			var v=Vector3(cos(a),.0,sin(a))
			band(fl+v*1.76,fl+v*(1.84+.126*sin(i*4.214)),.042,.003,PARCHMENT,draw*.96)
		for i in 15:
			var w=fposmod(q*2.91+i*.3794,1.)
			var a=6.71*i+w*.805
			var v=Vector3(cos(a)*dir*1.85,sin(a),sin(i*46.45)*.4)
			band(furnace+v*2.07*(1.-w),furnace+v*1.74*(1.-w),.001,.048*sqrt(q),AMBER,sin(PI*w)*q)
		for i in 3:
			var size=(1.32-.78*q)+i*.153
			coil(furnace,size,.42*size,.45,dir*(.46-.28*i),q*12.+i*2.17,2.81,.057,AMBER,q*.81)
		if q>=.5:
			var peak=exp(-(q-.5)*21.)
			var dx=Vector3.RIGHT*(.318+.878*peak)
			band(visor,visor+dx,.058+.086*peak,.0,ICE,.71+.29*peak)
			band(visor,visor-dx,.058+.086*peak,.0,ICE,.71+.29*peak)
			var y=.071+smoothstep(.5,1.,q)*.067
			var foot=Vector3(e.position.x,y,.094)
			band(foot,foot+Vector3.RIGHT*dir*18.,.046,.014,WINE,.23+.39*q,13)
	elif nova<.821:
		cut.show_tear(nova)
		draw_fault()
	else:cut.clear()
	if ripple<.55:
		var a=ripple/.55
		coil(source,5.21*(1.-pow(1.-a,2.)),.16,1.28,.0,a*4.,5.92,.205*(1.-a),AMBER,1.-a)
	if w_age>.0:
		var bright=1.-smoothstep(.7,1.,plume)
		var size=1.32 if w_big else 1.
		for i in 3:
			coil(wave+Vector3(-forward*(1.41+i*.144),.86,.0),1.61,1.87*size,.138,forward*.14,-1.09 if forward>0 else PI-1.09,2.29,.21 if i==0 else .081,PARCHMENT if i==0 else AMBER,bright*(1.-i*.23))
	for i in range(embers.size()-1,-1,-1):
		var item=embers[i]
		var age=t-item[2];var q=age/item[3]
		if q>1.:
			embers.remove_at(i);continue
		var p=item[0]+item[1]*age*(1.-q*.48)-Vector3.UP*age*age*3.88
		var len=(.024+.013*cos(item[4]*1.47))*(1.-q)
		band(p,p+item[1]*len,len*.941,.001,ICE if item[5] and i%2 else PARCHMENT if i%3 else AMBER,1.-q*q)
	if added:geom.surface_end()

# The sword opens a low, propagating fault. Sparks spring up ahead of the settling rock.
func draw_fault():
	var x=Vector3.RIGHT*forward
	var y=Vector3.UP
	var q=nova
	var g=1.-smoothstep(.049,.193,q)
	if g>.0:
		var p=anchor+x*3.73
		for k in 6:
			var dir=Vector3(cos(PI*k/3.+.39),sin(PI*k/3.+.39),.173)
			var d=(1.76 if k%3==1 else .921)*g
			band(p,p+dir*d,.197*g,.0,AMBER,g)
			band(p,p+dir*d*.758,.069*g,.0,PARCHMENT,g)
	for i in 42:
		var d=.51+i*.623+.231*sin(i*145.17)
		var age=q-d*.0087-.049*cos(i*1.591)
		if age<=.0 or age>=.55:continue
		var lift=smoothstep(.0,.094,age)*(1.-smoothstep(.123,.536,age))
		var len=(.32+.311*sin(i*13.131)+.482*(1.-cos(i*3.71)))*lift
		var root=Vector3(anchor.x+d*forward,.017,.14+.964*sin(i*9.736))
		var flare=root+Vector3(-forward*(.27+.39*len+.261*cos(9.247*i)),len,.044)
		band(root,flare,.22*lift,.003,AMBER,.94*lift,3)
		band(root-x*.03,flare.lerp(root,.35),.071*lift,.004,PARCHMENT,lift)
		band(root-x*.441,root+x*.488,.121*lift,.032,WINE,.83*lift)
		for j in 2:
			var tail=flare+y*(j+.34)*age*2.41+x*(age*3.41+j*.261)
			band(tail,tail+(x*.3+y*.66)*lift*(.35+.24*j),.027*lift,.0,PARCHMENT,lift)

var blows=[]
func contact(where,direction,thrust,large,weight=1.):
	var h=where
	h.z=clampf(h.z,-.15,.65)
	h.y=maxf(.07,h.y)
	blows.append([t,h,direction,thrust,large,weight])
	for j in (22 if thrust else 14):
		var u=.5+.5*cos(141.331*j)
		var v=Vector3(direction*(u*.9-.2),sin(j*44.8)*.57,.41*cos(j*45.76))
		if h.y<.39:v.y=absf(v.y)
		embers.append([h,v*(4.5+10.2*u)*weight,t,.123+.27*u,36+j,false])

func draw_clash(hit,age):
	var p=hit[1]
	var s=hit[2]
	var stab=hit[3]
	var strength=hit[5]*(1.14 if hit[4] else .91)
	var a=age/.361
	var grow=.28+.72*(1.-pow(1.-minf(1.,a*2.8),2.))
	var fade=1.-smoothstep(.061,.877,a)
	var radius=strength*grow
	var line=Vector3.RIGHT*s
	var up=Vector3.UP
	var speed=smoothstep(.0,.726,a)
	var angle=(.246 if stab else .994)*s
	for i in 6:
		var dir=Vector3(cos(angle+i*PI/3.),sin(angle+i*PI/3.),.073*sin(i*2.2))
		var r=radius*(1.58 if i%3==0 else .718 if i%3==1 else .435)
		if i<3 and not stab:r*=.91
		band(p+dir*r*speed,p+dir*r,.131*fade,.0,AMBER,fade*.856)
		band(p+dir*r*speed,p+dir*r*.962,.048*fade,.0,PARCHMENT,minf(1.,1.55*fade))
	if stab:
		var lip=p+line*(.19+.743*speed)
		var aft=lip-line*strength*(1.33+2.49*speed)
		for k in 2:
			var sign_y=1.-k*2.
			var point=lip
			for i in range(1,16):
				var u=i/15.
				var pos=lip.lerp(aft,u)+up*sign_y*radius*(.128*u+.5*pow(u,2.31))
				var hue=PARCHMENT.lerp(AMBER,u)
				band(point,pos,.081*fade,.107*fade,hue,fade)
				band(point-sign_y*.07*up,pos-sign_y*.07*up,.213*fade,.29*fade,WINE,fade*.38)
				point=pos
		var jet=lip-line*strength*(.45+speed)
		coil(jet,radius*.229,radius*.79,.64*radius,-.11*s,-.22+age*12.,5.88,.092*fade,PARCHMENT,fade*.766)
		band(aft-line*2.7,lip,.003,.121*fade,WINE,fade)
		band(lip-line*.44,lip+line*1.88,.141*fade,.001,PARCHMENT,fade)
	else:
		coil(p,radius*.88,radius*.481,.221,angle,a*3.,4.89,.047*fade,PARCHMENT,fade*.66)

func paint_streak(e,key,head,trace):
	var h=e.paddle.global_position
	if e.mode==10 and key>=-186. and key<=-136.:
		var trail=head
		if trail.y>.266:
			var boot=e.motor.shoe[0] if e.motor.shoe[0].global_position.y<e.motor.shoe[1].global_position.y else e.motor.shoe[1]
			trail=boot.global_position-Vector3.RIGHT*e.dir*.132
		trail.y=.059
		var scrape=sin(PI*clampf((key+186.)/50.,.0,1.))
		band(trail,trail-Vector3.RIGHT*e.dir*2.07,.096*scrape,.0,WINE,.89)
		if fposmod(key,2.11)<1.22:
			for j in 2:
				var merit=sin(t*125.+j*4.)*.5+.5
				embers.append([trail,Vector3(-e.dir*(2.77+merit*4.76),1.83+merit*2.39,sin(2.21*t)),t,.142+merit*.206,0,false])
	if trace:
		band(h.lerp(head,.211),head,.085,.042,AMBER,.721,4)
	if e.mode in [11,13,15] and e.state=="cleave":
		var beat=165. if e.mode==15 else -53. if e.mode==11 else 361.
		var pulse=1.-smoothstep(.0,10.,absf(key-beat+.6))
		if pulse>.01:
			var point=head.lerp(h,.05)
			var size=sqrt(pulse)
			band(point-Vector3.RIGHT*e.dir*5.7,point,.0,.159*size,WINE,pulse*.67,6)
			band(point-Vector3.RIGHT*e.dir*2.6,point+Vector3.RIGHT*e.dir*.64,.0,.047*size,PARCHMENT,pulse)
			coil(point,.091+.102*pulse,.29+.358*pulse,.293,-.217*e.dir,key*.641,4.3,.083*size,AMBER,pulse*.8)
