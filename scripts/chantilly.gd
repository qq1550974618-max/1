extends MeshInstance3D
# Handheld original costume prop. Real pleats fold about a pin at the hand.
# Ribbons and the brass drop hang in world gravity, independently of the silk.
var shape=ImmediateMesh.new()
var power=.0
var kind=0
var end_point=Vector3.ZERO
func _ready():
	mesh=shape
	material_override=ShaderMaterial.new()
	material_override.shader=preload("res://shaders/lace.gdshader")
	material_override.render_priority=12
	layers=1
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func vertex(p,u,v):
	shape.surface_set_color(Color(1.,1.,1.,power))
	shape.surface_set_uv(Vector2(u,v))
	shape.surface_set_uv2(Vector2(kind,.0))
	shape.surface_add_vertex(p)
func strip(a,b,c,d,u=.0,v=1.):
	vertex(a,u,.0);vertex(b,u,1.);vertex(c,v,1.)
	vertex(a,u,.0);vertex(c,v,1.);vertex(d,v,.0)
func pin(p,dx,dy):
	kind=3
	strip(p-dx-dy,p-dx+dy,p+dx+dy,p+dx-dy)
func gate(t,a,b,c,d):return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))
func show_prop(h,t,side):
	power=gate(t,2.165,2.353,5.431,5.784)
	visible=power>.003
	end_point=h.grip
	if not visible:return
	var flick=gate(t,2.568,2.966,3.135,3.365)+gate(t,3.295,3.681,3.946,4.315)+gate(t,4.492,4.742,5.129,5.561)
	var raise_hand=gate(t,2.546,2.756,2.834,3.019)+gate(t,3.888,4.188,4.47,4.738)
	var forward=gate(t,2.728,3.013,3.276,3.493)+gate(t,4.541,4.791,5.168,5.407)
	var spin=gate(t,3.517,3.889,4.126,4.294)
	var yaw=side*(.542-.64*forward+.139*sin(t*9.33))
	var tilt=.125*sin(t*10.7)+.43*flick
	var axes=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,tilt)
	axes=axes.slerp(h.torso.global_basis.orthonormalized(),spin)
	var a=-2.648-.348*sin(7.*t-1.447)-1.63*raise_hand+2.317*forward-.899*spin
	var start=h.grip+axes.z*.037
	var spread=(.316+.491*flick+.034*sin(t*13.))*power
	var radius=(.375+.054*flick)*(.47+.53*power)
	var basis_x=axes.x*side
	var basis_y=axes.y
	var behind=start
	var old=start
	var knot=start
	kind=0
	shape.clear_surfaces()
	shape.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var direction=basis_x*cos(a)+basis_y*sin(a)
	start-=direction*.014
	var len=radius*.942
	end_point=start+direction*len
	for i in 49:
		var u=i/48.
		var q=a+spread*(u*2.-1.)
		var rib=basis_x*cos(q)+basis_y*sin(q)
		var delta=rib*radius-axes.z*.017*(1.-absf(1.-.5*(i%4)))
		var tip=start+delta
		var foot=start+delta*.066
		if i>0:strip(behind,old,tip,foot,(i-1.)/48.,u)
		if i==45:knot=start+delta*.677+axes.z*.011
		old=tip;behind=foot
	pin(start+direction*.044*radius+axes.z*.009,axes.x*.014,axes.y*.014)
	var normal=axes.z
	var cross_axis=basis_x*.047
	var fall=Vector3.DOWN
	var sag=fall*.043+axes.z*.008
	kind=1
	for sig in [-1.,1.]:
		var loop=knot+sig*cross_axis+sag*.171
		strip(knot-sag*.122,knot+sag*.132,loop+sag*.638,loop-sag*.457)
		var tail=knot+sig*cross_axis*.63+sag*(1.307+.251*sig)+normal*.005
		strip(knot-cross_axis*.094,knot+cross_axis*.153,tail+cross_axis*.377,tail-cross_axis*.258)
	pin(knot+normal*.005,basis_x*.015,basis_y*.015)
	var angle=.735*sin(t*13.7)*flick+.131*sin(t*8.7)-.414*side*forward
	var drop=Vector3(sin(angle),-cos(angle),.112).normalized()
	var c=knot+drop*.083
	kind=4
	strip(knot-cross_axis*.032,knot+cross_axis*.032,c+cross_axis*.027,c-cross_axis*.027)
	pin(c,axes.x*.012,axes.y*.012)
	kind=2
	var fringe=Vector3(-drop.y,drop.x,.0)*.024
	var finish=c+drop*.087
	strip(c-fringe*.282,finish-fringe,finish+fringe,c+fringe*.282)
	shape.surface_end()
