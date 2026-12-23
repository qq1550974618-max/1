extends RefCounted
# Mesh construction. Units in the nave are metres; character rig uses its own local units.
static func joint(p:Node, v=Vector3.ZERO)->Node3D:
	var n=Node3D.new()
	n.position=v
	p.add_child(n)
	return n

static func put(p:Node,m:Mesh,mat:Material,v=Vector3.ZERO,shadow=false)->MeshInstance3D:
	var o=MeshInstance3D.new()
	o.mesh=m
	o.material_override=mat
	o.position=v
	if not shadow:o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.add_child(o)
	return o

static func shader(code,par={}):
	var a=ShaderMaterial.new()
	a.shader=code
	for k in par:a.set_shader_parameter(k,par[k])
	return a

static func mat(col,unlit=false,glow=0.0)->StandardMaterial3D:
	var m=StandardMaterial3D.new()
	m.albedo_color=col
	m.roughness=.83
	if unlit:m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	if glow:
		m.emission_enabled=true
		m.emission=col
		m.emission_energy_multiplier=glow
	return m

static func box(p,v,d,mat,shadow=false):
	var m=BoxMesh.new()
	m.size=d
	return put(p,m,mat,v,shadow)

static func ball(p,v,d,mat,h=14,t=8):
	var mesh=SphereMesh.new()
	mesh.radial_segments=h
	mesh.rings=t
	var o=put(p,mesh,mat,v)
	o.scale=d
	return o

static func tube(p,v,r,h,mat,top=-1.0,n=12):
	var m=CylinderMesh.new()
	m.height=h
	m.radial_segments=n
	m.rings=1
	m.bottom_radius=r
	m.top_radius=r if top<0 else top
	return put(p,m,mat,v)

static func along(o,a,b):
	var up=(b-a).normalized()
	if up.length_squared()<.1:return
	var side=up.cross(Vector3.FORWARD)
	if side.length_squared()<0.0001:side=up.cross(Vector3.RIGHT)
	side=side.normalized()
	o.transform=Transform3D(Basis(side,up,side.cross(up)),(a+b)*.5)
	o.scale.y=maxf(.0001,a.distance_to(b))

static func rod(p,a,b,r,mat,r2=-1.0,n=7):
	var o=tube(p,Vector3.ZERO,r,1,mat,r2,n)
	along(o,a,b)
	return o

static func torus(p,v,r,w,mat,n=48):
	var m=TorusMesh.new()
	m.inner_radius=r-w
	m.outer_radius=r+w
	m.rings=n
	m.ring_segments=6
	return put(p,m,mat,v)

# Mesh of elliptical rings. Each entry holds height, width radius, depth radius and optional lateral and depth offsets.
static func lathe(rows:Array,count=32,folds=0,flute=0.0):
	var vv=PackedVector3Array()
	var tex=PackedVector2Array()
	var inds=PackedInt32Array()
	for j in rows.size():
		var row=rows[j]
		for k in range(count+1):
			var u=float(k)/count
			var th=TAU*u
			var mul=1.+flute*cos(folds*th)
			vv.push_back(Vector3(row[1]*sin(th)*mul+(row[3] if row.size()>3 else 0.),row[0],row[2]*cos(th)*mul+(row[4] if row.size()>4 else 0.)))
			tex.push_back(Vector2(u,float(j)/(rows.size()-1)))
			if j>0 and k<count:
				var i=(j-1)*(count+1)+k
				inds.append_array(PackedInt32Array([i,i+count+1,i+1,i+1,i+count+1,i+count+2]))
	var ns=PackedVector3Array()
	ns.resize(vv.size())
	for i in range(0,inds.size(),3):
		var a=inds[i]
		var b=inds[i+1]
		var d=inds[i+2]
		var normal=(vv[d]-vv[a]).cross(vv[b]-vv[a]).normalized()
		ns[a]+=normal
		ns[b]+=normal
		ns[d]+=normal
	for j in rows.size():
		var i=j*(count+1)
		ns[i]+=ns[i+count]
		ns[i+count]=ns[i]
	for i in ns.size():
		ns[i]=ns[i].normalized()
		if ns[i].length_squared()<.1:ns[i]=Vector3.UP
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX]=vv
	arr[Mesh.ARRAY_NORMAL]=ns
	arr[Mesh.ARRAY_TEX_UV]=tex
	arr[Mesh.ARRAY_INDEX]=inds
	var m=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	return m

static func lamp(p,v,col,e,r)->OmniLight3D:
	var li=OmniLight3D.new()
	li.position=v
	li.light_color=col
	li.light_energy=e
	li.omni_range=r
	li.omni_attenuation=1.55
	p.add_child(li)
	return li

# Static repeating architectural elements are batched by material and shape.
var buckets={}
var cubes=BoxMesh.new()
var cyl=CylinderMesh.new()
var cone=CylinderMesh.new()
var leaf=SphereMesh.new()
var quad=QuadMesh.new()
func _init():
	cyl.height=1.
	cyl.radial_segments=10
	cyl.rings=1
	cone.height=1.
	cone.top_radius=0
	cone.radial_segments=8
	cone.rings=1
	leaf.radial_segments=7
	leaf.rings=4

func add(mesh,m,v,d,tint=Color.WHITE,basis=Basis.IDENTITY):
	if not buckets.has(m):buckets[m]={}
	if not buckets[m].has(mesh):buckets[m][mesh]=[]
	buckets[m][mesh].append([Transform3D(basis.scaled_local(d),v),tint])

func block(m,v,d,tint=Color.WHITE,basis=Basis.IDENTITY):
	add(cubes,m,v,d,tint,basis)

func beam(m,a:Vector3,b:Vector3,r,depth=0.,tint=Color.WHITE):
	var up=(b-a).normalized()
	var x=up.cross(Vector3.FORWARD)
	if x.length_squared()<.001:x=up.cross(Vector3.RIGHT)
	x=x.normalized()
	add(cubes,m,(a+b)*.5,Vector3(r,a.distance_to(b)+r*.12,depth if depth else r),tint,Basis(x,up,x.cross(up)))

func flush(parent):
	# Cull groups of props in world space; a column of far-off ivy should not
	# force every single plant in the level into the colour and reflection passes.
	for matl in buckets:
		for mesh in buckets[matl]:
			var all_items=buckets[matl][mesh]
			if all_items.size()<132:
				draw_group(parent,mesh,matl,all_items)
				continue
			var regions={}
			for it in all_items:
				var at=it[0].origin
				var zone=Vector2i(floori(at.x/11.5),floori(at.z/18.0))
				if not regions.has(zone):regions[zone]=[]
				regions[zone].append(it)
			for zone in regions:draw_group(parent,mesh,matl,regions[zone])
	buckets.clear()

func draw_group(parent,mesh,matl,list):
	var mm=MultiMesh.new()
	mm.mesh=mesh
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.instance_count=list.size()
	for i in list.size():
		mm.set_instance_transform(i,list[i][0])
		mm.set_instance_color(i,list[i][1])
	var o=MultiMeshInstance3D.new()
	o.multimesh=mm
	o.material_override=matl
	o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(o)
