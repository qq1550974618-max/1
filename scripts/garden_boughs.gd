extends RefCounted
# Branches seen from the other bank, out of focus in front of the path.
# Each fork and spray has real depth. No repeated strip is tied to the camera.
const F=preload("res://scripts/forge.gd")
var rng=RandomNumberGenerator.new()
var points=PackedVector3Array()
var attrs=PackedColorArray()
var uv=PackedVector2Array()
var index=PackedInt32Array()

func card(origin,axis,cross_axis,data):
	var n=points.size()
	points.append_array(PackedVector3Array([origin-cross_axis-axis,origin+cross_axis-axis,origin+cross_axis+axis,origin-cross_axis+axis]))
	uv.append_array(PackedVector2Array([Vector2(-1,-1),Vector2(1,-1),Vector2.ONE,Vector2(-1,1)]))
	index.append_array(PackedInt32Array([n,n+1,n+2,n,n+2,n+3]))
	for j in 4:attrs.append(data)

func limb(a,b,width,seed):
	var axis=(b-a).normalized()
	var flank=axis.cross(Vector3.BACK).normalized()
	card((a+b)*.5,(b-a)*.612,flank*(width+.089),Color(.0,width/(width+.089),seed,.0))

func leaf(at,direction,size,angle,heat,seed):
	var axis=Vector3(direction.x,direction.y,rng.randf_range(-.58,.58)).normalized()
	var across=axis.cross(Vector3.BACK).normalized().rotated(axis,angle)
	var tip=axis*size*.58
	var side=size*rng.randf_range(.24,.43)
	card(at+tip*.49,tip,across*side,Color(heat,rng.randf(),seed,1.))

func spray(root,dir,scale_v,seed,up):
	var p=root
	var dye=rng.randf_range(.15,.98)
	for i in 4:
		var forward=dir.rotated(Vector3.BACK,i*.09*up)
		var q=p+forward*scale_v*(.126+.011*i)
		limb(p,q,.022*scale_v,seed)
		var side=-1. if i%2==0 else 1.
		for j in 2:
			var wing=1. if j==0 else -1.
			var tilt=wing*side*rng.randf_range(.49,1.211)-up*.13
			var axis=forward.rotated(Vector3.BACK,tilt)
			axis.y-=rng.randf_range(.04,.39)
			var size=scale_v*rng.randf_range(.24,.53)*(1.-i*.083)
			leaf(q,axis,size,rng.randf_range(-.81,.92),clampf(dye+rng.randf_range(-.16,.11),.05,1.),seed)
		p=q
	leaf(p,dir,.322*scale_v,.27,dye,seed)

func bough(x,z,dx,end_y,depth,top):
	var up=-1. if top else 1.
	var seed=rng.randf()
	var root=Vector3(x,8.76 if top else -.91,z)
	var tip=Vector3(x+dx,end_y,z+depth)
	var pivot=root.lerp(tip,.51)+Vector3(dx*.091,up*.588,.19)
	var prev=root
	for k in 9:
		var t=float(k+1)/9.
		var p=root.lerp(pivot,t).lerp(pivot.lerp(tip,t),t)
		var dir=(p-prev).normalized()
		limb(prev,p,lerpf(.102,.018,t),seed)
		if k>=2:
			var side=(-1. if k%2==0 else 1.)*up
			var angle=side*rng.randf_range(.58,1.125)
			var fork=dir.rotated(Vector3.BACK,angle)
			var v=p+fork*rng.randf_range(.159,.452)
			limb(p,v,.033,seed)
			spray(v,fork,rng.randf_range(.71,1.29),seed,up)
		prev=p
	spray(tip,(tip-pivot).normalized(),1.14,seed,up)

func setup(c):
	rng.seed=694317
	# Slender branches cross the margins at different speeds. Leave open
	# sightlines at the shrine, the gaps in the bridge and the boss arena.
	for a in [[-12.86,9.94,3.32,1.28,-.52],[2.53,8.46,-3.36,1.04,.39],[6.24,10.36,2.76,.82,-.35],[16.14,8.62,-2.15,.67,.35],[21.3,9.96,3.41,1.04,-.47],[34.27,8.91,-3.36,1.12,.26],[39.52,9.82,2.02,.84,-.42],[47.87,8.75,-2.53,.53,.08],[60.83,9.03,-2.4,.62,-.15],[65.2,8.32,3.12,.98,.31]]:
		bough(a[0],a[1],a[2],a[3],a[4],false)
	for a in [[-12.8,9.32,3.22,6.21,.38],[3.45,7.89,-3.15,6.25,.6],[14.31,8.86,1.91,6.49,-.42],[24.49,7.63,-3.23,6.57,.72],[32.6,9.39,2.83,6.28,.38],[45.12,8.42,-3.51,6.32,.25],[63.1,9.02,3.19,6.33,.63]]:
		bough(a[0],a[1],a[2],a[3],a[4],true)
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX]=points
	arr[Mesh.ARRAY_TEX_UV]=uv
	arr[Mesh.ARRAY_COLOR]=attrs
	arr[Mesh.ARRAY_INDEX]=index
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	var ink=F.shader(preload("res://shaders/garden_boughs.gdshader"))
	ink.render_priority=53
	var n=F.put(c,mesh,ink,Vector3.ZERO)
	n.name="NearMaples";n.layers=2
	c.wind.append(ink)
	c.gallery_additions.append(n)
