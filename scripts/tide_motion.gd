extends RefCounted
# One timeline for controller translation, 35 joint transforms, face and cloth.
# The source in tools/tide_v2.cjs is the corrected aerial performance.
const NAMES=["filament","longbow","canticle"]
const START=[0,211,457]
const LENGTH=[54,245,415]
const STRIDE=428
const REFLECT=Vector3(-1,1,1)
const RATE=60.
var buffer:PackedFloat32Array
var base=0
var alpha=.0
var side=1
var nodes=[]
var rest=[]
var exits=[]
var release=0.
var was=-1
var cache_leg=[]
var exit_leg=[]
var gaze=.0
func _init():
	buffer=FileAccess.get_file_as_bytes("res://scripts/tide.bin").to_float32_array()
	assert(buffer.size()==873*STRIDE)
func cue(id,t):
	var tick=clampf(t,.0,LENGTH[id]-.0001)
	var whole=floori(tick)
	base=(START[id]+whole)*STRIDE
	alpha=tick-whole
func scalar(ix:int)->float:
	return lerpf(buffer[base+ix],buffer[base+ix+STRIDE],alpha)
func motion(id,t)->Vector2:
	cue(id,t)
	return Vector2(scalar(0),scalar(1))
func joint(j:int)->Transform3D:
	var i=8+j*12
	var a=Transform3D(Basis(triple(i+3),triple(i+6),triple(i+9)),triple(i))
	if side<0:
		a.origin*=REFLECT
		a.basis=Basis(-a.basis.x*REFLECT,a.basis.y*REFLECT,a.basis.z*REFLECT)
	return a
func triple(ix:int)->Vector3:
	return Vector3(scalar(ix),scalar(ix+1),scalar(ix+2))
func bind(g):
	nodes=[g.stem,g.torso,g.nape,g.heads]
	nodes.append_array(g.heads.loose)
	for i in 2:
		var a=g.arms[i]
		var l=g.legs[i]
		nodes.append_array([g.heads.ears[i],g.heads.strands[i],g.streamers[i],a[0],a[1],a[2]])
		for j in 5:nodes.append(a[2].get_child(j+1))
		nodes.append_array([l[0],l[2],l[3]])
	rest.resize(nodes.size())
	exits.resize(nodes.size())
func begin_frame():
	# Restore the unmodified locomotion layer before the walk IK is solved.
	if rest.is_empty() or rest[0]==null:return
	for i in nodes.size():nodes[i].transform=rest[i]
	rest[0]=null
func reset():
	begin_frame()
	was=-1
	release=.0
func clean_pose(a:Transform3D)->Transform3D:
	var mag=a.basis.get_scale()
	a.basis=a.basis.orthonormalized().scaled_local(mag)
	return a
func perform(g,dt,act,u,dir):
	var id=NAMES.find(act)
	if id<0 and was<0 and release<=.0:return .0
	if nodes.is_empty():bind(g)
	if id<0 and was>=0:
		release=1.
		was=-1
		exit_leg=cache_leg.duplicate()
	if id<0:release=maxf(.0,release-dt*(15. if act!="" else 9.5))
	var w=smoothstep(.0,1.,release)
	if id>=0:
		side=dir
		var t=u*LENGTH[id]
		cue(id,t)
		w=smoothstep(.0,8.,t)*(1.-smoothstep(LENGTH[id]-22.,float(LENGTH[id]),t))
		was=id
		release=0.
		gaze=scalar(6)
	if w<=.00001:return .0
	var entered=side>=0
	for j in nodes.size():
		var k=j
		if not entered and j>=7:k=j+14 if j<21 else j-14
		var node=nodes[k]
		rest[k]=node.transform
		var dst:Transform3D
		if id>=0:
			dst=clean_pose(joint(j))
			if j==0:
				dst.origin*=.002
				dst.basis=dst.basis.scaled_local(Vector3.ONE*.002)
			# Upper leg mesh is a single skinned piece spanning the knee.
			if j==18 or j==32:dst.basis=Basis.IDENTITY
		else:dst=exits[k]
		node.transform=rest[k].interpolate_with(dst,w) if w<.9999 else dst
		if id>=0:exits[k]=node.transform
	cache_leg.clear()
	for j in 2:
		var i=j if entered else 1-j
		var l=g.legs[i]
		var m=l[0].material_override
		var above:Basis
		var below:Basis
		var fit:Vector2
		if id>=0:
			above=joint(18+j*14).basis
			below=joint(19+j*14).basis
			fit=Vector2(above.y.length(),below.y.length())
			above=above.orthonormalized()
			below=below.orthonormalized()
		else:
			above=exit_leg[j][0]
			below=exit_leg[j][1]
			fit=exit_leg[j][2]
		var a:Basis=m.get_shader_parameter("above")
		var b:Basis=m.get_shader_parameter("below")
		var f:Vector2=m.get_shader_parameter("fit")
		above=a.slerp(above,w);below=b.slerp(below,w);fit=f.lerp(fit,w)
		cache_leg.append([above,below,fit])
		m.set_shader_parameter("above",above)
		m.set_shader_parameter("below",below)
		m.set_shader_parameter("fit",fit)
		l[1].position=l[0].position
		g.foot_points[i]=l[3].global_position
		g.planted[i]=false
	g.grip=g.arms[1 if entered else 0][2].to_global(Vector3(0,-29,6))
	g.heads.portrait.set_shader_parameter("eyelid",gaze*w)
	if id>=0:
		g.heads.portrait.set_shader_parameter("resolve",(.22 if id==2 else .71)*w)
		g.heads.portrait.set_shader_parameter("look_up",(-.37*scalar(7) if id==2 else .04)*w)
		g.heads.portrait.set_shader_parameter("breath",(.21+.46*scalar(7))*w)
		g.dance.gather_knees=lerpf(g.dance.gather_knees,.68*scalar(7),w)
		g.dance.spin=lerpf(g.dance.spin,scalar(4),w)
		return scalar(2)*w
	return .0
