extends MeshInstance3D
# One transparent draw per actor. Paired rails describe the outside and the
# inside of a stroke in world space. The rails can curve in all three axes.
var silk=ImmediateMesh.new()
var active=false
var pen=false
var last_a:Vector3
var last_b:Vector3
var last_x:float
var last_op:float
var flow:Vector2
func _ready():
	mesh=silk
	material_override=ShaderMaterial.new()
	material_override.shader=preload("res://shaders/brocade.gdshader")
	material_override.render_priority=1
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	layers=1
	extra_cull_margin=2.
func clear():
	silk.clear_surfaces()
	active=false
func finish():
	if active:silk.surface_end()
	active=false
func begin(pigment:int,t:float):
	pen=false
	flow=Vector2(pigment,t)
func point(p:Vector3,x:float,y:float,op:float):
	silk.surface_set_color(Color(1.,1.,1.,clampf(op,0.,1.)))
	silk.surface_set_uv(Vector2(x,y))
	silk.surface_set_uv2(flow)
	silk.surface_add_vertex(p)
func pair(a:Vector3,b:Vector3,x:float,op:float):
	if pen and (op>.002 or last_op>.002):
		if not active:
			silk.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
			active=true
		point(last_a,last_x,0.,last_op)
		point(last_b,last_x,1.,last_op)
		point(a,x,0.,op)
		point(a,x,0.,op)
		point(last_b,last_x,1.,last_op)
		point(b,x,1.,op)
	pen=true
	last_a=a
	last_b=b
	last_x=x
	last_op=op
# Taper a brush over a Bezier, using exact tangents to preserve the pointed
# tip even when only the last few hundredths of the stroke remain.
func curve(a,b,c,d,from,to,width,opacity,col,t,normal=Vector3.BACK,knots=28):
	if to<=from+.002 or opacity<.005:return
	begin(col,t)
	for j in knots+1:
		var x=float(j)/knots
		var f=lerpf(from,to,x)
		var p=a.bezier_interpolate(b,c,d,f)
		var n=a.bezier_derivative(b,c,d,f).cross(normal).normalized()
		var w=n*width*pow(maxf(.0,sin(x*PI)),.713)
		pair(p+w*.28,p-w*.72,x,opacity)

func frost(power=1.):
	material_override.shader=preload("res://shaders/whitewater.gdshader")
	material_override.set_shader_parameter("noise_field",preload("res://prints/grain.png"))
	material_override.set_shader_parameter("softness",power)
