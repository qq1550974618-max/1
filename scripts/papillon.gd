extends MultiMeshInstance3D
# Each butterfly is one continuous pair of curved forewings and hindwings.
# The camber changes direction over a stroke. UV radial coordinates follow the veins.
var verts=PackedVector3Array()
var st=PackedVector2Array()
var indices=PackedInt32Array()
var used=0
const LIMIT=112
func section(side,hind):
	var start=verts.size()
	var n=48
	var m=8
	for ix in n+1:
		var u=float(ix)/n
		var point=Vector2.ZERO
		if not hind:
			if u<.455:
				var s=u/.455
				point=Vector2(.041,.083).bezier_interpolate(Vector2(.269,.507),Vector2(.811,.772),Vector2(1.09,.851),s)
			else:
				var s=(u-.455)/.545
				point=Vector2(1.09,.851).bezier_interpolate(Vector2(1.037,.29),Vector2(.653,-.22),Vector2(.134,-.156),s)
				point*=1.-.028*pow(sin(s*PI*7.),2.)
		else:
			var s=u
			point=Vector2(.079,-.073).bezier_interpolate(Vector2(1.4,.087),Vector2(.405,-.932),Vector2(.062,-.436),s)
			point.y-=.42*exp(-pow(abs(s-.67)*34.,2.))+.027*pow(sin(PI*s*9.),2.)
			point.x+=.104*exp(-pow(abs(s-.67)*36.,2.))
		for iy in m+1:
			var v=float(iy)/m
			var p=Vector2(.0,-.11 if hind else 0.).lerp(point,v)
			verts.append(Vector3(side*p.x,p.y,.061*sin(PI*v)+(.01 if hind else .048)+.1*p.x*p.y))
			st.append(Vector2(u+(2. if hind else .0),v))
			if ix<n and iy<m:
				var a=start+ix*(m+1)+iy
				indices.append_array(PackedInt32Array([a,a+1,a+m+2,a,a+m+2,a+m+1]))
func _ready():
	for sig in [-1.,1.]:
		section(sig,false);section(sig,true)
	var array=[]
	array.resize(Mesh.ARRAY_MAX)
	array[Mesh.ARRAY_VERTEX]=verts
	array[Mesh.ARRAY_TEX_UV]=st
	array[Mesh.ARRAY_INDEX]=indices
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,array)
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data=true
	multimesh.mesh=mesh
	multimesh.instance_count=LIMIT
	multimesh.visible_instance_count=0
	var m=ShaderMaterial.new()
	m.shader=preload("res://shaders/swallowtail.gdshader")
	m.render_priority=17
	material_override=m
	custom_aabb=AABB(Vector3(-35,-20,-18),Vector3(125,65,58))
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	layers=2
func begin():used=0
func finish():multimesh.visible_instance_count=used
func butterfly(point,basis,size,beat,power,palette=.0,grand=.0):
	if used>=LIMIT or size<.004 or power<.012:return
	multimesh.set_instance_transform(used,Transform3D(basis.scaled(Vector3.ONE*size),point))
	multimesh.set_instance_custom_data(used,Color(beat,clampf(power,.0,1.),palette,grand))
	used+=1
