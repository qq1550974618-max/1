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
	extra_cull_margin=12.
	material_override.render_priority=12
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

func break_sigil(h):
	var p=h.p
	var d=h.dir
	var t=h.t
	var a=1.-smoothstep(.006,.147,t)
	var u=clampf(t/.45,.0,1.)
	var k=1.-smoothstep(.036,.437,t)
	var bloom=1.-pow(1.-u,3.)
	# A white hot shear plane, followed by expanding cracks at thaw.
	var hand=h.origin
	var pivot=h.socket
	pivot.z=p.z
	var shear=p.lerp(pivot,.671)
	shear+=Vector3(-d*.095,.137,.0)*sin(PI*clampf(t/.182,.0,1.))
	thread(p,shear,.037,ice,k*.72)
	thread(shear,pivot,.021,gold,k*.93)
	var turn_angle={0:.116,2:1.104,3:-.452}.get(h.shape,.116)
	thread(hand,p,.034,white,.72*a,.81,.67)
	var chip=1.-smoothstep(.12,.39,t)
	for j in 3:
		var theta=(j-1)*.485
		var initial=Vector3(d*cos(theta),sin(theta),.0)
		var q=p+initial*(.256+.897*bloom)
		thread(q,q+initial*(.98+.44*chip),.017,ice,chip,.06,.14)
	var v=Vector3(d*cos(turn_angle),sin(turn_angle),.0)
	var n=Vector3(-d*v.y,cos(turn_angle),.0)
	glow(p+v*.64,1.736,.066,white,a*.55,d*turn_angle)
	glow(p,.168,.29,gold,.27*a)
	thread(p-v*.463,p+v*(2.132+1.71*bloom),.038,Color("ffe9ae"),a,.76,.11)
	for side in [-1.,1.]:
		var edge=p+n*side*(.876+1.24*bloom)
		thread(p,edge,.037,ice,k*.95,.38,.09)
		for j in 6:
			var r=.52+.43*sin(j*17.4+side)
			var aim=Vector3(d*cos((j+.71)*.478),side*sin((j+.71)*.478),.0)
			var q=p+v*side*bloom*.174+aim*.051
			var exit=q
			for i in 4:
				var f=(i+1.)/4.
				exit=p+aim*(.352+1.99*r+1.035*bloom)*f+v*sin(i*3.71+j*14.47)*.162*f
				exit.y=maxf(p.y-1.194,exit.y)
				thread(q,exit,(.013+.016*r)*(1.-.67*f),ice if j%2 else gold,k,.91,.77)
				q=exit
			var angle=atan2(aim.y,aim.x)
			gem(exit,.173*r*k,.051*k,white,k,angle+u)
	for i in 18:
		var angle=(i*.63)+.114
		var dir=Vector3(cos(angle),sin(angle),.0)
		var q=p+dir*(.23+bloom*(1.84+.52*sin(i*5.72)))+v*.77*bloom
		thread(q-dir*(.36+.18*k),q,.024*k,gold if i%3 else ice,k,.04,.18)
