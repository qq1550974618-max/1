extends MeshInstance3D
# Birds behind the rail, in front of the glazed galleries. Both shoulders,
# elbows and each outer feather bend through a different plane in a wingbeat.
var stream=ImmediateMesh.new()
var wakes=[-1.,-1.,-1.,-1.]
const roosts=[[.24,4.61,-1,6,1.18],[9.31,12.57,1,8,1.57],[24.43,29.93,-1,7,1.48],[38.13,45.32,1,10,1.68]]
var born=false
var dark=Color(.019,.037,.084)
var light=Color(.46,.66,.78)
var bronze=Color(.89,.61,.32)
var base=dark
var rim=light
var tilt=Basis.IDENTITY
var home=Vector3.ZERO
var depth=.0
var opacity=.0
var weight=.0
func _ready():
	name="TranseptSwifts"
	mesh=stream
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	layers=1
	extra_cull_margin=1.
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://shaders/vesper.gdshader")
	mat.render_priority=-88
	material_override=mat
func point(x,y,z):return home+tilt*Vector3(x,y,z)
func tri(a,b,c,shade,tone):
	if not born:
		stream.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		born=true
	stream.surface_set_color(Color(shade,opacity))
	stream.surface_add_vertex(a)
	stream.surface_set_color(Color(tone,opacity))
	stream.surface_add_vertex(b)
	stream.surface_add_vertex(c)
func swift(origin,t,side,amp,j,warm):
	var yaw=.89+.43*sin(j*.6+t*.72)
	tilt=Basis(Vector3.UP,yaw*side)*Basis(Vector3.RIGHT,-.26+.063*sin(t*1.17))*Basis(Vector3.BACK,.52*sin(t*2.7+j))
	tilt=tilt.scaled(Vector3.ONE*amp)
	home=origin
	base=dark.lerp(light,.19+.093*sin(t*2.13+j))
	rim=base.lerp(bronze if warm else light,.49+.257*sin(j+t*2.71))
	var a=point(.0,.033,.513)
	var b=point(.0,.126,.162)
	var underside=point(.0,-.131,-.103)
	var tail=point(.0,.0,-.627)
	var t1=t*(13.+2.11*sin(j))+j*7.7+.55*sin(t*3.71)
	var high=sin(t1)
	var delay=sin(t1-1.224)
	for f in [-1.,1.]:
		var chest=point(f*.161,.0,.073)
		tri(a,b,chest,rim,base)
		tri(chest,b,tail,rim,base)
		tri(a,chest,underside,base,dark)
		tri(chest,tail,underside,base,dark)
		tri(underside,tail,point(f*.272,-.037,-.867),dark,base)
		var elbow=point(f*(.64-.12*high*high),.562*high,.11)
		var tip=point(f*(1.16-.153*delay*delay),.612*high+.431*delay,-.36+.237*delay)
		var back=point(f*.592,.34*high+.13*delay,-.337)
		tri(chest,elbow,back,base,rim)
		tri(chest,back,tail,base,dark)
		tri(elbow,tip,back,rim,base)
		for k in 4:
			var v=float(k)/4.
			var end=tip.lerp(back,v)+tilt*Vector3(f*.13*(1.-v),-.071,-.164)
			tri(elbow,end,tip.lerp(back,v+.303),base,rim)
func flight(t,player):
	stream.clear_surfaces()
	born=false
	for i in roosts.size():
		var row=roosts[i]
		if t<wakes[i] or player.x<row[0]-4.:wakes[i]=-1.
		if wakes[i]<.0 and player.x>row[0] and player.x<row[0]+4.8:wakes[i]=t
		if wakes[i]<.0:continue
		var phase=t-wakes[i]
		if phase>8.:continue
		var side=row[2]
		for j in row[3]:
			var u=phase-(j*.173+.084*sin(j*5.1))
			if u<=.0 or u>6.67:continue
			opacity=.89*smoothstep(.0,.411,u)*(1.-smoothstep(4.07,6.41,u))
			var index=float(j)+i*23.2
			var x=row[1]+1.487*cos(index*2.72)+side*((2.79+.271*sin(j*3.7))*u+.3*sin(u*1.48+j))
			var y=.38+row[4]*(1.-exp(-2.96*u))+(.92+.24*cos(j*5.82))*u+.233*sin(4.*u+j)+.373*cos(index)
			var z=-5.143-.59*sin(index)-.86*u
			var s=(.17+.055*sin(index*8.1))*(.92+.11*cos(u))
			swift(Vector3(x,y,z),u,side,s,index,i==3 or i==1)
	if born:stream.surface_end()
func roost():
	for i in 4:wakes[i]=-1.
	stream.clear_surfaces()
