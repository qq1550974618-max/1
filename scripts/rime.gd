extends MultiMeshInstance3D
# Independent moving droplets, capillary filaments, cold mist and chips of ice.
# Position is inertial. The source can reverse direction without reversing the spray.
const CAPACITY=12288
var serial=0
var index=0
var total=0
var t0=-4.
var clock=0.
var fraction=.0
# Keep odd budgets between batches, including one-particle trail samples.
var pair_carry=0
func filigree_budget(full:int)->int:
	var available=full+pair_carry
	pair_carry=available&1
	return available>>1
var contacts=0
func _ready():
	name="Whitewater"
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data=true
	multimesh.instance_count=CAPACITY
	multimesh.visible_instance_count=0
	var pane=QuadMesh.new()
	pane.size=Vector2(2.,2.)
	multimesh.mesh=pane
	custom_aabb=AABB(Vector3(-64.,-16.,-52.),Vector3(192.,52.,104.))
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	material_override=ShaderMaterial.new()
	material_override.shader=preload("res://shaders/rime.gdshader")
	material_override.set_shader_parameter("noise_field",preload("res://prints/grain.png"))
	material_override.render_priority=9
	layers=1
func clear():
	total=0;index=0;serial=0;fraction=.0;pair_carry=0;clock=.0;t0=-4.;contacts=0
	if multimesh:multimesh.visible_instance_count=0
func tick(t):
	clock=t
	if t-t0>1.28:
		index=0;total=0
	multimesh.visible_instance_count=total
	material_override.set_shader_parameter("time",t)
func rand1():
	serial+=1
	return fposmod(sin(serial*23.017152+.918753)*36126.3117,1.)
func drop(p,v,kind,radius,life,seed1,gravity,delay,energy,ground):
	var dat=Basis(v,Vector3(clock+delay,life,gravity),Vector3(radius,seed1,1.))
	multimesh.set_instance_transform(index,Transform3D(dat,p))
	multimesh.set_instance_custom_data(index,Color(kind,seed1,energy,ground))
	index=(index+1)%CAPACITY
	total=mini(total+1,CAPACITY)
	t0=clock
func foam(a,b,root_a,root_b,k,amp,floor_y,start_time,t,filigree=false,pigment=0,intensity=1.):
	clock=t
	var length=a.distance_to(b)
	if length<.0002 or k<.019:return
	var dir=(b-a)/length
	var n=dir.cross(Vector3.BACK).normalized()
	if n.length_squared()<.01:n=Vector3.RIGHT
	var z=dir.cross(n).normalized()
	var radius=(b-root_b).normalized()
	var speed=length/maxf(.001,t-start_time)
	var force=smoothstep(2.,34.,speed)
	var bias=.36+.64*force
	fraction+=minf(length,1.85)*(157.6*amp*bias*k)
	var count=mini(int(fraction),340)
	fraction-=floorf(fraction)
	if filigree:count=filigree_budget(count)
	for i in count:
		var u=(i+rand1())/count
		var seed1=rand1()
		var j=rand1()
		var s=rand1()
		var f=rand1()
		var swirl=s*TAU*2.716 + t*16.
		var transverse=(n*sin(swirl)+z*cos(swirl))
		var type=0 if j<.635 else 1 if j<.808 else 2 if j<.903 else 3 if j<.939 else 4 if j<.994 else 5
		var deep=pow(f,2.52) if type!=4 else f
		var p=a.lerp(b,u)
		var axis=p-root_a.lerp(root_b,u)
		var spread=(.026+.304*deep)*(.5+.55*amp)
		p+=transverse*spread-axis*(deep*(.37 if type!=4 else .27)-.011)
		var flow=sin(t*28.+i*.0253+amp)
		var vel=dir*(.71+5.98*rand1()*bias)+transverse*(.461+3.68*rand1())+radius*(.42+1.6*rand1()+.88*flow)
		var delay=(1.-u)*clampf(start_time-t,-.041,.0)
		var g=2.73+9.26*s
		var life=.182+.391*rand1()
		var energy=clampf(k*(.58+rand1()*.48),.0,1.)
		var scale1=amp*(.48+1.06*rand1())
		if type==0:
			if s<.34:vel*=1.66
			life+=.127*f
		elif type==1:
			vel=vel*.48+dir*(1.32+6.77*seed1)
			life=.112+.152*f
		elif type==2:
			vel+=Vector3.UP*(.512+rand1()*2.44)
			life+=.163
		elif type==3:
			vel*=.73
			life+=.142
		elif type==4:
			vel=vel*.271+Vector3.UP*.43;g=-.724;life=.391+.33*f
			scale1*=1.052
			energy*=.63
		else:
			vel*=.39;life=.327+.392*f;g=.897
			delay+=.022
		drop(p,vel,type+(8 if filigree else 0)+pigment*16,scale1,life,seed1,g,delay,energy*intensity,floor_y)
func break_water(p,axis,floor_y,n,t,filigree=false,pigment=0):
	clock=t
	contacts+=1
	if filigree:n=filigree_budget(n)
	for i in n:
		var a=rand1()*TAU
		var w=Vector3(cos(a),sin(a),rand1()-.5)
		var v=w*(1.88+rand1()*8.32)+axis*(1.+rand1()*3.36)
		var kind=4 if i%33==9 else 3 if i%12==7 else 2 if i%6==3 else 1 if i%11<4 else 0
		var m=rand1()
		drop(p+w*rand1()*.13,v*(.267 if kind==4 else 1.),kind+(8 if filigree else 0)+pigment*16,.731+m*.96,.263+rand1()*.49,rand1(),8.97*m+.881,.052*rand1(),.57+.38*rand1(),floor_y)
