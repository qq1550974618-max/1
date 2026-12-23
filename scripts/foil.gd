extends MeshInstance3D
# One additive stream, in world space. Edges, splinters and traces all
# share the main camera's reconstructed character depth buffer.
var ink=ImmediateMesh.new()
var open=false
var white=Color(1.,.955,.861)
var blue=Color(.33,.901,1.)
var gold=Color(1.,.65,.21)
var flame=Color(1.,.246,.054)
var lilac=Color(.696,.482,1.)
var rose=Color(1.,.143,.307)
var mint=Color(.34,1.,.87)
var ice=Color(.725,.941,1.)
var norm=Vector3.BACK
func _ready():
	mesh=ink
	material_override=ShaderMaterial.new()
	material_override.shader=preload("res://shaders/lucent.gdshader")
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	layers=1
	extra_cull_margin=2.
func start():
	ink.clear_surfaces()
	open=false
func end():
	if open:ink.surface_end()
	open=false
func vt(p,c,a,h=.5,w=.5):
	if not open:
		ink.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		open=true
	ink.surface_set_color(Color(c,clampf(a,0.,1.)))
	ink.surface_set_uv(Vector2(w,h))
	ink.surface_add_vertex(p)
func patch(a,b,c,d,tint,power,tail=1.,tapered=true):
	var c0=0. if tapered else .5
	var c1=1. if tapered else .5
	vt(a,tint,power,c0)
	vt(b,tint,power,c1)
	vt(c,tint,power*tail,c1)
	vt(a,tint,power,c0)
	vt(c,tint,power*tail,c1)
	vt(d,tint,power*tail,c0)
func thread(a,b,width,col,level,tail=.9,fine=.72):
	var n=(b-a).cross(norm).normalized()*width
	patch(a-n,a+n,b+n*fine,b-n*fine,col,level,tail)
func glow(pos,x,y,tone,light,ang=.0):
	if light<.005:return
	var ax=Vector3(cos(ang),sin(ang),0)*x
	var ay=Vector3(-sin(ang),cos(ang),0)*y
	vt(pos-ax-ay,tone,light,0.,0.)
	vt(pos+ax-ay,tone,light,0.,1.)
	vt(pos+ax+ay,tone,light,1.,1.)
	vt(pos-ax-ay,tone,light,0.,0.)
	vt(pos+ax+ay,tone,light,1.,1.)
	vt(pos-ax+ay,tone,light,1.,0.)
func gem(pos,x,y,col,amt,ang=.0):
	var ax=Vector3(cos(ang),sin(ang),0)*x
	var ay=Vector3(-sin(ang),cos(ang),0)*y
	patch(pos-ay,pos+ax,pos+ay,pos-ax,col,amt,.36,false)
func bead(pos,w,col,g=.95,ang=.0):
	glow(pos,w*1.82,w*1.82,col,.37*g)
	glow(pos,w*2.29,w*.13,white,.84*g,ang)
	glow(pos,w*.14,w*1.56,col,g,ang)
	gem(pos,w*.396,w*.145,white,g,ang)
func ellipse(pos,rx,ry,z0,z1,sw,thickness,tone,power,steps=28,offset=.0,arc=TAU):
	var u=Vector3(cos(sw),sin(sw),z0).normalized()
	var v=Vector3(-sin(sw),cos(sw),z1).normalized()
	var p1=pos+u*(rx*cos(offset))+v*(ry*sin(offset))
	var last_delta=(u*cos(offset)+v*sin(offset))*thickness
	for i in range(1,steps+1):
		var a=offset+arc*i/steps
		var p2=pos+u*(rx*cos(a))+v*(ry*sin(a))
		var delta=(u*cos(a)+v*sin(a))*thickness
		patch(p1-last_delta,p1+last_delta,p2+delta,p2-delta,tone,power)
		p1=p2
		last_delta=delta
