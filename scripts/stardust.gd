extends MultiMeshInstance3D
# A world-space particle queue for moving sources. Sample each new arc by
# distance, then let the GPU integrate drag, curl, gravity and orientation.
# Only a birth writes instance data. The game clock also freezes on hit stop.
const LIMIT=3072
var index=0
var total=0
var serial=0
var clock=.0
var last_birth=-9.
var carry=.0
func _ready():
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data=true
	multimesh.instance_count=LIMIT
	multimesh.visible_instance_count=0
	var quad=QuadMesh.new()
	quad.size=Vector2.ONE*2.
	multimesh.mesh=quad
	custom_aabb=AABB(Vector3(-64.,-23.,-44.),Vector3(174.,61.,92.))
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	material_override=ShaderMaterial.new()
	material_override.shader=preload("res://shaders/cascade.gdshader")
	material_override.render_priority=18
	layers=1
func reset():
	index=0;total=0;serial=0;carry=.0;clock=.0;last_birth=-9.
	if multimesh:multimesh.visible_instance_count=0
func show_time(t):
	clock=t
	if clock-last_birth>1.46:
		total=0;index=0
	multimesh.visible_instance_count=total
	material_override.set_shader_parameter("beat",t)
func rnd():
	serial+=1
	return fposmod(sin(serial*17.22419+91.25)*43957.8356,1.)
func birth(p,v,shade,size,du,type,seed1,accel=.0,delay=.0):
	var dat=Basis(v,Vector3(clock+delay,du,accel),Vector3(size,seed1,1.))
	multimesh.set_instance_transform(index,Transform3D(dat,p))
	multimesh.set_instance_custom_data(index,Color(shade,type,seed1,size))
	index=(index+1)%LIMIT
	total=mini(total+1,LIMIT)
	last_birth=clock
func spray(a,b,root_a,root_b,tint,k,scale1=1.):
	var sweep=b-a
	var distance=sweep.length()
	if distance<.001 or k<.076:return
	var line=sweep/distance
	var axis=(b-root_b).normalized()
	var across=line.cross(Vector3.BACK)
	carry+=minf(distance,2.13)*35.*k*scale1
	var count=mini(66,int(carry))
	carry-=count
	for i in count:
		var u=(i+rnd())/count
		var r=rnd()
		var seed1=rnd()
		var pos=root_a.lerp(root_b,u).lerp(a.lerp(b,u),.294+.759*pow(r,.371))
		var drift=across*(rnd()-.53)+Vector3.BACK*(seed1-.5)
		var velocity=line*(.81+3.83*rnd())+drift*(2.56+rnd())+axis*(rnd()*2.147-1.027)
		var variety=rnd()
		var type=0 if variety<.324 else 1 if variety<.847 else 2 if variety<.951 else 3
		var color=tint if rnd()>.241 else 2
		if type==2:velocity=velocity*.67+Vector3.UP*1.638
		birth(pos+drift*.123,velocity,color,(.63+.82*rnd())*scale1,.169+.322*rnd()+(.251 if type==2 else .0),type,seed1,1.71+3.16*rnd())
func burst(p,tint,direction,n,speed=1.,scale1=1.,delay=.0,fixed_hue=false):
	var axis=direction.normalized()
	for i in n:
		var a=rnd()*TAU
		var seed1=rnd()
		var v=Vector3(cos(a),sin(a),.81*rnd()-.4)
		var type=0 if seed1<.431 else 1 if seed1<.741 else 2 if seed1<.928 else 3
		var vel=(v*(2.+7.481*rnd())+axis*(.34+3.1*rnd()))*speed
		if type==2:vel=vel*.61+Vector3.UP*2.11
		var color=tint if rnd()>.214 or fixed_hue else 2
		birth(p+v*rnd()*.241,vel,color,(.71+.889*rnd())*scale1,.211+.351*rnd()+(.289 if type==2 else .0),type,rnd(),2.376+rnd()*4.829,delay*rnd())
