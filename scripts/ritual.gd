extends Node3D
const F=preload("res://scripts/forge.gd")
const Votive=preload("res://shaders/votive.gdshader")
const Shine=preload("res://shaders/glass.gdshader")
var rings=[]
var shards=[]
var glow
var clock=0.
var lamp
var elapsed=5.
var mode=-1
var duration=1.
var side=1.
var width=1.
func v(x,y,z):return Vector3(x,y,z)
func _ready():
	var mesh=QuadMesh.new()
	for i in 3:
		var m=F.shader(Votive)
		var part=F.put(self,mesh,m)
		rings.append(part)
	glow=F.put(self,mesh,F.shader(Shine,{"power":3.05,"colour":Color("ff963d"),"strength":1.11}))
	lamp=F.lamp(self,Vector3.BACK*.13,Color("ff7836"),.0,3.65)
	var gold=F.mat(Color("ffcca1"),true,1.73)
	var glass=F.mat(Color("9ed9ff"),true,1.1)
	var red=F.mat(Color("cb2644"),true,.16)
	var shape=F.lathe([[-.56,.018,.018],[-.22,.188,.066],[.22,.236,.052],[.5,.003,.003]],5)
	for i in 53:
		var p=F.put(self,shape,[gold,glass,red][i%3])
		shards.append([p,i*2.39996,.6+.4*sin(i*34.),1.12+.42*sin(i*18.)])
	visible=false
func trigger(effect,pos,f):
	mode=effect
	elapsed=0.
	duration=[.459,.749,1.51,.82][mode]
	width=[.83,1.16,3.18,1.73][mode]
	side=f
	position=pos
	visible=true
	for i in 3:
		var col=Color("f7833f") if mode>=2 else Color("56cfff")
		if i==1:col=Color("ffb637")
		rings[i].material_override.set_shader_parameter("ink",col)
	lamp.position=v(.0,.0,.12)
	lamp.light_color=Color("ff9937") if mode>=2 else Color("67bfff")
func tick(dt,girl):
	clock+=dt
	elapsed+=dt
	var u=minf(1.,elapsed/duration)
	if u>=1.:
		visible=false
		lamp.light_energy=0.
		return
	var ult=mode==2
	var det=window(u,.412,.462,.491,.628) if ult else sin(u*PI)
	var s=width*(.061+.79*pow(smoothstep(.0,.43,u),.55)+.23*u+.18*det)
	var amp=smoothstep(.0,.152,u)*(1.-smoothstep(.58,1.,u))
	var focus=smoothstep(.412,.492,u) if ult else .0
	if ult:
		position=girl.position+v(.0,1.134,-.072)
		var early=window(u,.0,.14,.408,.491)
		var link=girl.grip
		glow.position=(link-position)*early
		lamp.position=(link-position)*early
	elif mode==0:
		if u<.495:position=girl.grip
		glow.position=Vector3.ZERO
	else:glow.position=Vector3.ZERO
	for i in 3:
		var p=rings[i]
		var m=p.material_override
		m.set_shader_parameter("t",clock*1.43+u*1.64)
		var rise=smoothstep(.071+i*.088,.211+i*.101,u) if ult else 1.
		m.set_shader_parameter("dissolve",amp*rise*([.813,.59,.352][i] if ult else .88)*(1.-.349*focus))
		m.set_shader_parameter("gust",det*.49)
		p.visible=i==0 or ult or mode==3 and i==1
		p.position=v(0,.14 if i==0 and ult else .0,-1.33 if i==0 else -.26)
		p.scale=Vector3.ONE*s*[2.14,1.46,2.62][i]
		p.rotation=Vector3(.0,.04*u,.55*u)
		if mode<2:
			p.rotation.y=.74*side;p.position.z=.12
		if i==1:
			p.rotation=Vector3(1.546,.79*u,.0)
			p.position=v(0,-1.07,.0)
		if i==2:
			p.position.z=-.69
			p.rotation=Vector3(1.082,.51+u,.14)
	glow.scale=Vector3.ONE*(1.84*s+det)
	glow.position.z+=.094
	glow.material_override.set_shader_parameter("strength",(.162*amp+.21*det) if ult else .201*amp+.248*det)
	lamp.light_energy=2.8*amp+5.26*det
	for j in shards.size():
		var a=shards[j]
		var part=a[0]
		part.visible=ult or j<20
		var theta=a[1]+u*side*2.23
		var radius=width*(.35+a[2])*(.29+u*1.36)
		part.position=v(radius*cos(theta),sin(theta)*radius*.8+u*.51,a[3]*sin(theta*3.+u)*.78)
		part.rotation=Vector3(4.*a[3]*u,a[1]+u*7.1,theta-1.3)
		part.scale=Vector3.ONE*maxf(.001,amp*.22*a[3]*minf(1.41,width))
func window(x,a,b,c,d):return smoothstep(a,b,x)*(1.-smoothstep(c,d,x))
