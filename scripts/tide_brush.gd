extends MeshInstance3D
# One draw per pass. Every strip follows a curved centreline in world space.
# Signed distance to its axis is interpolated across the strip, so there are
# no sprite corners. UV2.y carries the energy independently of vertex colour.
var cloth=ImmediateMesh.new()
var leaf=ShaderMaterial.new()
var open=false
var time=.0
func mount(order,clockwise=false):
	mesh=cloth
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	layers=2 if clockwise else 1
	leaf.shader=preload("res://shaders/tide_light.gdshader")
	leaf.render_priority=order
	material_override=leaf
	extra_cull_margin=6.
func empty():
	cloth.clear_surfaces()
	visible=false
func begin(t):
	time=t
	leaf.set_shader_parameter("phase",time)
	cloth.clear_surfaces()
	open=false
func finish():
	if open:cloth.surface_end()
	visible=open
	open=false
func colorize(c:Color,k:float,kind:float):
	if not open:
		cloth.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		open=true
	cloth.surface_set_color(c)
	cloth.surface_set_uv2(Vector2(kind,k))
func tip(p:Vector3,s:float,d:float):
	cloth.surface_set_uv(Vector2(s,d))
	cloth.surface_add_vertex(p)
# kind 0 silken currents, 1 the bevel of a blade, 2 foil, 3 flare, 4 breaking foam
func stroke(pts:PackedVector3Array,width:float,hue:Color,gain=1.,kind=0.,power=.62,roll=.0):
	var n=pts.size()
	if n<2 or gain<.001 or width<.0001:return
	colorize(hue,gain,kind)
	var a:Vector3
	var b:Vector3
	var old_t=.0
	for j in n:
		var t=float(j)/float(n-1)
		var u=pts[mini(j+1,n-1)]-pts[maxi(j-1,0)]
		var d=Vector3(-u.y,u.x,0.).normalized()
		if roll!=.0:d=d.rotated(u.normalized(),roll*(t-.5))
		var rad=width*pow(maxf(.0003,sin(PI*t)),power)
		var p=pts[j]-d*rad
		var q=pts[j]+d*rad
		if j>0:
			tip(a,old_t,-1.);tip(b,old_t,1.);tip(q,t,1.)
			tip(a,old_t,-1.);tip(q,t,1.);tip(p,t,-1.)
		a=p;b=q;old_t=t
func bow(a:Vector3,b:Vector3,c:Vector3,d:Vector3,w:float,hue:Color,gain=1.,kind=.0,power=.62,n=24):
	if gain<.001:return
	var p=PackedVector3Array()
	for k in n+1:p.append(a.bezier_interpolate(b,c,d,float(k)/n))
	stroke(p,w,hue,gain,kind,power)
func arc(center:Vector3,x:Vector3,y:Vector3,a:float,b:float,width:float,hue:Color,gain=1.,kind=.0,power=.65,n=36):
	if gain<=.001:return
	var p=PackedVector3Array()
	for i in n+1:
		var t=lerpf(a,b,float(i)/n)
		p.append(center+x*cos(t)+y*sin(t))
	stroke(p,width,hue,gain,kind,power)
func ray(start:Vector3,end:Vector3,width:float,hue:Color,gain:float,kind=.0):
	var axis=end-start
	if width<.0001 or gain<.001 or axis.length_squared()<.0000004:return
	colorize(hue,gain,kind)
	var crossway=Vector3(-axis.y,axis.x,.0).normalized()*width
	var mid=start+axis*.55
	tip(start,.0,.0);tip(mid+crossway,.55,1.);tip(mid-crossway,.55,-1.)
	tip(mid-crossway,.55,-1.);tip(mid+crossway,.55,1.);tip(end,1.,.0)
func glow(pos:Vector3,w:float,h:float,hue:Color,amount:float,angle=.0):
	if amount<.001 or w<.0002 or h<.0002:return
	colorize(hue,amount,3.)
	var dir=Vector3(cos(angle),sin(angle),0.)
	var side=Vector3(-dir.y,dir.x,.0)
	var previous=pos+dir*w
	var prev=Vector2.RIGHT
	var cuts=12 if w>.09 else 6
	for j in range(1,cuts+1):
		var uv=Vector2.from_angle(TAU*j/cuts)
		var p=pos+dir*(w*uv.x)+side*(h*uv.y)
		tip(pos,0.,0.);tip(previous,prev.x,prev.y);tip(p,uv.x,uv.y)
		previous=p;prev=uv
func star(pos:Vector3,r:float,hue:Color,gain:float,angle=.0):
	if gain<.001:return
	var x=Vector3(cos(angle),sin(angle),0.)*r
	var y=Vector3(-x.y,x.x,0.)*.67
	glow(pos,r*.7,r*.7,hue,gain*.41)
	ray(pos-x,pos+x,r*.108,hue,gain*1.73)
	ray(pos-y,pos+y,r*.077,Color(.82,.923,1.),gain*1.48)
func ribbon(a:PackedVector3Array,b:PackedVector3Array,hue:Color,k:float,kind=4.):
	if k<=.001 or a.size()<2:return
	colorize(hue,k,kind)
	var N=a.size()-1
	for j in N:
		var t=float(j)/N
		var v=float(j+1)/N
		tip(a[j],t,-1.);tip(b[j],t,1.);tip(b[j+1],v,1.)
		tip(a[j],t,-1.);tip(b[j+1],v,1.);tip(a[j+1],v,-1.)
